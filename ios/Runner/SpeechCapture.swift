import AVFoundation
import Flutter
import Speech

/// マイクを1本だけ握り、そこから取れた音声をピッチ解析用のPCMと音声認識の両方へ流す。
///
/// 録音プラグインと音声認識プラグインを並べると、2つがマイクを奪い合って片方しか
/// 動かない。AVAudioEngine のタップを1つだけ張り、同じバッファを
/// SFSpeechAudioBufferRecognitionRequest とPCMバッファの両方へ渡すことで避ける。
///
/// 音声認識は端末内実行（requiresOnDeviceRecognition）を優先する。発音の音声を
/// サーバーへ送らないため。対応していない端末では認識だけを諦め、ピッチ判定は続ける。
final class SpeechCapture {
  /// ピッチ解析に渡すPCMの形式。Dart側の kRecordSampleRate と一致させること。
  private static let targetSampleRate: Double = 16000

  /// 収録のたびに作り直す。使い回すと入力ノードが前回の経路（Bluetooth の
  /// 16kHz など）の形式を覚えたままになり、installTap が形式違いで落ちる。
  private var audioEngine = AVAudioEngine()
  private var recognizer: SFSpeechRecognizer?
  private var request: SFSpeechAudioBufferRecognitionRequest?
  private var task: SFSpeechRecognitionTask?
  private var converter: AVAudioConverter?

  private var pcmData = Data()
  private var transcript = ""
  private var transcriptAvailable = false
  private var capturing = false

  /// タップに届いた**変換前**の音声の最大振幅。
  ///
  /// 変換後のPCMが無音だったときに、マイクが無音なのか変換が壊しているのかを
  /// 切り分けるための計測。シミュレータでは macOS 側で Simulator に
  /// マイク使用を許可していないと、エラーにならず無音が流れてくる。
  private var inputPeak: Float = 0

  /// 認識が使えなかった理由。実機での切り分け用に Dart 側へ返す。
  ///
  /// シミュレータには端末内認識のアセットが無いため必ず no_on_device になる。
  /// 実機でも、その端末にタイ語の音声認識アセットが入っていなければ同じ。
  private var recognitionStatus = "not_started"

  // MARK: - 権限

  /// マイクと、使える端末でだけ音声認識の許可を要求する。
  ///
  /// マイクと音声認識の許可を求める。マイクが取れれば true。
  /// 音声認識が拒否されてもピッチ判定はできるので、ここでは false にしない。
  ///
  /// 音声認識は、端末にタイ語の音声入力が入っていなくても聞く。入っていない
  /// 時点で聞かずにおくと、あとで入れても二度と聞かれず、iOS の設定にも
  /// 「音声認識」の項目が出ない。
  func requestPermission(completion: @escaping (Bool) -> Void) {
    requestMicrophonePermission { micGranted in
      SFSpeechRecognizer.requestAuthorization { _ in
        DispatchQueue.main.async { completion(micGranted) }
      }
    }
  }

