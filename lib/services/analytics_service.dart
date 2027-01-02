import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/config/app_config.dart';

class AnalyticsService {
  AnalyticsService._internal()
      : _analytics = FirebaseAnalytics.instance,
        observer = FirebaseAnalyticsObserver(
          analytics: FirebaseAnalytics.instance,
          // Home の root route はタブ単位で手動計測する。名前のない route も
          // (not set) の原因になるため、名前付き PageRoute だけを自動計測する。
          routeFilter: (route) {
            final name = route?.settings.name;
            return route is PageRoute<dynamic> &&
                name != null &&
                name.isNotEmpty &&
                name != '/';
          },
        );

  static final AnalyticsService instance = AnalyticsService._internal();

  final FirebaseAnalytics _analytics;
  final FirebaseAnalyticsObserver observer;

  String? _lastUserId;
  String? _lastTier;
  String? _lastAppLanguage;
  String? _lastInterviewLevel;

  /// iOS は Info.plist で収集を OFF にしてあるので、起動時にここで ON にする。
  /// prod の審査端末・TestFlight（サンドボックス）だけ OFF のまま残す。
  /// 判定できないときは実ユーザーを取りこぼさないよう ON にする。
  Future<void> configureCollection() async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    var isSandbox = false;
    if (AppConfig.isProd) {
      try {
        isSandbox = await const MethodChannel('thai_memo/review_prompt')
                .invokeMethod<bool>('isSandboxReceipt') ??
            false;
      } catch (error, stackTrace) {
        _logPlatformFailure('isSandboxReceipt', error, stackTrace);
      }
    }
    try {
      // 設定は端末に残るため、TestFlight から製品版に移った人も毎回上書きする。
      await _analytics.setAnalyticsCollectionEnabled(!isSandbox);
    } catch (error, stackTrace) {
      _logPlatformFailure('setAnalyticsCollectionEnabled', error, stackTrace);
    }
  }

  /// この端末の Analytics のインスタンスID。取れなければ null。
  Future<String?> appInstanceId() async {
    try {
      return await _analytics.appInstanceId;
    } catch (error, stackTrace) {
      _logPlatformFailure('appInstanceId', error, stackTrace);
      return null;
    }
  }

  Future<void> setUserId(String? userId) async {
    if (_lastUserId == userId) return;
    try {
      await _analytics.setUserId(id: userId);
      _lastUserId = userId;
    } on PlatformException catch (error, stackTrace) {
      _logPlatformFailure('setUserId', error, stackTrace);
    } catch (error, stackTrace) {
      _logPlatformFailure('setUserId', error, stackTrace);
    }
  }

  Future<void> setUserTier(String tier) async {
    if (_lastTier == tier) return;
    try {
      await _analytics.setUserProperty(name: 'tier', value: tier);
      _lastTier = tier;
    } on PlatformException catch (error, stackTrace) {
      _logPlatformFailure('setUserProperty', error, stackTrace);
    } catch (error, stackTrace) {
      _logPlatformFailure('setUserProperty', error, stackTrace);
    }
  }

  Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) async {
    try {
      await _analytics.logScreenView(
        screenName: screenName,
        screenClass: screenClass ?? screenName,
      );
    } on PlatformException catch (error, stackTrace) {
      _logPlatformFailure('logScreenView', error, stackTrace);
    } catch (error, stackTrace) {
      _logPlatformFailure('logScreenView', error, stackTrace);
    }
  }

  Future<void> logGenerateSentence({
    required String tier,
    String? topic,
    required String source,
    int? count,
  }) async {
    await _logEvent('generate_sentence', {
      'tier': tier,
      'topic': topic,
      'source': source,
      'count': count,
    });
  }

  Future<void> logViewDetail({
    String? sentenceId,
    required String source,
  }) async {
    await _logEvent('view_detail', {
      // 'sentence_id': sentenceId,
      'source': source,
    });
  }

  Future<void> logPlayTts({
    required String contentType,
    required String text,
    String? sentenceId,
    required String source,
  }) async {
    await _logEvent('play_tts', {
      'content_type': contentType,
      // 'text': _truncate(text),
      // 'sentence_id': sentenceId,
      'source': source,
    });
  }

  Future<void> logQuizStart({
    required String category,
    int? questionCount,
    String? source,
  }) async {
    await _logEvent('quiz_start', {
      'category': category,
      'question_count': questionCount,
      'source': source,
    });
  }

  Future<void> logQuizAnswer({
    required bool correct,
    required String category,
    int? questionIndex,
    String? source,
    String? quizFormat,
    int? srsInterval,
    int? responseMs,
  }) async {
    await _logEvent('quiz_answer', {
      'correct': correct ? 'true' : 'false',
      'category': category,
      // 'question_index': questionIndex,
      'source': source,
      'quiz_format': quizFormat,
      // 集計で1/3/7/14/30日を行として扱うため文字列dimensionで送る。
      'srs_interval': srsInterval?.toString(),
      'response_ms': responseMs,
    });
  }

  /// 例文を読んだ直後の1問確認クイズで、問題表示後の難しさを測る。
  ///
  /// [action] は shown / answered / abandoned。abandoned は問題表示後、
  /// 回答せずに画面を離れた場合に送る。既存の quiz_offer は導線全体、こちらは
  /// 実際に問題が表示されてからの挙動を測るためのイベント。
  Future<void> logConfirmationQuizQuestion({
    required String action,
    required String quizFormat,
    int? responseMs,
    bool? correct,
    String? exitReason,
  }) async {
    await _logEvent('confirmation_quiz_question', {
      'action': action,
      'quiz_format': quizFormat,
      'response_ms': responseMs,
      'correct': correct == null ? null : (correct ? 'true' : 'false'),
      'exit_reason': exitReason,
    });
  }

  /// 例文から1問確認クイズへ進む導線A/Bテストのファネル。
  ///
  /// [action] は assigned / shown / tapped / started / answered / error。
  /// [source] は端末に固定した実験群を表す。既存のGA4カスタム
  /// ディメンションだけで集計できるよう、パラメータはaction/sourceに限定する。
  Future<void> logQuizOffer({
    required String action,
    required String source,
  }) async {
    await _logEvent('quiz_offer', {'action': action, 'source': source});
  }

  Future<void> logTapPaywall({required String source}) async {
    await _logEvent('tap_paywall', {'source': source});
  }

  Future<void> logTapVocabScore({
    required String source,
    required int vocab,
    required bool isPremium,
  }) async {
    await _logEvent('tap_vocab_score', {
      'source': source,
      'vocab': vocab,
      'is_premium': isPremium ? 'true' : 'false',
    });
  }

  /// 発音練習の1回ぶん。
  ///
  /// パラメータは GA4 側で登録しないと (not set) になり、しかも遡及しない。
  /// 登録先は型で決まる。文字列は customDimension、数値は customMetric。
  /// 数値をディメンションで登録しても値は読めず (not set) のままになる。
  /// 登録済み: source(dim) / worst_tone(dim) / pronunciation_score(metric) /
  /// recognized_pct(metric)。source は他イベントと共有のディメンションなので、
  /// 画面別に見るときは eventName でも絞ること。
  /// monotone は文字列 true|false のディメンションとして送る。
  Future<void> logPronunciationAttempt({
    required String sentenceId,
    required String source,
    required double score,
    required int syllableCount,
    required bool monotone,
    required String worstTone,
    double? recognizedRatio,
  }) async {
    await _logEvent('pronunciation_attempt', {
      // 'sentence_id': sentenceId,
      // どの画面から練習したか（home_card / detail / sheet）。
      // 文字列なので customDimension 側の source を再利用する。
      'source': source,
      'pronunciation_score': score.round(),
      'syllable_count': syllableCount,
      // 真偽値は割合をイベント数で計算できるようディメンションとして送る。
      // 数値 0/1 では既存の customDimension が (not set) になる。
      'monotone': monotone ? 'true' : 'false',
      'worst_tone': worstTone,
      // 音声認識に非対応の端末では送らない。判定できないことと
      // 判定して駄目だったことを分析上も混同させない。
      if (recognizedRatio != null)
        'recognized_pct': (recognizedRatio * 100).round(),
    });
  }

  Future<void> logSubscribe({required String source}) async {
    await _logEvent('subscribe', {'source': source});
  }

  /// ペイウォールを開いて、商品情報の取得が決着した時点の状態。
  ///
  /// [productLoaded] が false のとき購入ボタンは押せない（paywall_screen の
  /// `product == null` 分岐）。tap_paywall との差がそのまま「開いたが買えない」
  /// 数になるので、購入ボタン押下ゼロの原因切り分けに使う。
  Future<void> logPaywallView({
    required String source,
    required bool productLoaded,
    String? storeError,
  }) async {
    await _logEvent('paywall_view', {
      'source': source,
      'product_loaded': productLoaded ? 'true' : 'false',
      // unavailable / query_error / not_found / empty / no_service /
      // exception / init_failed。読めたときは送らない。
      'store_error': storeError,
    });
  }

  /// ストアから届いた購入結果。
  ///
  /// [status] は purchased / restored / error / canceled / pending。
  /// subscribe（購入ボタン押下）はストアに到達する前にも発火するため、
  /// 決済シートまで進んだかどうかはこのイベントでしか分からない。
  Future<void> logPurchaseResult({
    required String status,
    String? code,
  }) async {
    await _logEvent('purchase_result', {'status': status, 'code': code});
  }

  /// サーバー検証（verifySubscription）の成否。
  ///
  /// ストアの決済が通っても検証で落ちれば tier は premium にならないので、
  /// purchase_result=purchased との差を課金の取りこぼしとして見る。
  Future<void> logPurchaseVerify({
    required bool ok,
    String? code,
  }) async {
    await _logEvent('purchase_verify', {
      'ok': ok ? 'true' : 'false',
      'code': code,
    });
  }

  /// 初回ガイド（コーチマーク）1つぶんの結果。
  ///
  /// [id] はコーチマークの識別子（quiz_offer）。
  /// action:
  ///   shown     — 表示した
  ///   tapped    — 案内した対象を押して進んだ（意図した通り）
  ///   dismissed — 対象以外を押して抜けた
  ///   skipped   — スキップを押した
  ///   closed    — 押される前に画面が閉じられ、案内が届かなかった
  Future<void> logCoachMark({
    required String id,
    required String action,
  }) async {
    await _logEvent('coach_mark', {'coach_id': id, 'action': action});
  }

  /// 復習タブの使われ方。タブ自体の表示は screen_view（history）で見る。
  ///
  /// action:
  ///   filter        — 状態で絞り込んだ（value は all / seen / learning / learned）
  ///   search        — 検索欄を開いた
  ///   all_sentences — 右上から全例文の一覧を開いた
  ///   word_open     — 語の詳細を開いた（value は語の状態）
  ///   word_tts      — 語の詳細で発音を聞いた（value は語の状態）
  ///   sentence_open — 語の詳細から例文を開いた（value は語の状態）
  Future<void> logReviewTab({required String action, String? value}) async {
    await _logEvent('review_tab', {'action': action, 'value': value});
  }

  /// 起動から初回導線（ヒアリング）に入るまでの進み。first_open から
  /// interview(start) までの離脱がどこで起きるかを見る（1.4.32 以前は
  /// 機能紹介の onboarding_start まで）。
  ///
  /// action:
  ///   auth_start — 匿名サインインを始めた（起動1回につき1回）
  ///   auth_ok    — 匿名サインインが通った
  ///   auth_error — 匿名サインインに失敗した（起動1回につき最初の1回。
  ///                value はエラー文。失敗は3秒ごとに再試行するので毎回は送らない）
  ///   home       — ホームに入り初回起動かを判定した
  ///                （value: first_launch / returning）
  ///   reinstall  — 入れ直し・機種変更だった（value は detectReinstall を参照）
  Future<void> logStartup({required String action, String? value}) async {
    await _logEvent('startup', {'action': action, 'value': value});
  }

  /// 使い方の説明書（説明書1枚）の読まれ方。
  ///
  /// [source] は出どころ（first_launch / settings）。
  /// action:
  ///   open      — 開いた
  ///   skipped   — 初回導線でスキップして閉じた
  ///   completed — 末尾のボタンで閉じた
  ///   open_full — 初回の簡易ガイド（QuickGuideScreen）から全文を開いた
  Future<void> logGuide({
    required String action,
    required String source,
  }) async {
    await _logEvent('guide', {'action': action, 'source': source});
  }

  /// 初回導線のヒアリング。
  /// action: start / answer / skip / complete
  ///   have_account    — 前置きの「アカウントをお持ちの方」を押した
  ///   have_account_ok — そこから既存アカウントで入れた（設問へは進まない）
  ///
  /// [question] / [answer] は action='answer' のときだけ入る。complete の
  /// 回答数は既存の `value` ディメンションへ文字列で送る。answer と兼用すると
  /// 回答の内訳に件数が混ざるうえ、value は文字列で登録済みなので数値で
  /// 送ると (not set) になる。
  Future<void> logInterview({
    required String action,
    String? question,
    String? answer,
    int? answeredCount,
  }) async {
    await _logEvent('interview', {
      'action': action,
      'question': question,
      'answer': answer,
      'value': answeredCount?.toString(),
    });
  }

  /// 語彙テスト（オンボーディング末尾・設定からの再試験）の進行。
  ///
  /// action: start / skip / stage / complete / error / auto_skip
  ///   auto_skip — 初回導線で、ヒアリングが「まったく初めて」なので出さなかった
  /// source: onboarding / settings（どちらから入ったか）
  /// value: complete では測定した語彙数、stage では段の番号。
  ///
  /// 離脱がどの段で起きるかを見る。段の途中で落ちる率が高ければ問数が多すぎる。
  Future<void> logVocabTest({
    required String action,
    required String source,
    int? value,
  }) async {
    await _logEvent('vocab_test', {
      'action': action,
      'source': source,
      'value': value?.toString(),
    });
  }

  /// 評価依頼の呼び出し結果。
  ///
  /// source: quiz / sentence（どちらの経路から呼んだか）
  /// outcome: requested のほか、どの条件で降りたか（[ReviewPromptOutcome]）。
  ///
  /// 依頼を出した回数と、出せなかった理由の内訳を見るために送る。しきい値が
  /// 実データに対して緩いか厳しいかは、これが無いと判断できない。
  ///
  /// なお requested は「OSに依頼した」であって「表示された」ではない。
  /// SKStoreReviewController は年3回の上限や独自判断で黙って出さないことが
  /// あり、表示回数はどこからも取れない。無視率は上限としてしか出せない。
  Future<void> logReviewPrompt({
    required String source,
    required String outcome,
  }) async {
    await _logEvent('review_prompt', {
      'source': source,
      'outcome': outcome,
    });
  }

  Future<void> logSummaryQuizComplete({
    required int score,
    required int questionCount,
    int? vocabBefore,
    int? vocabAfter,
  }) async {
    await _logEvent('summary_quiz_complete', {
      // 発音側の score と同名にすると1つのカスタムメトリクスへ混ざる。
      'quiz_score': score,
      'question_count': questionCount,
      'vocab_before': vocabBefore,
      'vocab_after': vocabAfter,
    });
  }

  /// アプリ言語をユーザープロパティにする。全指標を言語で割るために使う。
  Future<void> setUserAppLanguage(String lang) async {
    if (_lastAppLanguage == lang) return;
    try {
      await _analytics.setUserProperty(name: 'app_language', value: lang);
      _lastAppLanguage = lang;
    } on PlatformException catch (error, stackTrace) {
      _logPlatformFailure('setUserProperty', error, stackTrace);
    } catch (error, stackTrace) {
      _logPlatformFailure('setUserProperty', error, stackTrace);
    }
  }

  /// ヒアリングの level 回答をユーザープロパティにする。クイズ形式ごとの
  /// 正答率などを入門者（none / words）で割るために使う。
  /// level を飛ばした人は skipped。ヒアリング導入前のユーザーは送らない。
  Future<void> setUserInterviewLevel(String level) async {
    if (_lastInterviewLevel == level) return;
    try {
      await _analytics.setUserProperty(name: 'interview_level', value: level);
      _lastInterviewLevel = level;
    } on PlatformException catch (error, stackTrace) {
      _logPlatformFailure('setUserProperty', error, stackTrace);
    } catch (error, stackTrace) {
      _logPlatformFailure('setUserProperty', error, stackTrace);
    }
  }

  /// 初回起動時の言語決定の結果。1ユーザーにつき1回だけ出る。
  ///
  /// [storefront] が unknown の割合＝ストア地域の取得失敗率。失敗すると日本の
  /// ユーザーでも英語で起動してしまうため、無視できない水準なら初期値の
  /// フォールバック規則を見直す。
  Future<void> logAppLanguageResolved({
    required String? storefront,
    required String lang,
  }) async {
    await _logEvent('app_language_resolved', {
      'storefront': storefront ?? 'unknown',
      'lang': lang,
    });
  }

  /// 通知コーチングの表示と結果。
  ///
  /// [action] は shown（表示）/ accepted（わかった）/ dismissed（明示的な選択なし）。
  /// 実際に通知がオンになったかは change_setting(daily_reminder_enabled) で見る。
  /// shown を分母に、そこまでの離脱段階を切り分けるために出している。
  /// [source] は first（初回）/ reprompt（断った人へのリリースごとの再案内）。
  /// 再案内A/Bで出さない群に当たったときは action=holdout を出す。
  /// [trigger] は出した場面で、summary_quiz / confirmation_quiz。
  Future<void> logNotificationCoach({
    required String action,
    required String source,
    required String trigger,
  }) async {
    await _logEvent('notification_coach', {
      'action': action,
      'source': source,
      'trigger': trigger,
    });
  }

  /// 毎日例文の通知をタップして開いた。
  ///
  /// [launch] は cold（アプリが閉じていた）/ resume（裏から戻った）。
  /// [bodyArm] は通知本文 A/B の群（meaning: 訳 / scene: 使う場面）。
  /// 実験外の通知は none。送った数はサーバーのログ（notif_body_sent）にあるので、
  /// 群ごとのタップ率はそれを分母にする（scripts/notif_body_experiment.py）。
  Future<void> logNotificationOpen({
    required String launch,
    required String bodyArm,
  }) async {
    await _logEvent('notification_open', {
      'launch': launch,
      'body_arm': bodyArm,
    });
  }

  /// プレミアム体験トライアル終了案内の表示と結果。
  ///
  /// [action] は shown（表示）/ accepted（学習環境を続ける）/ dismissed（あとで）。
  /// shown が「体験を使い切った人数」の分母になる。開いた先の行動は
  /// tap_paywall(source: trial_ended) と subscribe(source: trial_ended) で追う。
  Future<void> logPremiumTrialEnded({required String action}) async {
    await _logEvent('premium_trial_ended', {'action': action});
  }

  /// プレミアム体験の開放案内（一括配布の初回起動／オンボーディング末尾）の表示と結果。
  ///
  /// [action] は shown（表示）/ accepted（プランを見る）/ dismissed（使ってみる）。
  /// 一括配布ではプランへの導線を出さないので shown だけが出る。
  /// この shown が「体験を実際に認識した人数」の分母になり、
  /// premium_trial_ended(shown) → subscribe への転換率をここから測る。
  /// 開いた先の行動は tap_paywall(source: onboarding_trial_started) で追う。
  Future<void> logPremiumTrialStarted({required String action}) async {
    await _logEvent('premium_trial_started', {'action': action});
  }

  /// 例文タブの常設プレミアムバナーの表示と結果。
  ///
  /// [action] は shown（表示）/ dismissed（×で閉じた）。タップして開いた場合は
  /// tap_paywall(source: learning_banner_*) 側で拾えるのでここでは出さない。
  /// shown を分母にして、訴求軸（[source]）ごとの反応率を比較するために出している。
  Future<void> logPaywallBanner({
    required String action,
    required String source,
  }) async {
    await _logEvent('paywall_banner', {'action': action, 'source': source});
  }

  Future<void> logChangeSetting({
    required String key,
    String? value,
  }) async {
    await _logEvent('change_setting', {
      'key': key,
      'value': value,
    });
  }

  Future<void> _logEvent(
    String name,
    Map<String, Object?> parameters,
  ) async {
    try {
      final normalized = <String, Object>{};
      for (final entry in parameters.entries) {
        final value = entry.value;
        if (value == null) continue;
        if (value is String) {
          // GA4 のパラメータ長超過を避けるため、文字列はここで丸める。
          normalized[entry.key] = _truncate(value);
        } else if (value is num) {
          normalized[entry.key] = value;
        }
      }

      await _analytics.logEvent(
        name: name,
        parameters: normalized.isEmpty ? null : normalized,
      );
    } catch (error, stackTrace) {
      debugPrint('Analytics event failed: $name $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  String _truncate(String value, {int maxLength = 100}) {
    if (value.length <= maxLength) return value;
    return value.substring(0, maxLength);
  }

  void _logPlatformFailure(
    String operation,
    Object error,
    StackTrace stackTrace,
  ) {
    debugPrint('Analytics $operation failed: $error');
    debugPrintStack(stackTrace: stackTrace);
  }
}