  private func requestMicrophonePermission(completion: @escaping (Bool) -> Void) {
    if #available(iOS 17.0, *) {
      AVAudioApplication.requestRecordPermission { completion($0) }
    } else {
      AVAudioSession.sharedInstance().requestRecordPermission { completion($0) }
    }
  }

  private var hasMicrophonePermission: Bool {
    if #available(iOS 17.0, *) {
      return AVAudioApplication.shared.recordPermission == .granted
    } else {
      return AVAudioSession.sharedInstance().recordPermission == .granted
    }
  }

  /// 許可を求めなくてよい状態か。
  ///
  /// マイクが許可済みでも、音声認識をまだ聞いていなければ false にして
  /// [requestPermission] へ進ませる。音声認識を聞かずにマイクだけ許可された
  /// 旧版の利用者に、次に押したとき聞くため。
  func hasPermission() -> Bool {
    return hasMicrophonePermission
      && SFSpeechRecognizer.authorizationStatus() != .notDetermined
  }

  // MARK: - 収録

  /// 待ちの最中に cancel／stop されたら、待ちを捨てるための番号。
  private var startToken = 0
  /// 形式が合うのを待っている最中か。
  private var waitingForFormat = false

  /// 入力の形式が音声設定と合うまで読み直す回数と間隔。
  ///
  /// Bluetooth ヘッドセットは setActive の後も A2DP→HFP の切り替えが裏で続き、
  /// その間に installTap すると形式違いで落ちる。合うまで少し待つ。
  private static let formatRetryCount = 5
  private static let formatRetryInterval = DispatchTimeInterval.milliseconds(100)

  /// 収録を開始する。始められたら nil、だめならエラーを返す。
  func start(localeId: String, completion: @escaping (Error?) -> Void) {
    if capturing { completion(nil); return }

    pcmData = Data()
    transcript = ""
    transcriptAvailable = false
    recognitionStatus = "not_started"
    inputPeak = 0

    let session = AVAudioSession.sharedInstance()
    do {
      try session.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker, .allowBluetooth])
      try session.setActive(true, options: .notifyOthersOnDeactivation)
    } catch {
      releaseSession()
      completion(error)
      return
    }

    startToken += 1
    waitingForFormat = true
    waitForInputFormat(localeId: localeId, token: startToken, attempt: 0, completion: completion)
  }

  /// エンジンを作り直して入力の形式を読み、音声設定と合えば収録を始める。
  ///
  /// 合わなければ少し待って読み直す。読み直しても合わないのは切り替え中では
  /// なく、その経路ではずれたままの値ということなので、作り直したエンジンが
  /// 返す形式（＝いまのハードの形式）を信じて始める。ここで失敗にすると、
  /// その経路の利用者は一度も録音できなくなる。
  private func waitForInputFormat(
    localeId: String, token: Int, attempt: Int, completion: @escaping (Error?) -> Void
  ) {
    // 別の start に替わった。
    guard token == startToken else { completion(nil); return }
    // 待っている間に cancel／stop された。録音は始めずセッションを返す。
    guard waitingForFormat else {
      releaseSession()
      completion(nil)
      return
    }

    audioEngine = AVAudioEngine()
    let inputFormat = audioEngine.inputNode.inputFormat(forBus: 0)
    let valid = inputFormat.sampleRate > 0 && inputFormat.channelCount > 0
    let matches = inputFormat.sampleRate == AVAudioSession.sharedInstance().sampleRate

    if valid && matches || attempt >= SpeechCapture.formatRetryCount && valid {
      waitingForFormat = false
      do {
        try begin(localeId: localeId, inputFormat: inputFormat)
        completion(nil)
      } catch {
        cleanUpFailedStart()
        completion(error)
      }
      return
    }

    if attempt >= SpeechCapture.formatRetryCount {
      waitingForFormat = false
      releaseSession()
      completion(NSError(domain: "SpeechCapture", code: 2, userInfo: [
        NSLocalizedDescriptionKey: "no usable input format: \(inputFormat)",
      ]))
      return
    }

    DispatchQueue.main.asyncAfter(deadline: .now() + SpeechCapture.formatRetryInterval) { [weak self] in
      self?.waitForInputFormat(
        localeId: localeId, token: token, attempt: attempt + 1, completion: completion)
    }
  }

  private func begin(localeId: String, inputFormat: AVAudioFormat) throws {
    guard let targetFormat = AVAudioFormat(
      commonFormat: .pcmFormatInt16,
      sampleRate: SpeechCapture.targetSampleRate,
      channels: 1,
      interleaved: true
    ) else {
      throw NSError(domain: "SpeechCapture", code: 1)
    }

    startRecognition(localeId: localeId)
    converter = AVAudioConverter(from: inputFormat, to: targetFormat)

    audioEngine.inputNode.installTap(onBus: 0, bufferSize: 2048, format: inputFormat) { [weak self] buffer, _ in
      guard let self = self else { return }
      // 認識器には元のバッファをそのまま渡す（内部で必要な変換を行う）。
      self.request?.append(buffer)
      self.updateInputPeak(buffer)
      self.appendPcm(buffer: buffer, targetFormat: targetFormat)
    }

    audioEngine.prepare()
    try audioEngine.start()
    capturing = true
  }

  /// 始める途中で失敗したときの後始末。認識タスクとセッションを残さない。
  private func cleanUpFailedStart() {
    audioEngine.inputNode.removeTap(onBus: 0)
    audioEngine.stop()
    task?.cancel()
    task = nil
    request = nil
    recognizer = nil
    converter = nil
    transcriptAvailable = false
    releaseSession()
  }

  /// 収録を止め、PCMと認識結果を返す。
  ///
  /// 認識は音声の投入を止めてから最終結果が届くまでに間があるため、
  /// 少しだけ待ってから返す。届かなければその時点の途中経過を使う。
  func stop(completion: @escaping (Data, String, Bool, String, Float) -> Void) {
    waitingForFormat = false
    guard capturing else {
      completion(pcmData, transcript, transcriptAvailable, recognitionStatus, inputPeak)
      return
    }
    capturing = false

    audioEngine.inputNode.removeTap(onBus: 0)
    audioEngine.stop()
    request?.endAudio()

    let deadline = DispatchTime.now() + .milliseconds(1200)
    DispatchQueue.main.asyncAfter(deadline: deadline) { [weak self] in
      guard let self = self else { return }
      self.task?.cancel()
      self.task = nil
      self.request = nil
      self.converter = nil
      self.releaseSession()
      completion(self.pcmData, self.transcript, self.transcriptAvailable,
                 self.recognitionStatus, self.inputPeak)
    }
  }

  func cancel() {
    // 形式の待ち中なら、待ちの側が録音を始めずにセッションを返す。
    waitingForFormat = false
    guard capturing else { return }
    capturing = false
    audioEngine.inputNode.removeTap(onBus: 0)
    audioEngine.stop()
    task?.cancel()
    task = nil
    request = nil
    converter = nil
    pcmData = Data()
    releaseSession()
  }

  /// 収録用に握ったオーディオセッションを手放し、再生向けのカテゴリに戻す。
  ///
  /// カテゴリとモードはセッションを非アクティブにしても残る。収録の
  /// playAndRecord + measurement のまま放置すると、その後のTTS発話が
  /// 出力処理を通らず極端に小さくなる。
  private func releaseSession() {
    let session = AVAudioSession.sharedInstance()
    try? session.setActive(false, options: .notifyOthersOnDeactivation)
    try? session.setCategory(.playback, mode: .default, options: [.allowBluetooth, .allowBluetoothA2DP])
  }

  // MARK: - 内部

  private func startRecognition(localeId: String) {
    guard SFSpeechRecognizer.authorizationStatus() == .authorized else {
      recognitionStatus = "auth_denied"
      return
    }
    guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: localeId)) else {
      recognitionStatus = "no_recognizer_for_locale"
      return
    }
    guard recognizer.isAvailable else {
      recognitionStatus = "recognizer_unavailable"
      return
    }

    let request = SFSpeechAudioBufferRecognitionRequest()
    request.shouldReportPartialResults = true
    // 音声を端末外へ出さない。対応していない端末では認識自体を諦める。
    // シミュレータと、タイ語の認識アセットが入っていない実機はここで落ちる。
    guard recognizer.supportsOnDeviceRecognition else {
      recognitionStatus = "no_on_device_asset"
      return
    }
    request.requiresOnDeviceRecognition = true
    recognitionStatus = "ok"

    self.recognizer = recognizer
    self.request = request
    self.transcriptAvailable = true
    self.task = recognizer.recognitionTask(with: request) { [weak self] result, _ in
      guard let self = self, let result = result else { return }
      self.transcript = result.bestTranscription.formattedString
    }
  }

  /// タップに届いた生のバッファの最大振幅を控える。
  private func updateInputPeak(_ buffer: AVAudioPCMBuffer) {
    let frames = Int(buffer.frameLength)
    guard frames > 0 else { return }

    var localMax: Float = 0
    if let channel = buffer.floatChannelData {
      for i in 0..<frames { localMax = max(localMax, abs(channel[0][i])) }
    } else if let channel = buffer.int16ChannelData {
      for i in 0..<frames {
        localMax = max(localMax, abs(Float(channel[0][i])) / 32768.0)
      }
    }
    inputPeak = max(inputPeak, localMax)
  }

  /// タップのバッファを16kHz/mono/Int16 に変換して溜める。
  private func appendPcm(buffer: AVAudioPCMBuffer, targetFormat: AVAudioFormat) {
    guard let converter = converter else { return }

    let ratio = targetFormat.sampleRate / buffer.format.sampleRate
    let capacity = AVAudioFrameCount(Double(buffer.frameLength) * ratio) + 1024
    guard let output = AVAudioPCMBuffer(pcmFormat: targetFormat, frameCapacity: capacity) else {
      return
    }

    var consumed = false
    var error: NSError?
    converter.convert(to: output, error: &error) { _, status in
      if consumed {
        status.pointee = .noDataNow
        return nil
      }
      consumed = true
      status.pointee = .haveData
      return buffer
    }
    if error != nil { return }

    guard let channel = output.int16ChannelData else { return }
    let byteCount = Int(output.frameLength) * MemoryLayout<Int16>.size
    pcmData.append(Data(bytes: channel[0], count: byteCount))
  }
}

/// Dart との橋渡し。
final class SpeechCaptureChannel {
  static let channelName = "thai_memo/speech_capture"

  private let capture = SpeechCapture()

  func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: SpeechCaptureChannel.channelName,
      binaryMessenger: registrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result: result)
    }
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    // 問い合わせと要求を分ける。問い合わせでダイアログまで出すと、
    // 押しっぱなし録音の指がダイアログ表示中に離れ、離した合図が
    // 届かないまま録音が始まって止まらなくなる。
    case "hasPermission":
      result(capture.hasPermission())

    case "requestPermission":
      capture.requestPermission { result($0) }

    case "start":
      let args = call.arguments as? [String: Any]
      let localeId = args?["localeId"] as? String ?? "th-TH"
      capture.start(localeId: localeId) { error in
        if let error = error {
          result(FlutterError(code: "start_failed", message: error.localizedDescription, details: nil))
        } else {
          result(nil)
        }
      }

    case "stop":
      capture.stop { pcm, transcript, available, status, inputPeak in
        result([
          "pcm": FlutterStandardTypedData(bytes: pcm),
          "transcript": transcript,
          "transcriptAvailable": available,
          "recognitionStatus": status,
          "inputPeak": Double(inputPeak),
        ])
      }

    case "cancel":
      capture.cancel()
      result(nil)

    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
