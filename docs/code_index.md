# Code Index

## App Entry & Configuration

lib/main.dart
Firebase初期化（環境別オプション切替）、ProviderScopeでアプリ起動。

lib/app.dart
ルートMaterialApp。テーマ、ナビゲーション、認証状態リスナー。

lib/core/platform/store_platform.dart
iOS/Android（App Store/Google Play）で違う振る舞い（購読管理URL・Appleサインイン可否・サーバーへ送る platform 値）の集約先。

lib/core/config/app_config.dart
アプリメタデータ、DB設定、ビルド環境設定。

lib/core/theme/app_colors.dart
アプリ全体のカラートークンと light/dark の ColorScheme 定義。

lib/core/theme/app_theme.dart
ThemeData の構築（app.dart から分離）。スクリーンショット生成など MyApp を起動しない経路からも同じ見た目を再現するため。

lib/core/config/firebase_config.dart
Cloud Functionsのリージョン・タイムアウト・関数名定義。

lib/core/l10n/app_language.dart
アプリ言語（ja/en）の定義と、ストア地域からの初期値決定。端末ロケールは使わない。

lib/core/l10n/l10n_provider.dart
BuildContext を持たない層（provider・service）から文言を引く Riverpod プロバイダ。

lib/core/constants/generation_labels.dart
テーマ識別子（日本語のままサーバーへ送る）→表示ラベルの対応。

lib/core/quota_error.dart
エラーメッセージが生成上限によるものかの判定（「上限」/「limit」）。

lib/core/notify_slots.dart
毎日例文の通知時刻の枠（free 1枠・premium 3枠）。プランに合わせた作り直し、オンの時刻の抽出、prefs 用の文字列化。

lib/l10n/app_ja.arb / app_en.arb / app_ko.arb / app_localizations*.dart
UI文言のARBと gen_l10n 生成物（`flutter gen-l10n` で再生成）。

lib/firebase_options_dev.dart / firebase_options_tester.dart / firebase_options_prod.dart
環境別Firebase設定。dev（ENV 未指定の手元ビルド）は tester プロジェクトの手元用アプリ ID を指す。

web/
Flutter Web / PWA のホストページ。manifest.json、sqflite_sw.js・sqlite3.wasm（sqflite_common_ffi_web の生成物）。

## Constants

lib/core/database_constants.dart
SQLiteテーブル・カラム名の定数定義。

lib/core/constants/generation_constants.dart
日次生成上限（free/premium別クォータ値）。

lib/core/constants/loading_tips.dart
読み込み中に出す Tips 168件。語彙スコアで増える3段階（level）付き。ja・en は X の Tips（study_posts.json の kind=tip と guide_tone_shift*）と同じ文言を見出し・タイ語・要点の段落に分けたもので、文言は arb の loadTip_*（ko は別）。

lib/core/constants/word_order_rules.dart
語順ガイドの項目データ（WordOrderRule・WordOrderExample）。

lib/core/constants/mascot_lines.dart
スースーのセリフ（日本語のみ。ja のときだけ出す）。

lib/core/loading_tip_deck.dart
次に出す読み込み中の Tips を語彙スコアの段階と未読から選ぶ。見た Tips は端末に残す。

lib/core/constants/tips_quiz.dart
コツ問題（ガイド出典の4択）のデータと出題の選び方。まとめクイズが5問に満たないとき端末で1問だけ足し（最初の例文1つのセットには足さない）、出した問題は一巡するまで重ねない。一覧は docs/tips_quiz_questions.md。

lib/data/models/notice.dart
手動で配信するお知らせ1件（Firestore の notices、1人宛ては users/{uid}/notices）。文面の言語選びと、更新が要る版かの判定を持つ。

lib/core/constants/guide_sections.dart
ガイド画面の節の名前（声調・タイ文字）と発音ガイドの「読みの記号」の番号。コツ問題から出典の節を開くのに使う。

lib/core/constants/pronunciation_guide_sections.dart
発音ガイドの節データ（PronSection・PronRow・PronWord）。

## Authentication

lib/services/firebase_auth_service.dart
Firebase Authシングルトン。ログイン、ログアウト、ユーザー状態、トークン管理。

lib/presentation/providers/auth_provider.dart
Firebase Auth状態のRiverpodプロバイダー。

lib/presentation/widgets/sign_in_sheet.dart
サインイン促進ボトムシート（匿名→Google/Apple昇格link、課金時/設定から呼ぶ）。

## Data Models

lib/data/models/thai_sentence.dart
例文モデル。コンテキスト・単語分解付き、JSON/DBシリアライゼーション。

lib/data/models/word_breakdown.dart
単語分析モデル（発音、意味、文法的役割、音節）。

lib/data/models/syllable.dart
音節構造（声調・子音・母音の分析データ）。

lib/data/models/quiz_question.dart
クイズ問題モデル（正解＋3つの不正解選択肢）。並び替えは choices が混ぜたタイル、回答の並びは int に詰めて回答履歴に残す。

lib/data/models/quiz_result.dart
クイズ回答・スコア記録モデル。

## Data Sources

lib/data/datasources/backend_api_service.dart
Cloud Functions HTTPクライアント。例文生成・クイズ生成呼び出し、エラーマッピング。生成レスポンスの id（サーバーの doc ID）も読む。

lib/data/models/vocab_test_step.dart
語彙テストの1往復ぶんの応答（出題1段ぶん、または最終結果）。正解は含まない。

lib/data/datasources/local/database_helper.dart
SQLite CRUD操作（sentences, word_breakdowns, generation_logs, quiz関連テーブル）。

lib/data/datasources/local/secure_storage_service.dart
暗号化キーバリューストレージ。

## Repository

lib/data/sentence_repository.dart
バックエンドAPIとローカルSQLiteの仲介。ユースケースロジック集約。

## Use Cases

lib/domain/generate_sentence_usecase.dart
例文生成オーケストレーション。エラーをUI向けメッセージに変換。

lib/domain/get_sentences_usecase.dart
例文取得（全件、フィルタ、お気に入り）。

lib/domain/delete_sentence_usecase.dart
例文と関連する単語分解の削除。

## Providers (State Management)

lib/presentation/providers/sentence_provider.dart
例文CRUD・生成状態のRiverpod StateNotifier。

lib/presentation/providers/daily_set_provider.dart
例文セット（最大5本）の消化カーソル。配信・自発生成どちらのセットも拾い、消化中なら新着・生成分を待機列へ回す（待機は1セットまで。溢れた古いほうは完了扱いで捨てる）。進行位置は学習レコード（learning_progress_store）を正本として即時保存し、Firestore とのマージは表示を待たせず後追いで行う。起動・復帰時（例文の段にいるとき）だけは別端末の位置とまとめクイズの途中経過に合わせる（syncFromCloud(adopt)）。入門者の読みかけセットを今の本数まで縮める（shrinkActiveSet）。読む1本が変わったときに、その1本に属していたクイズ保存と段を落とすのもここ。

lib/services/learning_progress_store.dart
学習の進み具合（セットのカーソル・いまの段・クイズの進行）を端末に1レコードで持つ。旧3キー（daily_set_progress / saved_confirmation_quiz / saved_summary_quiz）からの移行もここ。

lib/presentation/providers/quiz_provider.dart
クイズ状態管理（initial→pending→generating→ready→answering→result→summary）。保存した進行は持ち主（確認クイズ=例文ID / まとめクイズ=セットID）が今の対象と一致するときだけ復元する。

lib/presentation/providers/loading_hold_provider.dart
読み込み中の Tips を、読み込み後も右矢印が押されるまで残すかの状態（例文生成・まとめクイズ）。正本は学習レコード（learning_progress_store）の tipsHeldSentenceId・summaryQuizTipsHeld で、再起動しても矢印から。

lib/presentation/providers/learning_stage_provider.dart
学習タブの段（例文/まとめクイズ）と、全画面の例文が出ているか（下のタブの明暗を決める）。

lib/presentation/providers/sentence_marks_provider.dart
確認クイズに正解した例文の ID と、お気に入りの付け外し（画面をまたいで即時に反映）。

lib/presentation/providers/subscription_provider.dart
ティア状態（free/premium）。Firestoreと同期、課金サービス連携。月額・年額・買い切りのどれを買うかは purchase(plan:) で選ぶ。無料トライアル対象ならトライアル付きで買う。

lib/presentation/providers/settings_provider.dart
ユーザー設定（初回起動フラグ、テーマ、生成パラメータ、フォント、アプリ言語）。

lib/presentation/providers/tts_provider.dart
タイ語発音再生のText-to-Speechサービスと、端末に覚えておく再生速度。

lib/presentation/providers/notice_provider.dart
お知らせ（全員宛て＋本人宛て）の購読（送信した瞬間に届く）と、一覧でどこまで読んだかの記録。赤い点の有無もここで決める。

lib/presentation/providers/leaderboard_provider.dart
語彙スコアランキング（leaderboard コレクション）。上位100人のストリームと、自分の順位（count集計。一覧の外でも出せる）。同点は同順位。

lib/presentation/providers/vocab_stats_provider.dart
語彙スコア・語彙テストの受験日と測定値。users/{uid} の共有listenerから受け取る。

lib/presentation/providers/streak_provider.dart
連続日数（クイズを1問でも解いた日を数える）。1日空いても翌日12時までに解けばつなぐ救済（7日に1回）と、その案内の予約時刻もここ。端末の daily_activity に記録し、最長・直近7日・次の節目（7/14/30日）を出す。

lib/presentation/providers/remaining_quota_provider.dart
users/{uid} を監視する唯一のlistener（userDocSnapshotProvider）。残回数・Premium・体験トライアル・語彙がこの1本を共有する。

## Screens

lib/presentation/screens/splash_screen.dart
アプリ初期化中のローディング画面。

lib/presentation/screens/home_screen.dart
メイン画面。3タブナビゲーション（今日/復習/設定）、配信例文の取り込みと通知タップの受け口、起動時の初回ロード。

lib/presentation/screens/learning_screen.dart
学習タブの段（例文→まとめクイズ）の進行。確認クイズは例文の上のシートで開く。次のセットへ進めてよいかの判定（shouldAdvanceDailySetCursor）はここ。

lib/presentation/screens/today_screen.dart
今日の例文。SentenceFeed に今日のセットを渡し、読み進めた位置の保存・確認クイズの先読み・計測をする。エラーや例文が無いときの画面もここ。

lib/presentation/screens/notified_sentence_screen.dart
通知をタップしたとき・未読の配信があるままアプリを開いたとき、いまの画面の上に重ねて開く例文の画面。閉じると元の画面（クイズの途中など）に戻る。

lib/presentation/screens/detail_screen.dart
例文詳細の旧画面。アプリでは explanation_sheet.dart に置き換え済みで、ストア画像・投稿用動画の書き出しだけが使う。

lib/presentation/screens/history_screen.dart
すべての例文（検索・お気に入り・削除）。履歴タブの右上から開く。

lib/presentation/screens/quiz_screen.dart
クイズ画面（問題出題、回答、結果確認）。進み具合は上端の金の帯とAppBarの「2 / 5」（QuizProgressCounter）で示し、正誤は緑と朱、進む導線は下端の固定バー。ヒント（発音→訳文の2段階、使い切っても不活性で残す）は5問テストのみ。確認クイズはヒント無しで例文へ戻るだけ。

lib/presentation/screens/settings_screen.dart
設定画面。語彙スコアの深藍カード＋Free向け課金導線を先頭に置き、以下はアカウント/学習設定/表示/アプリについての4カード（見出し＋罫線区切り）。毎日例文の通知はオンの時刻を並べた1行で、通知時刻一覧へ入る。

lib/presentation/screens/notification_schedule_screen.dart
毎日例文の通知時刻一覧（アラーム風）。トグルでオン・オフ、行タップで時刻変更。free は1枠＋プレミアム案内、premium は3枠＋例文セット入れ替えの注意書き。開いたときにプラン変更を検知して枠を作り直す。

lib/presentation/screens/paywall_screen.dart
プレミアム課金UI（全画面ページ PaywallScreen）。深藍の表題カード＋比較表＋プラン選択（月額／年額／買い切りを横3列。月額しか引けない環境では選択を出さず従来の1本道）＋開示文・復元リンクを1本のスクロールに載せ、購入ボタンだけ下端に固定。導線は設定・クイズ画面配下。自動表示は初回のまとめクイズのあと（onboarding_paywall.dart）とトライアルの開放案内・終了案内（source=trial_ended）で、他はタップ起点。加入中の人には購読したストアの管理・解約ページへのリンクを出す。

test/screenshots/paywall_review_screenshot.dart
App Store 審査用スクショ（課金画面）の生成。商品を差し込んで描くので、ストア反映を待たずに買い切り込みの画面が撮れる。出力は build/appstore/paywall_review.png。

test/screenshots/guide_screenshot.dart
ガイド画面（タイ文字・発音・語順・声調）を PNG に書き出す。SCREEN・言語・高さを dart-define で切り替え、FROM で見出しの欄だけを切り出す（X のガイド投稿でも使う）。

test/screenshots/listen_mock_screenshot.dart
聞き流し再生（トラック版）のUI案（履歴から追加・トラック一覧・中身とミニバー・再生画面）を1枚のPNGに並べるモック。

test/screenshots/pass_effect_mock_app.dart
合格演出のアニメーションを例文詳細の見た目でシミュレーターに出すモック（flutter run -t、場面・スロー切替）。

test/screenshots/first_run_flow_mock_app.dart
初回動線（ヒアリング → 1例文 → まとめクイズ → ペイウォール → 通知の案内 → 2セット目）と復習タブを、本物の画面で Firebase なしに触れるモック（flutter run -t、START=learn / set2 で途中から）。

test/screenshots/vocab_test_mock_items.dart
初回動線モックの語彙テストに出す単語（順位・単語・訳）。scripts/bank_out の写し。

test/screenshots/pronunciation_result_mock_app.dart
発音採点の結果画面（本物の PronunciationPractice）をシミュレーターに出すモック（flutter run -t、点数・例文・外し方・言語を切替）。

test/screenshots/recognition_notice_mock_app.dart
発音練習で子音・母音を判定できなかったときの案内（RecognitionNotice）を、本物の判定結果画面に載せてシミュレーターに出すモック（flutter run -t、端末・状態・ダウンロード結果・言語を切替）。

test/screenshots/recognition_notice_screenshot.dart
判定できないときの案内を iOS／Android の各状態で PNG に書き出す。

test/screenshots/tips_quiz_mock_app.dart
コツ問題の初期案（発音・語順の2問）を、まとめクイズの見た目でシミュレーターに出すモック（flutter run -t）。

test/screenshots/notif_coach_mock_app.dart
通知をオンにする案内ダイアログ（NotificationCoachDialog：スースー＋届く時刻の選択）を Firebase なしでシミュレーターに出す確認用モック（flutter run -t、ja/en 切替）。

test/screenshots/first_set_notif_mock_app.dart
初回まとめクイズ後の「次のセットへ」→ペイウォール→閉じて読み込み中に通知の案内、の流れを確かめるモック（flutter run -t、プレミアム切替あり）。

test/screenshots/review_notify_mock_app.dart
通知を1日に複数回設定するUI案（アラーム風の3枠固定・トグルで出し入れと届く通知）をシミュレーターで触るモック（flutter run -t）。

test/screenshots/notify_mascot_mock_app.dart
毎日例文の通知にスースー（絵・ひとこと）を出す案をロック画面風に見比べるモック（flutter run -t、時間帯・未読回数で表情とセリフが変わる）。

test/screenshots/ranking_mock_app.dart
ランキング画面を Firestore なしのダミーで出し、自分のスコアを切り替えて帯の表示を確かめるモック（flutter run -t）。

test/screenshots/vocab_cap_sheet_mock_app.dart
語彙スコア100到達の課金シート（VocabCapSheet）を ja/en/ko 切替で出し直し、ペイウォールまで進めるモック（flutter run -t）。

test/screenshots/paywall_mock_app.dart
ペイウォールを Firebase・ストアなしでシミュレーターに出すモック（商品は差し込み、flutter run -t）。

test/screenshots/review_premium_mock_app.dart
上限到達（free）の訴求画面を出すモック。ボタンから課金画面へ進める（flutter run -t）。

test/screenshots/premium_copy_screenshot.dart
有料版の説明（ペイウォール・プラン表・体験終了ダイアログ・語彙100シート）を PNG に書き出す見比べ用。

test/screenshots/pronunciation_cap_mock_app.dart
free が発音採点を1日10回使い切ったときの発音練習シートの案（残り回数表示／上限カード）を出すモック（flutter run -t）。

test/screenshots/server_recognition_mock_app.dart
iOS でタイ語の端末内認識データが無い人向けに、Apple のサーバーで判定する方式の最初の画面案（実装済み。本番は server_recognition_consent_sheet 等）を出すモック（flutter run -t）。

test/screenshots/streak_burst_screenshot.dart
連続日数が伸びたときの炎の演出を、日数（3/7/14/30/100）ごとに PNG に書き出す（見た目確認用）。

test/screenshots/mascot_mock_app.dart
マスコット「スースー」を本物の QuizScreen（まとめクイズ）で、正誤の欄・結果画面（正解数とスコアの伸び別）・表情5種の動きを切り替えて確かめるモック（flutter run -t、CASE=summary 等で開始画面）。

test/screenshots/streak_burst_mock_app.dart
連続日数の炎の演出を、日数ボタンで何度でも出してシミュレーターで確かめるモック（flutter run -t）。
test/screenshots/loading_tips_levels_app.dart
読み込み中の Tips を段階（語彙スコア）ごとのタブで一覧するモック（flutter run -t）。

test/screenshots/loading_tips_mock_app.dart
読み込み中の Tips（LoadingCard）と読み込み後の右矢印を、言語・待つもの・読み込み時間を変えて確かめるモック（flutter run -t）。

test/screenshots/notify_schedule_screenshot.dart
通知時刻の設定画面を Firebase なしで描画して PNG に書き出すモック（X 告知・見た目確認用）。プラン（premium/free）・言語を dart-define で切り替える。

test/screenshots/settings_screenshot.dart
設定画面を Firebase なしで描画して PNG に書き出す見た目確認用モック。プラン（trial/free/premium）・言語・高さを dart-define で切り替える。

test/screenshots/contact_form_screenshot.dart
ご意見・お問い合わせ画面を Firebase なしで描画して PNG に書き出す見た目確認用モック。言語を dart-define で切り替える。

lib/presentation/screens/ranking_screen.dart
語彙スコアの全期間ランキング。自分の順位カードを上に置き、その下に上位100人を張り出す。表示名はサーバー採番のタイ人名。

lib/presentation/screens/notice_list_screen.dart
これまでのお知らせの一覧。設定タブのいちばん上から開く。未読の行には中身を開くまで赤い点を付ける。

lib/presentation/screens/guide_list_screen.dart
ガイドタブ。使い方・タイ文字・発音・声調・語順の各ガイドへの入口を色付きのカードで並べる。

lib/presentation/screens/guide_screen.dart
アプリの使い方を1枚にまとめた説明書。並びは 概要 → 学習のコツ → 各機能の役割 → 操作のしかた。初回起動では出さず（初回は簡易版 quick_guide_screen.dart）、ガイドタブの「使い方ガイド」から読む。概要は learning_flow_steps.dart。画面に重ねるコーチマークは持たない。要所には guide_figures.dart の図を挟む。

lib/presentation/screens/quick_guide_screen.dart
初回起動の使い方の簡易版（1画面）。学習サイクル3段（例文→確認クイズ→まとめクイズ）と、各クイズで何を選ぶかを矢印でつないで見せる。ヒアリングの後・語彙テストの前。

lib/presentation/screens/interview_screen.dart
初回起動で最初に出すヒアリング4問（この後に使い方ガイド→語彙テスト）（スキップ不可）。前置きの1枚に既存アカウントのサインイン入口。応答は挟まず、最後に1画面だけ回答に寄せた考え方を出す。回答は端末保存＋users docで、level は語彙テストの開始段に使う。

lib/presentation/screens/vocab_test_screen.dart
語彙テスト。4択を1段（6問）ずつサーバーから受け取る（階段 V2：飛ばし・戻りあり）。「ここで終える」で通過した段までで測る。初回は使い方ガイドの直後（mandatory: 戻る・スキップ無しで必ず測る）、以後は設定から。プレミアム限定。

lib/presentation/screens/tone_guide_screen.dart
タイ語声調システムのチュートリアル。

lib/presentation/screens/pronunciation_guide_screen.dart
タイ語の発音ガイド（読みの記号・有気/無気・母音の長短・似た母音・語末子音・会話での崩れ）。設定から開く。語の札を押すと読み上げる。

lib/presentation/screens/thai_script_guide_screen.dart
タイ文字ガイド（文字のしくみ・よく使う子音・母音の位置と長短・声調記号・単語の分解）。設定から開く。文字と語の札を押すと読み上げる。

lib/presentation/screens/word_order_guide_screen.dart
タイ語の語順ガイド（話題・語順・修飾・前置詞・比較・否定・疑問・助動詞・動詞連続・結果の動詞・動詞の重ね（ๆ）・丁寧語尾）。例文は語のチップで見せる。設定と並び替え問題の解答から開く。

## Widgets

lib/presentation/widgets/guide_section_anchor.dart
ガイド画面の節を包み、指定された節なら開いた直後にそこまでスクロールする。

lib/presentation/widgets/mascot.dart
マスコット「スースー」（タイの闘魚ベタ）の絵。表情5種は assets/mascot/ の静止画で、出たときの動き（喜ぶと跳ねて泡、がっかりは沈んで波紋）を重ねる。

lib/presentation/widgets/tone_shift_tip_table.dart
子音クラスごとの声調変化の Tips を「記号・例・声調」の表にする部品と行の読み取り。読み込み中の Tips と TikTok・YouTube のカード画像で共用。

lib/presentation/widgets/floating_actions_layout.dart
ボタンを中身の上に浮かせる枠。親指の位置に1つ置く ThumbActionLayout（クイズの矢印。例文の「確認」と同じ位置）と、下端に置く FloatingActionsLayout（初回の前置き・使い方・語彙上限のシート）。

lib/presentation/widgets/next_arrow_button.dart
先へ進むボタン（丸い矢印。縦に送る確認クイズだけ下向き）。読み込み・フィードの最後・確認クイズ・まとめクイズで共用。

lib/presentation/widgets/loading_tip_carousel.dart
読み込み中の Tips（タップで次へ、3行をふわっと出す）と、それを載せる生成待ちのカード（LoadingCard。読み込み後は右矢印のボタンに替えられる）。例文・クイズの読み込みで共用。

lib/presentation/widgets/tone_guide_offer.dart
ヒアリングで「声調が難しい」と答えた人へ声調ガイドを1回だけ勧めるカード（今日タブ、確認クイズを1問解いた後から）。

lib/presentation/widgets/vocab_retest_offer.dart
30日以上あけて戻ったプレミアムの人へ語彙テストの受け直しを勧めるカード（今日タブ。復帰判定は端末の前回表示日）。

lib/presentation/widgets/sign_in_reminder_banner.dart
匿名ユーザーへ3日非アクティブでの進捗削除を警告しサインインを促すバナー（今日タブ）。告知は3日だが実削除は7日（ANON_INACTIVE_DAYS）で意図的にずらしている。

lib/presentation/widgets/level_up_dialog.dart
語彙レベルアップ時のお祝いアニメーションダイアログ。

lib/presentation/widgets/vocab_cap_sheet.dart
free の語彙スコアが100に張り付いているとき、まとめクイズの結果に3日おきに出す課金シート（到達の祝い・段／テスト結果との比較・特典・ペイウォール導線）。

lib/presentation/widgets/vocab_level.dart
語彙レベルの区切り（入門〜上級）とラベル・アイコン、free の語彙スコア上限。

lib/presentation/widgets/streak_widgets.dart
連続日数の表示。学習画面ヘッダーのチップ（StreakChip）と設定画面の週の帯カード（StreakCard）。節目ごとに炎のチップが温まる。連続が伸びた日はクイズの回答画面でもその場で中央に達成カード（StreakCelebrator→StreakBurst）を出し、7/14/30/50/100日は光の筋・紙吹雪・振動で祝う。

lib/presentation/widgets/tablet_width_limit.dart
iPad など幅の広い画面で、アプリ全体を最大680ptの縦長の列にして中央に寄せる（MaterialApp.builder で適用）。

lib/presentation/widgets/topic_picker.dart
例文テーマ選択のシート（例文の背景と同じ色のタイル。設定・まとめクイズの結果で共用）とラベル整形ヘルパー。

lib/presentation/widgets/sentence_audio_player.dart
例文全文の再生／停止＋リピート再生と、単語単位の頭出しバー。

lib/presentation/widgets/sentence_audio_section.dart
例文の下の「お手本を聞く／発音練習」2ボタンと、押したときに開く再生バー・録音UI。学習タブと例文詳細で共用。

lib/presentation/widgets/spelling_breakdown_view.dart
綴りの分解のマス・声調の決まり方・語の詳細に載せる節。クイズの答え合わせ・声調ダイアログ・復習の語の詳細で共用。

lib/presentation/widgets/tone_shift_table.dart
子音の階級ごとの声調変化表。声調ダイアログ・声調ガイド・綴りの分解で共用。

lib/presentation/widgets/thai_highlight.dart
例文中の学習単語を金で示す TextSpan 生成（深藍面の金地・紙面の色のみ・発音の3種）。

lib/presentation/widgets/word_order_example.dart
語順の例文を語ごとのチップ（タイ文字・読み・意味）で並べる表示。語順ガイドと使い方ガイドの図で使う。

lib/presentation/widgets/learning_flow_steps.dart
学習の流れ3段（例文を読む→確認クイズ→まとめクイズ）。使い方ガイドの概要で使う。

lib/presentation/widgets/guide_figures.dart
使い方ガイドに載せる模式図（例文カードの構成・発音判定の色・確認クイズの導線・語順）。画面写真は使わず、文言はl10nから引く。

lib/presentation/widgets/plan_compare_table.dart
無料版とプレミアムの比較表（例文・テーマ・語彙スコア・発音採点）。使い方ガイドとペイウォールで共通に使う。

lib/presentation/widgets/notify_hour_sheet.dart
毎日例文の通知時刻を1時間単位で選ぶシート（設定の通知時刻一覧と通知の案内ダイアログで共用）。

lib/presentation/widgets/notification_coach_dialog.dart
毎日例文通知をすすめる案内ダイアログ（スースーの吹き出し＋届く時刻の選択＋通知の見本）、表示判定、まとめクイズ完了時に出す流れ（maybeShowNotificationCoach。選んだ時刻を通知時刻に保存してからOS許可を要求）。

lib/presentation/widgets/premium_lifetime_migration_dialog.dart
月額の既存プレミアムユーザーへ、買い切りプラン新設と無料移行を知らせるダイアログ。追加料金なし。自動更新はこちらから止められないので、停止が要ることを同じ画面で伝える。案内→ローディング→完了/失敗まで通す showLifetimeMigrationFlow を持つ。dev は設定から手動表示（サーバーには投げない）。

lib/presentation/widgets/premium_trial_ended_dialog.dart
プレミアム体験トライアル終了を伝えて登録へ誘導するダイアログ。起動時に一度だけ表示。失う実数（例文の回数、語彙テストで測った値→free上限）だけを並べる。

lib/presentation/widgets/notice_sheet.dart
お知らせを下から出すシート。古い版のアプリには「アップデートする」（ストアを開く）を付ける。一覧から押したときだけ開く。

lib/presentation/widgets/premium_trial_started_dialog.dart
後から配られたプレミアム体験の開放を伝えるダイアログ（premium_trial_backfilled_at が目印）。課金は勧めない。

lib/presentation/widgets/first_set_steps.dart
最初の例文（端末で1つ決める）の ID と、済んだ手順（解説・確認クイズ）の保持。案内の表示は sentence_feed.dart。

lib/presentation/widgets/first_set_cycle_bar.dart
最初の1セット（例文1つ）の間だけ全画面の例文の上に出す、例文→確認クイズ→まとめクイズの現在地。

lib/presentation/widgets/sentence_feed.dart
例文を1画面1本で縦スワイプする画面（上のバー・右の操作・最初の例文の案内・最後のページ）。学習タブと復習タブで共用。

lib/presentation/widgets/explanation_sheet.dart
例文の解説を下から出すシート（訳・使い方・単語・語順ガイド・共有）。開く入口は showExplanationSheet。

lib/presentation/widgets/confirmation_quiz_sheet.dart
確認クイズ1問を下から出すシート。答えて「次へ」で閉じると true を返す。

lib/presentation/widgets/floating_tab_bar.dart
下のタブ。画面に浮かせた半透明のカプセル（Scaffold の extendBody と組で使う）。選択の面が滑って移り、なぞっても選べる。

lib/presentation/widgets/topic_style.dart
テーマごとの背景色とアイコン（全画面の例文・復習のサムネイル）。

lib/presentation/widgets/detail_guide_card.dart
最初の例文の詳細でだけ出す「この画面でできること」カード（発音・使い方・声調ルール、押すとその場所へ寄せる）。
test/presentation/widgets/detail_guide_card_test.dart
案内カードの戻る導線の出し分け（学習タブから・クイズ未完了のときだけ）のテスト。

lib/presentation/widgets/swipe_back.dart
右フリックで前画面へ戻すラッパー。Cupertinoの戻るジェスチャが左端20px限定なので、その補助として全面で拾う。

lib/presentation/tone_explanation_dialog.dart
語の文字の解説ダイアログ（音節分解・綴りの分解・声調）。

## Services

lib/services/purchase_service.dart
アプリ内課金（iOS/Android）と購入検証。月額・年額サブスクと買い切り（iOSのみ）の3商品を扱う。

lib/services/storefront_service.dart
ダウンロード元のストア地域取得。初回起動時のアプリ言語決定にだけ使う。

lib/services/tts_service.dart
タイ語発音のText-to-Speechエンジン。Android でタイ語の声が無いときは thaiVoiceMissing を流し、音声データの取得画面を開ける。お手本の全文（speakSentence）はサーバー音声を just_audio で鳴らし、取れなければ端末の読み上げに戻す。

lib/services/sentence_listen_controller.dart
全画面の例文の「聞く」と解説シートの音声ボタン（再生・停止・読み込み中）の制御。

lib/services/sentence_audio_cache.dart
お手本のサーバー音声（getSentenceAudio）を取って端末に保存する（30MB を超えたら最後に聞いたのが古い順に消す）。保存済みならオフラインでも鳴る。取れなければ null。

lib/services/streak_rescue_notifier.dart
連続日数の救済の案内（休んだ翌日の朝9時）を端末内通知で予約・取り消しする。サーバーは使わない。

lib/services/push_notification_service.dart
FCMトークン・タイムゾーン・配信時刻（notify_hours / notify_utc_hours と先頭の preferred_generation_hour）をusers/{uid}に登録。OSの通知許可とアプリ内設定の突き合わせも行う。

lib/services/app_version_reporter.dart
起動時に users doc へ app_version / app_build_number / last_opened_at を記録。サーバー側の機能出し分け判定に使う。

lib/services/reinstall_detector.dart
入れ直し・機種変更で first_open が付いた人の判定（初回導線の離脱と見分ける）

lib/services/sentence_view_marker.dart
画面に出した例文へ既読（viewed=true）を付ける。未送信ぶんは端末に溜め、起動時に流す。まとめクイズが未読の例文を出さないために要る。

lib/services/review_prompt_service.dart
ストアのレビュー依頼をOSダイアログで出す（iOS: AppDelegate、Android: ReviewPromptChannel.kt）。まとめクイズの結果（2回目以降・累計10問・語彙スコア+3語以上）でだけ発火し、1ユーザー1回きり。

lib/services/interview_reporter.dart
初回ヒアリングの回答を users doc へ記録（interview / interview_answer_count）。属性別の定着分析に使う。送信できるまで起動のたびに再送。

lib/services/onboarding_progress_reporter.dart
初回導線の各画面（ガイド・語彙テスト・生成開始・最初のまとめクイズ後のペイウォール）に入った／抜けた時刻を users doc の onboarding へ記録。生成前にどこで閉じたかを1人ずつ追う。

lib/services/onboarding_paywall.dart
初回のペイウォールを1セット目のまとめクイズの「次のセットへ」で一度だけ出す（語彙テスト100語超の人は2セット目）（初回導線の終わりに端末へ保留を立てる）。スコアの伸びで見出しの一言を変える。

lib/services/daily_sentence_service.dart
users/{uid}/sentences を updated_at の差分同期でローカルSQLiteへ反映する（配信・自分で生成した例文の取り込み、ほかの端末でのお気に入り・削除）。まっさらな端末だけ全件読む。未取り込みの配信セット（DailySentenceSet）を古い順に返す。`last_opened_at` と配信バックオフの段階リセット（開いたら毎日に戻す）も更新する。アカウント切替時は自分で生成した例文を取り込み直す（restoreHistory）。ユーザーが消した例文（deleted_sentences）は取り込まない。

lib/services/sentence_remote_state.dart
お気に入り・削除を Firestore の例文docへ書き、ほかの端末へ伝える（favorite / deleted / updated_at）。

lib/services/uvm_update_queue.dart
クイズ回答のUVM更新（updateUvm）を送れるまで端末に溜め、起動・復帰時に古い順に送り直す。

lib/services/quiz_stats_sync.dart
クイズ累積統計（総回答数・正解数・連続日数）を learning_state/quiz_stats で端末間共有する。連続日数は解いた日の記録（recent_dates）から数え、遅れて届いたセッションも連続に数える。送れないセッションは端末に溜め、旧版で貯めた端末の統計は1回だけ合算する。

lib/services/streak_sync.dart
連続記録の日付（解いた日・救済した日）を learning_state/streak で端末間共有する。日数は端末で数え直す。旧版の端末の分は quiz_stats の recent_dates から補う。

lib/services/daily_set_progress_store.dart
例文セットの進行位置（DailySetProgressSnapshot）の Firestore 読み書きと、端末間の単調マージ（mergeDailySetProgress）。位置の正本は例文ID（active_sentence_id）で、番号はその並びでの写し。待機列から溢れて捨てたセット（dropped_set_ids）は端末だけに持ち、Firestoreへ送らない。

## Thai Language Processing (Dart)

lib/core/thai_tone_analyzer.dart
ルールベースのタイ語声調分析（子音クラス、音節タイプ、声調記号）。

lib/core/spelling_breakdown.dart
単音節の綴りを頭子音・母音・末子音・声調に分ける（サーバーの spellunit の移植）。対応表は assets/spelling_forms.json。

lib/core/pronunciation_text.dart
ローマ字発音表記のサニタイズ（TLTK由来のバックスラッシュ混入を除去）。

## Pronunciation Practice (声調の発音判定)

lib/core/pronunciation/pitch_track.dart
F0系列の前処理。Hz→セミトーン変換とメディアンフィルタによるオクターブ誤り除去。

lib/core/pronunciation/speaker_range.dart
話者の声域推定と正規化。録音から自己推定し、不安定なときは蓄積プロファイルで代替する。

lib/core/pronunciation/tone_contour.dart
5声調の標準ピッチカーブ定数と、音節の声調列からお手本カーブを組み立てる処理。

lib/core/pronunciation/dtw.dart
DTWでお手本カーブと録音ピッチを対応づける（音節境界の推定を兼ねる）。

lib/core/pronunciation/pronunciation_scorer.dart
音節ごとの採点。レベル誤差（高さ）と形状誤差（動き）の2軸で ○/惜しい/× を出す。

lib/core/pronunciation/pronunciation_analyzer.dart
発音判定のパイプライン全体。マイク・UIに依存しない純粋関数で、録音なしでテストできる。

lib/domain/sentence_tone_spans.dart
単語分解から音節の声調列と語↔音節の対応を作る（thai_text の空白＝節の切れ目も拾う）。

lib/core/pronunciation/transcript_match.dart
音声認識の結果と例文を語単位で照合し「通じたか」を返す。声調とは別軸の検査。

lib/core/pronunciation/word_verdict.dart
語ごとの声調判定と、声調＋発音を1本の帯にまとめる総合判定。

lib/core/pronunciation/pass_tier.dart
発音練習の到達段階（80点で合格・90点でタイ人レベル）と、称号を出してよい結果か（音声認識が使えた回だけ）。

lib/core/pronunciation/pronunciation_coach.dart
採点結果から「次の1回で直す点」を1つだけ選ぶ。判定の2軸（形・入り方）をそのまま使う。

lib/core/pronunciation/segment_coach.dart
通じなかった語の子音・母音の直し方を1つ選ぶ。日本語話者が外しやすい順の優先表。

lib/services/speech_capture_service.dart
ネイティブのマイク収録との橋渡し。マイクは1箇所だけが握り、PCMと端末内音声認識へ分岐する（Android は API 33 以降）。

lib/services/server_recognition_consent.dart
iOS で端末内のタイ語認識データが無いとき、Apple のサーバーで認識してよいかの同意を端末に保存する。

lib/presentation/providers/server_recognition_provider.dart
サーバー認識の同意（null=未同意/true/false）を画面に渡すプロバイダ。設定スイッチの出し分けにも使う。

lib/presentation/widgets/server_recognition_consent_sheet.dart
発音練習で「Apple のサーバーで判定する」を押したときの同意シート。

lib/services/pitch_recorder_service.dart
収録からF0抽出まで。YINは重いので抽出は必ず別isolate（compute）で回す。

lib/presentation/providers/pronunciation_provider.dart
発音練習の状態管理（録音→判定→永続化）と、声調別集計・最弱声調の算出。

lib/presentation/widgets/pronunciation_practice.dart
例文詳細の発音練習セクション。点数リング（合格・タイ人レベルの演出付き）と語ごとの判定チップ、選択した語のピッチカーブ・お手本再生・直し方。

---

lib/presentation/widgets/pronunciation_sheet.dart
ホームの例文カードから発音練習を開くボトムシート。お手本の再生バー＋ pronunciation_practice。

---

## Cloud Functions — JavaScript/TypeScript

functions/javascript/src/index.ts
Authトリガー2本のエントリーポイント。

functions/javascript/src/onUserCreate.ts
Authユーザー作成時にクォータとプレミアム体験期限を初期化。

functions/javascript/src/deleteUserData.ts
Authユーザー削除時にFirestoreの関連データを削除。

functions/javascript/src/constants/quota.ts
Authユーザー初期化で使うクォータと体験期間の定数。

functions/javascript/src/utils/notifyUtcHour.ts
配信希望時刻が対応するUTC時刻を算出。

functions/javascript/src/utils/premium.ts
プレミアム体験期限をJSTの日次境界へ揃える。

---

## Cloud Functions — Go

functions/go/testdata/
Python/JavaScriptからの移行時に確定した回帰テスト用goldenデータ。旧ランタイムなしでGo実装の互換性を検証する。

functions/go/internal/thainlp/data.go
移植用データのembedとロード。trigramからBiCount/Count/Type等をTLTKと同じ手順で導出する。

functions/go/internal/thainlp/thainlp.go
Thai NLP公開APIのGo版のエントリ定義。

functions/go/internal/thainlp/wordparse.go
語組み立てと音素確定のGo版。ProbPhone/SelectPhones/相互情報量（呼び出し内で累積）。移植済み。

functions/go/internal/thainlp/th2ipa.go
preprocess/g2p/th2ipaのGo版。IPA正規化まで。移植済み。

functions/go/internal/thainlp/pronunciation.go
IPA→声調記号付きローマ字変換のGo版（pronunciation.py相当）。移植済み。

functions/go/internal/thainlp/postag.go
POSタグ付けのGo版。unigram(tud)辞書引きとaveraged perceptron(orchid_ud)。移植済み。

functions/go/internal/thainlp/sylrule.go
th2ipa の音韻規則テーブル(PRON 2223本/stable/AK/EngAbbr)のロード。regexp2で先頭一致。

functions/go/internal/thainlp/sylparse.go
音節解析のGo版。チャートDP・ReplaceSnd/ToneAssign/TransformSyl・Witten-Bell対数確率。移植済み。

functions/go/internal/thainlp/tokenize.go
単語分割(newmm)・音節分割のGo版。TCC・Trie・最長一致・rejoin_formatted_num。移植済み。

functions/go/internal/thainlp/posjapanese.go
nlp.py の _tag_words/get_pos_japanese のGo版。override→形容詞辞書→pos_lexicon→unigram→perceptronの順。หก・คืน・แบบนี้ は前後の語で分ける。

functions/go/internal/thainlp/data/pos_lexicon.json
tud に無い語の品詞（UD タグ）。prod プールの未知語を Codex で品詞付けしたもの（2026-11-16）。

functions/go/functions.go
Cloud Functions(2nd gen, goランタイム)のエントリポイント登録。gcloudの--entry-pointがここの名前を指す。

functions/go/reset_learning_data.go
resetLearningData の Go 版。学習データを全消しし free のクォータに戻す。resetLearningData.ts と等価。

functions/go/internal/callable/callable.go
Firebase callable プロトコルのGo実装。{"data"}/{"result"}/{"error"}電文・IDトークン検証・CORS。

functions/go/internal/callable/number.go
callable の data に載る整数を読む。Flutter SDK が int を包む Int64 ラッパーも解く。

functions/go/internal/appver/appver.go
クライアントの app_version（"1.4.11" 形式）による機能出し分けの比較。配信本数・既読トラッキングの可否判定で共用する。

functions/go/cmd/spellforms/main.go
アプリ同梱の綴りの対応表（assets/spelling_forms.json）を書き出す。spellunit の読みを優先し、無い音節は G2P で読む。

functions/go/internal/fbapp/fbapp.go
Firebase Admin(Firestore/Auth)クライアントの遅延生成シングルトン。

functions/go/internal/quota/quota.go
生成回数クォータ定数と、ティア変更時のリセット値を返す Reset()。constants/quota.ts の移植（両者を一致させること）。premium の例文は無制限（大きな値を毎日入れ直す形）。

functions/go/cmd/local/main.go
デプロイ前のローカル起動用。FUNCTION_TARGETで関数を選ぶ。

functions/go/reset_learning_data_live_test.go
resetLearningDataを実Firestoreに対して回す検証テスト。LIVE_FIRESTORE_TEST=1のときだけ実行。

functions/go/update_uvm.go
updateUvm の Go 版。クイズ結果からUVMを更新する。uvm_handlers.py と等価。

functions/go/vocabtest.go
startVocabTest / submitVocabTest。語彙テストの出題・採点・途中終了（quit）と estimated_vocab の書き込み。階段の版（V1/V2）はクライアントの宣言で決めセッションに残す。全員1段目から出題。プレミアム限定＋月1回（開始時刻を起点に30日、中断のやり直しのみ同一期間内3回まで）。

functions/go/cmd/dedupsentences/main.go
同じ key_word・同じ本文の例文 doc が複数ある人について、新しい1本を残して残りに削除印を付ける一回きりの掃除（既定は dry run）。

functions/go/cmd/resyncvocab/main.go
全ユーザーの estimated_vocab を今の推定式で計算し直す（既定は dry run、-write で元の値を保存してから書く）。

functions/go/internal/uvm/model.go
UVMの純粋関数（UpdateP / GuessRate / MovingAvg / EstimateVocab）と定数。P の更新は尤度比（推測率 g・うっかり率 s）。旧 α 則は UpdatePAlpha として golden 用に残す。

functions/go/internal/uvm/store.go
UVMのFirestore層。batch_update_uvm / sync_estimated_vocab / publish_leaderboard_vocab。出題形式ごとの証拠の強さ（Result.FormatScale）もここで効かせる。

functions/go/internal/uvm/accuracy.go
まとめクイズの直近20問の正誤（users の summary_recent）を記録し、正答率でスコアの基準を 0.41〜0.49 の4段に変える。

functions/go/internal/uvm/acccutoffsim_test.go
正答率でスコアの基準を変える案（段の数・見る問数）の比較シミュレーション（ACC_CUTOFF_SIM=1 で実行）。

functions/go/internal/uvm/adaptivesim_test.go
語彙スコア・key_word 帯・まとめクイズの範囲を学習状況で動かす案の比較シミュレーション（ADAPTIVE_SIM=1 で実行）。

functions/go/internal/uvm/spellingsim_test.go
綴り4択の証拠係数が estimated_vocab の伸びをどれだけ鈍らせるかのシミュレーション（SIM=1 で実行）。実測の重複（平均3.0回/語）で d30 が2%遅くなる程度。

functions/go/internal/uvm/nickname.go
ランキング表示名の自動採番。nicknames/{小文字名}をCreateで押さえて一意性を担保。

functions/go/internal/uvm/freqrank.go
GCSからfreq_rank_top10000.jsonを読みキャッシュする。

functions/go/internal/uvm/vocabtest.go
語彙テストの純ロジック。段の昇降・早期終了・スコア変換・出題の組み立て・測定値が支える下限。階段 V1（11段・上限3000）と V2（15段・上限4000、5問で1段・全問で2段飛ばし＋戻り）、途中終了の採点。1段6問・5問通過。語ごとのPには触らない。

functions/go/internal/uvm/vocabtest_items.go
GCSから vocab_test_items_<lang>.json（出題語と訳）を読みキャッシュする。

functions/go/internal/spellunit/code.go
音節形コード（sylform_var.json のキー）を頭子音・母音・末子音・声調に分ける。綴り→コードの逆引きも持つ。単音節だけが対象。

functions/go/internal/spellunit/question.go
綴り4択のダミー生成（1次元だけ変えた非語・表示長一致・毎回変える）。

functions/go/internal/spellunit/parts.go
綴りを頭子音・母音・末子音・声調に分けて読みと文字を付ける（答え合わせの表示用）。書く順に切った Glyphs も返す。

functions/go/internal/spellunit/segment.go
綴りのどの字がどの部品かを規則で切る。前置母音・二重子音・ห/อ を前に置く頭子音・読まない ร・์ を扱い、組み直して元に戻らなければ文字を出さない。

functions/go/internal/spellunit/display_manual_test.go
全綴りを分解表示にかけて字と部品の対応がズレる形を数える監査（SPELLUNIT_DISPLAY=1 でのみ実行）。

functions/go/internal/spellunit/tonerule.go
声調が決まる3要素（頭子音の階級・生音/死音・声調記号）を綴りから出す。

functions/go/internal/spellunit/spellunit_test.go
コード分解・ダミーが実在語でないことのテスト。

functions/go/internal/spellunit/coverage_manual_test.go
頻度帯ごとの出題可能率の調査（SPELLUNIT_COVERAGE=1 で実行）。上位100語で52%、上位2000語で21%。

functions/go/internal/spellunit/eligible_manual_test.go
綴り4択にできる語の一覧を書き出す（SPELLUNIT_ELIGIBLE_OUT=... で実行）。本番データとの突き合わせ用。

functions/go/set_user_tier.go
setUserTier の Go 版。管理者がtierを切り替える。setUserTier.ts と等価。

functions/go/unverified_limit.go
App Check を通らない LLM 呼び出しの日次回数上限（1人20回・全体200回、JST日付のカウンター）。

functions/go/send_contact_email.go
sendContactEmail の Go 版。Secret Managerのgmail-app-passwordでGmail SMTP送信。メール未入力は匿名扱い（ユーザーIDを載せない）。

functions/go/internal/tier/tier.go
tier手動付与の中核（applyTier）。tierService.ts の移植。tier_grantsに監査ログを残す。

functions/go/internal/mailer/mailer.go
Gmail SMTPでプレーンテキスト送信。件名のRFC2047エンコードとUTF-8宣言を自前で組む。

functions/go/subscription_status.go
subscriptionStatus の Go 版。期限切れpremiumをfreeに戻す。常にHTTPトリガーで、定期実行はCloud Scheduler側で決まる。

functions/go/subscription_status_live_test.go
落とす/残すの判定表を実Firestoreで1件ずつ確認する。全体スキャンは走らせない。

functions/go/daily_batch.go
dailyBatch の Go 版。日次クォータのリセット、匿名ユーザー・重複fcm_tokenの掃除。常にHTTPトリガー。

functions/go/daily_batch_quota_test.go
日次リセットの降格判定のテスト。買い切り（expires_atなし）を落とさず、印の無いストア購入は落とすこと。

functions/go/sentence_audit.go
確認待ちへの取りこぼしを拾う QueueRecentForReview（cmd/poolreview list が呼ぶ）。直近の LLM 生成例文と sentence_flags の不合格の文を、判定を呼び直さず確認待ち（pool_review）へ回す。

functions/go/pool_review.go
確認待ち（Firestore pool_review、1文1 doc・ID はティア・言語・thai_text のハッシュ）への書き込み。本番プールと同じ形の例文・tier・lang・judge 結果・元 doc を持つ。既にある文（確認済み含む）は飛ばす。judge 不合格の文は sentence_flags の sentence_doc から作る。生成直後（例文を保存した後と flag を書いた後）に入れ、判定の結果を judge（ok / ng / none）に付ける。

functions/go/pool_review_test.go
不合格の flag（sentence_flags）を確認待ちの形へ変えるテスト。

functions/go/sentence_audio.go
getSentenceAudio callable。例文の全文のお手本音声（Cloud TTS Chirp3-HD の MP3）を返す。GCS に無ければ作って置く（新しく作るのは1人1日100文まで、tts_usage で数える）。

functions/go/internal/ttsaudio/
お手本音声の声の選択（文末→一人称→BL→ハッシュ）・読ませる文（ๆ を直前の語の繰り返しに、略記の ฯ を落とす）・ファイル名（中身のハッシュ）・生成と GCS 保存（無いときだけ書く）。

functions/go/internal/poolreview/
確認待ちのコレクション名・状態・doc ID と、OK の文を本番プールへ足す処理（重複排除・上限なし）。

functions/go/cmd/poolreview/main.go
pool-review スキルの道具。list（直近48時間の生成例文をその場で確認待ちへ回してから、確認待ちを JSON に）・apply（OK を本番プールへ足す・fix があれば直した文を入れる・NG を rejected）。

functions/go/cmd/poolreview/native.go
ネイティブ確認の道具。sample（-cands で未確認の文から候補を書き出す → -judged で Codex の判定を付け、指摘の文7割・Codex OK の文3割の表をスプレッドシートのタブか CSV に書き、載せた文を status=native、残りを status=screened で確認待ちへ）・sheet（記入待ちの表を書き出し直す）・native（記入済みの表で、OK は残す・案でOK は Codex の直し・FIX は Claude の直しで置き換える・NG はプールから外す。枠ごとの判定数を出す。バックアップを取ってから書く）。

functions/go/cmd/poolreview/codex.go
既存プールの未確認の文を、ネイティブ表を通さず Codex の判定どおりに反映する（codex。OK は確認の印だけ・FIX は置き換え・NG は外す）。

functions/go/internal/poolreview/fixed.go
確認待ちの記録から、直した後の本文を引く（既出例文の出し直しで使う）。

functions/go/internal/poolreview/record.go
poolpatch の直し・削除・追加を、確認と同じ形で pool_review に残す。

functions/go/internal/poolreview/native.go
ネイティブ確認の表（列・判定・直し案の欄）の書き出しと読み込み、FIX の文の組み立て、プール1本への置き換え・削除（EditPool）。

functions/go/internal/poolreview/difficulty.go
プールの文を直すときの難易度。key_word の頻度順位を語彙スコアとみなし、生成と同じ GetDifficulty の【難易度】ブロックと語数の上限を出す。直した文の語数超過を知らせる。

functions/go/internal/poolreview/screen.go
ネイティブ確認の前の Codex の判定（judged.json）の読み込みと、表に載せる文の選び方（指摘の枠と OK の枠）。

functions/go/internal/poolreview/gsheet.go
ネイティブ確認の表を Google スプレッドシートで受け渡す（回ごとにタブを足す・判定をプルダウンに・タブを読む）。認証は ADC から tester の native-sheet サービスアカウントへ成り代わる。

functions/go/quality_check.go
quality.Judge（Jev）を sentence.Checker として包む。生成直後の1文1回きりの判定（ReviewAll）で、不合格なら sentence_flags へ1件書く。キーが無ければ nil（判定なしで動く）。

functions/go/scene_fit.go
場面の候補の採点器（themeshots.FitScorer）を組み立てる。SCENE_FIT_CHECK=0 かキーが無ければ nil（従来の一様な選び方）。

functions/go/sentence_pool.go
プールの1件（poolEntry）の組み立て。ティア別プール（premium: corpus_pool_<lang>.json / free: free_pool_<lang>.json）の振り分け先を持つ。

functions/go/sentence_pool_test.go
プール項目への変換（lang不明・除外語・欠損の除外）のテスト。

functions/go/sentence_audit_test.go
プール候補の抽出条件（premium限定・バンク除外・本文必須）、quality による振り分け、束分けのテスト。

functions/go/internal/sentence/produce_check_test.go
生成直後の品質判定（QualityCheck）のテスト。1文1回だけ判定・不合格は作り直さずセットから外す・判定失敗時は元の文・バンク由来は判定しない。

functions/go/internal/sentence/produce_poolonly_test.go
在庫だけの語（王室の語、uvm.IsPoolOnlyTargetWord）を在庫切れで LLM に回さず、別の語を引き直してセットを埋めるテスト。

functions/go/internal/sentence/reuse.go
未出語だけで例文を作る版（UsesUnseenOnly）で、最低2本に足りないぶんを本人の既出例文（帯の既出語を P の小さい順）で埋める。LLM を呼ばない。出し直しは新しい doc を作り、同じ本文の元 doc に削除印を付けて置き換える（配信は読まれてから）。プールで直した文があれば最新版を出す（latestPooled）。

functions/go/internal/sentence/corpusbank.go
静的コーパス（GCS: corpus_sentences_<lang>.json）と運用中に貯めた例文プール（corpus_pool_<lang>.json）を key_word で索いて返す例文バンク（free・premium 共通）。premium は Pick、free は PickUnseen（用途テーマの未出から抽選）で引く。当たらない語と、ユーザー指定テーマの在庫が無い語が LLM 生成へ落ちる（おまかせは別テーマの在庫で埋める）。

functions/go/internal/sentence/normalize_pos.go
word_breakdown のタガーに無い品詞ラベル（文末詞・受益標識 等）をタガーの品詞に置き換える（poolreview apply・poolretag が使う）。

functions/go/internal/sentence/normalize_pos_test.go
NormalizePOS のテスト（標準外だけ置き換え、標準ラベルは残す、en ラベル）。

functions/go/internal/sentence/corpusbank_test.go
premium がコーパス・free が従来バンクという分岐、テーマ優先と指定時だけの諦め、キャッシュ汚染防止のテスト。

functions/go/internal/corpustrans/translate.go
静的コーパス専用。確定したタイ語文に日本語訳と英訳を1回のレスポンスで付ける訳プロンプトとスキーマ。日英とも自然な訳（英訳の規則は enRules に1本化）。FixedJA を渡すと英訳だけ作り直すモード（SchemaEN）。語義も日英そろえて返し、語数や英訳の機械チェックに落ちれば作り直す。

functions/go/internal/corpustrans/validate_en_test.go
英訳の機械チェック（品詞名の混入・スラッシュ併記の三人称・タイ文字残留・句点）の単体テスト。

functions/go/internal/quality/judge.go
例文品質judge。観点の定義と Jev 呼び出し。NewJudge は Gemini だけの判定（gemini.go）で組む（Jev の呼び出しはテスト・旧来の形として残す）。TypeSafe Jev に10観点（共起・文法・意味接続・王室僧侶用語・語の高さの混在・訳の加筆・訳の欠落・呼称の音写・誤訳・key_word用法）をNoulで並列に聞き、訳のタイ文字・文法用語・既知の誤訳等はコードで判定し（rules.go）、閾値超えの観点を理由として sentence_flags へ書く。差し戻し用の指摘（RetryNotes）も返す。

functions/go/internal/quality/gemini.go
Gemini Decisions API（gemini-decision-1）で観点を判定する（本番の判定器）。訳の加筆を除く全観点を1回で聞き、閾値0.52（呼称の音写だけ0.7）。任意の問いを noul で聞く Ask も持つ。

functions/go/internal/quality/pool.go
Aspects に足す Jev の観点（場面として言わない文・訳の意味のずれ）。ReviewAll（生成直後に Aspects と合わせて判定）と ReviewPool。

functions/go/internal/quality/rules.go
コードで判定する観点（訳の文法用語・英訳の助動詞なし not・既知の誤訳・語の誤用の正規表現・頭なしの ก็ตาม）と、語が文にあるときだけ Jev に用法を聞く語ごとの観点（wordUsages）。

functions/go/internal/quality/testdata/judge_eval.json
judge の評価セット。prod 監査・罠・過去の誤検出から作った欠陥/正常のラベル付き例文。

functions/go/internal/quality/testdata/review_eval.json
判定モデルを比べる評価セット（ja 664文）。プール確認の結果（そのまま＝正常、修正・NG＝欠陥）がラベル。質問文・閾値は split=dev で決め、split=test で1回だけ測る。

functions/go/internal/quality/judge_test.go
Jevスタブでの合否振り分け・観点別閾値・英訳で訳の観点を外すこと・失敗時の扱い・再試行のテスト。

functions/go/deliver_daily_sentence.go
daily_sentence_handlers.py の Go 版。毎時起動し、notify_utc_hour と notify_utc_hours（複数時刻）で引いた配信対象へ例文を1本作ってFirestoreに書きFCM通知する（free の枠は減らさない。続きのセットはアプリの「次へ」で生成）。free はキャッシュのみ、実効プレミアム（premium.IsEffectivePremium）はLLM生成。通知成功後に、1本も読まれなかった過去の配信セットを消す（洗い替え）。

functions/go/daily_sets_cleanup.go
例文がすべて消えたセットを learning_state/daily_sets（端末間の進み具合）から外し、完了にする。残すとアプリが起動時に読み位置を失い、まとめクイズが飛ぶ。配信のたびに呼ぶ。

functions/go/daily_sets_cleanup_test.go
上の判定のテストと、Firestore エミュレータでの読み書きのテスト（既定はスキップ）。

functions/go/deliver_daily_sentence_unexpose.go
洗い替えた未読配信の key_word のうち、一度も答えておらず生きた例文も無い語の UVM doc を消して未出に戻す。

functions/go/deliver_daily_sentence_golden_test.go
配信の生成分岐・コミット時の更新内容・ロールバックの更新内容をPython実装の出力と突き合わせる。

functions/go/deliver_daily_sentence_batch_test.go
配信の本数（1本）・free の枠を減らさないこと・ロールバック・通知Dataのテスト。

functions/go/deliver_daily_sentence_purge_test.go
未読セットの洗い替え判定（全未読のみ削除・既読混在は残す・viewed無しは残す・旧形式）のテスト。

functions/go/daily_batch_golden_test.go
resetQuota と duplicateTokenUids をJS実装の出力（golden JSON）と突き合わせる。

functions/go/daily_batch_live_test.go
dailyBatch のFirestore書き込み部分を実Firestoreで検証。全体実行は行わない（Auth実削除を含むため）。

functions/go/internal/notify/notify.go
notifyUtcHour の Go 版。現地の配信希望時刻がUTCの何時に当たるかを求める。tzdataを埋め込む。

functions/go/internal/notify/golden_test.go
JS(Intl)が出した8510ケースの期待値とGo(tzdata)の結果を突き合わせる。

functions/go/internal/premium/premium.go
utils/premium.ts の Go 版。実効プレミアム判定 IsEffectivePremium()（課金・体験トライアル・猶予期間・反映待ちの購入）の唯一の置き場。生成・配信・クイズ・語彙テストが全てこれを通す。トライアル期限のJST 0:00切り上げもここ。

functions/go/internal/subscription/subscription.go
constants/subscription.ts の Go 版。期限切れ判定の猶予・ストア購入プラットフォームの定数と、「まだ premium を維持してよいか」の唯一の判定 Entitled()（買い切り・猶予期間・expires_at 欠落の扱いを集約）。

functions/go/internal/subscription/subscription_test.go
Entitled() の判定表（買い切り・期限内外・猶予期間・expires_at 欠落・手動付与）のテスト。

functions/go/internal/userdata/userdata.go
deleteUserFirestoreData の Go 版。ユーザーのFirestoreデータ（サブコレクション・leaderboard・nicknames・quiz_queue）を一括削除。

functions/go/closed_tester.go
クローズドテストのテスター特典（callable claimClosedTesterTrial）。公開前の Android アプリ（App Check で判定）か closed_testers/{メール} に載った人へ、14日のプレミアム体験と closed_tester 印を一度だけ付ける。

functions/go/check_account_exists.go
callable checkAccountExists。Apple/Google の ID トークンを検証し、その持ち主がアカウントを持つかを返す（初回画面の「アカウントをお持ちの方」で、作らずに確かめる）。

functions/go/lifetime.go
買い切り（購入・無償移行）の権利をどう残し、どう剥がすかの集約。期限切れで落とさない判定（keepPremiumForLifetime）、剥がすときの更新内容（tier・印・クォータを必ず一緒に動かす）、返金通知用キーの埋め戻し、旧データ向け subscription_owners フォールバック。

functions/go/migrate_to_lifetime.go
migrateToLifetime の実装。月額課金者の subscription に買い切りの印（lifetime）を立てるだけの無償移行。購入記録は書き換えない。対象は名簿（users.lifetime_migration_eligible）を持ち、ストアでの購入記録（subscription.platform）がある人。status は見ないので過去に買って失効した人も含む（失効者は tier と回数を premium へ戻す）。受付期限あり（LIFETIME_MIGRATION_DEADLINE で変更可）。

functions/go/migrate_to_lifetime_test.go
移行済みユーザーが日次リセット・ストア通知の期限切れで降格しないこと、返金・取消では降格すること（購入済みの買い切りは月額の返金では失わないこと）、月額の検証で買い切り所有者を落とさないことのテスト。

functions/go/verify_subscription.go
verifySubscription の Go 版。ストアAPIで購入を検証しFirestoreへ保存。同一サブスクを持つ旧docからpremiumを剥奪する。買い切り（premium_lifetime, iOSのみ）は期限を持たず subscription.lifetime=true と lifetime_transaction_id で印を付ける。年額（premium_annual）は月額と同じ自動更新として扱う。買い切り所有者は月額の検証では free に落とさない（verifiedTier）。Sandbox 取引（TestFlight・審査）も付与するが subscription.sandbox / lifetime_sandbox で印を残し売上集計から外す。

functions/go/verify_subscription_live_test.go
バリデーション文言、匿名拒否、ティア変更時のみのクォータリセット、旧doc剥奪を検証。

functions/go/handle_app_store_notification.go
handleAppStoreNotification の Go 版。Apple通知の署名検証と通知タイプごとのtier/status判定。エラーでも200を返す。

functions/go/handle_play_notification.go
handlePlayNotification の Go 版。Play RTDN(Pub/Sub)を受けてPlay APIで再検証しFirestoreを更新。

functions/go/notification_golden_test.go
通知ハンドラのFirestore更新内容をJS実装の出力と突き合わせる（App Store 1404ケース / Play 36ケース）。

functions/go/notification_live_test.go
通知ハンドラのFirestore部分を実Firestoreで検証。複数doc更新と無関係docの非巻き添えを確認。

functions/go/internal/applejws/applejws.go
Apple JWS の署名検証（発行者のCA判定 + x5cチェーン検証 + Apple Root CA G3 のフィンガープリント固定）とデコード。

functions/go/internal/applejws/rejected.go
署名検証で弾いたことを表すエラー型。200を返す通知ハンドラで監視用ログを出し分けるために使う。

functions/go/internal/appstore/client.go
App Store Server API v1 クライアント。ES256 JWT認証、購入検証、通知パース、sandbox/本番フォールバック。

functions/go/internal/appstore/types.go
App Store 検証結果・トランザクション情報・更新情報の型。

functions/go/internal/playbilling/playbilling.go
Google Play Developer API v3(Subscriptions v2)クライアント。購入トークンから状態を4種にマッピング。買い切り（一時購入）は purchases.products で検証。

functions/go/internal/secrets/secrets.go
Secret Manager からシークレットを読む。環境変数による差し替えに対応。

functions/go/generate_quiz.go
generateQuiz / generateLearningQuiz の Go 版。エントリポイントと定数、Geminiクライアントの生成。

functions/go/word_explanation_cache.go
意味4択の単語解説をFirestore `word_explanations` に貯めて使い回す quizService ラッパー。

functions/go/word_explanation_cache_test.go
キャッシュヒット時にモデルを呼ばないこと・穴埋めは対象外・意味違いが別キーになることの確認。

functions/go/generate_quiz_sources.go
クイズ生成元の組み立て。sentence_detail・key_word意味の解決・クライアント向け1問への変換。確認クイズの意味当ては同じ例文の語から選択肢を作り、短い例文で4件に足りなければ語彙テストの出題語の訳で補う。

functions/go/generate_quiz_srs.go
SRS(間隔反復)による復習例文の選出とUVMによる補充、モデル呼び出しと再試行。

functions/go/generate_quiz_golden_test.go
generateLearningQuiz の組み立てとエラーをJS実装の出力と突き合わせる。

functions/go/generate_quiz_live_test.go
SRS選出とUVM補充を実Firestoreで検証。クエリ境界(JST 0:00)も確認。

functions/go/internal/quizgen/normalize.go
テキスト正規化・タイ語判定・注釈除去・空欄生成（分割済みの語と key_word を突き合わせて位置を決める）。JSの \s と同じ空白集合を使う。

functions/go/internal/quizgen/prepare.go
穴埋め位置の確定とルールベース項目の合成、例文発音の空欄化。

functions/go/internal/quizgen/prompt.go
クイズ生成のシステムプロンプトとユーザープロンプト(ja/en)。従来版（モデルがダミーも作る）はJS版と1バイトも変えないこと。ダミー確定時は専用の短い指示に切り替える（ダミー条件とNG例を落として36%減）。

functions/go/internal/quizgen/distractors.go
穴埋めダミー選択肢の選定。正解の前後±150ランク × 正解と違う品詞 × 機能語でない × 文中に無い、で3件選ぶ。揃わなければ帯を倍に広げて3回まで、それでも足りなければ従来どおりLLMに作らせる。

functions/go/quiz_distractors.go
distractors.go が使う語彙情報（freq_rank・品詞・語クラス）の実装と、ダミーの発音生成（thainlp）。

functions/go/quiz_cloze_cache.go
穴埋めクイズのキャッシュ（Firestore `quiz_questions`、例文1つにつき1件）。ダミー・その発音・理由・解説をまとめて持ち、当たればダミー選定もモデル呼び出しも走らない。ミス時だけ選定してから生成し、保存する。

functions/go/quiz_cloze_cache_test.go
ヒットでモデルを呼ばないこと、キーが例文単位であること、出題語が違えば作り直すこと、ダミー選定が決定的であることのテスト。

functions/go/quiz_posdict_data.go
scripts/build_pos_dict.py の生成物。コーパスの文中で付いた品詞の集計（5,665語）。語単体のタグ付けより安定するので先に引く。

functions/go/internal/quizgen/sanitize.go
モデル出力の検査と整形。選択肢・ダミー理由・選択肢発音の対応付け。

functions/go/internal/quizgen/spelling.go
綴り4択（読み＋意味→タイ語の綴り）の組み立てと検査。選択肢も解説も確定済みなのでモデルを呼ばない。

functions/go/internal/quizgen/wordorder.go
並び替えの組み立て。key_word を含む連続した4語（タイ文字のみ・重複なし）を切り出して混ぜ、枠の外の本文と読みを持たせる。

functions/go/quiz_beginner.go
入門用の出題形式をまとめクイズに差し込む層。語彙テスト測定値・語彙スコアがともに100未満のユーザーには出題できる問題を全部入門用にし（どちらかが越えたらユーザー doc の quiz_advanced を立てて卒業、片方向）、正解した語は uvm doc の beginner_passed で従来の穴埋めへ抜ける（片方向）。形式を増やすときは beginnerFormats に足す。

functions/go/quiz_spelling.go
入門用の形式のひとつ、綴り4択への差し替え。正解した語に通過フラグを立てるのもここ。

functions/go/quiz_word_order.go
並び替え（word_order）をまとめクイズに差し込む層。語彙スコア200未満は0問、200〜299は1問、300以上は問題数の半分（5問なら2）。穴埋めのままの問題から選ぶ。モデルは呼ばない。

functions/go/quiz_word_order_test.go
並び替えへの差し替えが穴埋め1問だけに効くこと、モデルを呼ばずに問題を作れることのテスト。

functions/go/quiz_beginner_test.go
対象ユーザーの線引き、クライアント未対応なら差し替えないこと、出題できる語が全部差し替わること、通過済みの語は戻さないことのテスト。

functions/go/internal/quizgen/explanation_check.go
単語の解説（意味4択）に混ざった語順の説明・ラオ文字などを文字だけで見分ける。当たれば internal/gemini が1回作り直す。

functions/go/internal/quizgen/drift.go
クイズ出力（解説・ダミー理由）の言語ずれの検出と、書き直しプロンプト。

functions/go/internal/quizgen/types.go
クイズ生成の入出力の型。

functions/go/internal/quizgen/normalize_test.go
空欄位置が語と一致することの回帰テスト（本文・例文発音の両方）。

functions/go/internal/quizgen/golden_test.go
プロンプト(バイト一致)と整形処理をJS実装の出力と突き合わせる。

functions/go/internal/gemini/quiz.go
Gemini APIでクイズ1問分のダミー・理由・解説を生成する。トークン使用量のログも出す。

functions/go/internal/gemini/schema.go
Gemini の responseSchema(ja/en)。

functions/go/internal/gemini/repair.go
言語がずれたフィールドだけを Gemini に1回書き直させる。直らなければそのフィールドを空にする。

functions/go/internal/lang/lang.go
訳文・解説の言語(ja/en)の正規化。

functions/go/internal/lang/drift.go
LLM出力の言語ずれ（ja 指定で韓国語など）の文字による判定。生成経路すべてで共通に使う。

functions/go/internal/dailysentence/dailysentence.go
daily_sentence.py の Go 版。毎日例文の配信判定（段階バックオフ・見送り理由・現地時刻・複数時刻の何番目か）と配信本数（DailyBatchSize＝1本）。dailyBatch が毎日書き直す notify_hours の整え（NotifyHoursRefresh）もここ。権利の判定は持たない（internal/premium）。

functions/go/internal/dailysentence/batch_test.go
セット本数を添えた通知タイトルのテスト。

functions/go/internal/dailysentence/slots_test.go
複数時刻（notify_hours）の配信判定・期日・free への戻しのテスト。

functions/go/internal/dailysentence/golden_test.go
配信判定をPython実装の出力と突き合わせる（6000ケース + タイムゾーン112ケース）。

functions/go/internal/dailysentence/notification.go
毎日例文のFCM通知タイトル・本文の組み立て。タイトルはキーワードから始める言語別（セット配信は本数を付与）、本文はタイ文/発音/訳の3行（A/B の scene 群は訳の代わりに使う場面）。配信ではタイトルを時間帯のスースーのひとこと（MascotNotification）にし、public/notif/ の絵を付ける。

functions/go/internal/dailysentence/notif_body_ab.go
通知本文3行目（訳 / 使う場面）の A/B テスト。uid ハッシュの群分け、場面の詰め、前回配信の記録（users.notif_body_ab）と反応判定。

functions/go/internal/dailysentence/notification_golden_test.go
通知文面をPython実装の出力と突き合わせる（53ケース。タイトルは「今日のタイ語」を外した新しい文面に書き換え済み）。

functions/go/internal/sentence/constants.go
constants.py の Go 版。モデル設定・context英語化・レスポンススキーマ組み立て（クォータ定数は internal/quota に一本化）。

functions/go/internal/sentence/setsize.go
1セットの本数（SetSizeFor）。ヒアリング none は2本・words は3本から始め、語彙スコア50で5本に戻す。生成・配信・まとめクイズの問題数で共通。初めて使う人の最初の1セットは1本（FirstSetSize）で、free の枠に数えない。

functions/go/internal/sentence/constants_data.go
constants.py のデータ部分（STYLES/TOPICS/ラベル表/JSON Schema）の自動生成。手で編集しないこと。

functions/go/internal/sentence/golden_test.go
スキーマ組み立てとcontext英語化をPython実装の出力と突き合わせる。

functions/go/internal/embeddings/embeddings.go
embeddings.py の Go 版。コサイン類似度（float64累積）・意味的重複除去・多様な語の貪欲選出。

functions/go/internal/embeddings/store.go
embedding データのGCS遅延ロードとキャッシュ、重みつき抽選。

functions/go/internal/embeddings/scene_test.go
場面（ショットembeddingの平均）の選出と閾値のテスト。

functions/go/internal/embeddings/select.go
サブテーマ・ドラマショット・テーマの類似度による選出。

functions/go/internal/embeddings/npy.go
numpy の .npy（float32・C order・2次元）を numpy 無しで読む。

functions/go/internal/wordclass/wordclass.go
word_classes.py の Go 版。key_word の語クラス逆引き。

functions/go/internal/wordclass/classes_data.go
word_classes.json の自動生成。手で編集しないこと。

functions/go/internal/uvm/freqrank_live_test.go
GCS上のfreq_rankに欠番が無いこと（moving_avgの前提）を実データで確認する。

scripts/renumber_freq_rank.py
freq_rank の rank を1からの連番に振り直す。語の増減はしない。除去は strip_denylist.py。

functions/go/internal/sentence/prompts.go
prompts.py の Go 版（ロジック）。難易度・長さヒント・テーマゲート・各種制約ブロック。

functions/go/internal/sentence/prompts_data.go
プロンプトの文字列データ（組み立て済みシステムプロンプト含む）の正本。旧prompts.py由来だが再生成元は無く、直接編集する。

functions/go/internal/sentence/build_prompt.go
プロンプト本体の組み立て。抽選済みの値を受け取るので決定的。

functions/go/internal/sentence/retry.go
差し戻し用の【やり直し】ブロックを組み立てる。judgeの指摘を末尾に置く。前回のタイ語文は載せない（生成側が写すため）。

functions/go/internal/sentence/prompts_golden_test.go
プロンプト全文・システムプロンプト・制約ブロックをPython実装とバイト単位で突き合わせる。

functions/go/internal/sentence/service.go
sentence_service.py の純粋ロジック。ๆ の空白詰め・ターゲット語検証・分かち書き崩壊の修正・再生成プロンプト。

functions/go/internal/sentence/service_golden_test.go
sentence_service.py / word_gap.py の純粋ロジックをPython実装と突き合わせる。

functions/go/internal/wordgap/wordgap.go
word_gap.py の Go 版。word_breakdownの欠落検出と補完結果の差し込み。

functions/go/internal/pystr/pystr.go
Pythonと同じ空白判定・split・strip。Goの\sはASCIIのみで全角スペースやNBSPを含まないため。

functions/go/internal/llm/llm.go
LLMプロバイダー抽象レイヤ（llm_providers.py の Go 版）。リクエスト送信・指数バックオフ再送・プロバイダー振り分け。

functions/go/internal/llm/openai.go
OpenAI Responses API のリクエスト組み立て・出力抽出・トークン単価計算。

functions/go/internal/llm/gemini.go
Gemini generateContent のリクエスト組み立て・出力抽出・トークン単価計算。

functions/go/internal/llm/decisions_tally.go
CF リクエスト1回分の Gemini Decisions 使用量を足し合わせ、終わりに1行のコストログで出す。

functions/go/internal/llm/errors.go
LLM API エラー型。再送してよいステータスの判定。

functions/go/internal/llm/golden_test.go
llm_providers.py とリクエスト本文・ログ行・再送回数を突き合わせる差分テスト。

functions/go/internal/sentence/types.go
例文と word_breakdown の型。LLMレスポンスmapからの読み込み。

functions/go/internal/sentence/generate.go
例文生成のフロー。target_notesの展開・NLP後処理・欠落補完・言語ずれの書き直し・やり直しの制御。

functions/go/internal/sentence/translate.go
訳（ja・en・ko）をタイ語の確定後に別の呼び出しで作る（指示はその言語だけ。gpt-6-luna、失敗時は例文と同じ LLM）。

functions/go/internal/sentence/translate_test.go
訳の2段階（呼び出し順・渡す中身・作り直し・担当の切り替え）のテスト。

functions/go/internal/sentence/drift.go
語義・使い方の言語ずれを検出し、ずれた項目だけ1回書き直させる。使い方が直らなければ空にし、語義が直らなければ文ごと作り直す。

functions/go/internal/sentence/generate_golden_test.go
生成フローとNLP後処理をPython実装と突き合わせる差分テスト。

functions/go/internal/thainlp/enrich.go
word_breakdownへの音節分割・発音・品詞の付与（nlp.py:enrich_with_nlp）と品詞ラベルの英訳。

functions/go/internal/sentence/resolve.go
生成パラメータの確定（テーマ候補のゲート・時制と関係の抽選・サブテーマ選出）。書き言葉の語は媒体を解説・紹介文にする（mediumFor）。

functions/go/internal/sentence/written_words.go
書き言葉の語の判定（語クラス formal と、Codex で選んだ64語）。key_word がこれなら解説・紹介文で作る。

functions/go/internal/sentence/timeframe.go
語が自然に置ける時点（time_frames.json、Jevで事前判定）から時制の候補を絞る。

scripts/build_time_kinds.py
語ごとに時点の種類（今＝最中/状態、未来＝予定/意志/見通し/願望、習慣＝習慣/最近、過去＝出来事/経験/昔）へ置けるかを Gemini Decisions で判定し、time_kinds.json を作る。

functions/go/internal/sentence/time_kinds.json
語 → 時点の位置 → 種類ごとの確率（go:embed）。Resolver が時点の種類（TimeKind）を引き、プロンプトの時点の行に出す。

functions/go/internal/sentence/resolve_golden_test.go
resolve_generation_params の確定部分をPython実装と突き合わせる。

functions/go/internal/bldrama/bldrama.go
BLドラマ回の専用プロンプト断片。参考セリフの選出（embedding／ランダム）と断片の組み立て。

functions/go/internal/bldrama/mood_pick.go
BLの雰囲気回（場面の合わない回）の作品選び。セリフの平均の近さで上位20作品に絞り、Gemini Decisions で設定に語が合う作品を選ぶ（0.75 未満なら設定を付けない）。

functions/go/internal/bldrama/data.go
BLドラマの設定・セリフ2723件（正本。直接編集。2026年作品はGMMTV公式クリップ題名から、3作品は公式本編の自動字幕からも採取）。

functions/go/internal/bldrama/golden_test.go
bl_drama.py とプロンプト断片・データを突き合わせる差分テスト。

functions/go/internal/themeshots/themeshots.go
BL以外の全テーマの参考例文ブロック。語との近さ（場面ごとに標準化した z）の重みつきランダムで場面を選んだ1文の選出と、テーマ別の代わりのやり取りを含む断片の組み立て。

functions/go/internal/themeshots/match.go
premium の場面合致（SceneMatch）。BLを含む全テーマの場面を、場面 z とショット単体 z の両方で足切りし、テーマ→場面→ショットの順に一様に選ぶ。採点用に別々の場面の候補を複数引く PickScenes も。

functions/go/internal/themeshots/fit.go
場面の候補ごとに、学習語がその場面で自然に使えるかを Gemini Decisions で採点する（FitScorer、並列）。語の働き（wordnuance）の SceneFit の語は入力に足して採点する。

functions/go/internal/themeshots/written_pick.go
解説・紹介文の例文選び。テーマの例文（10文まで）を全部 Gemini Decisions で採点し、いちばん高い例文を使う（足切りなし）。

functions/go/internal/wordnuance/wordnuance.go
誤用しやすい語の働きと判定の問いの表。生成プロンプト（BuildKeyWordNuance）と判定（quality.wordUsages）は全語、場面採点（FitScorer）は SceneFit の語だけが引く。

functions/go/internal/wordorder/wordorder.go
置き場所を間違えやすい語の語順の指示の表。生成プロンプト（BuildKeyWordOrder）だけが引き、判定・場面採点には渡さない。

functions/go/internal/themeshots/table.go
場面合致の表（語ごとの場面 z・ショット z を事前計算した scene_match_table.json）の作成・読み込み。版が合わなければその場の計算に戻す。読んだ表は TableCache でインスタンス内に使い回す。

functions/go/internal/themeshots/table_test.go
表を引いた結果がその場の計算と同じこと、版違い・読めない表での縮退のテスト。

functions/go/cmd/scenetable/main.go
ショットを足したあとに場面合致の表を作り scripts/corpus に書く（upload_corpus.sh で GCS へ）。

functions/go/internal/themeshots/match_test.go
場面合致の足切り（場面 z・ショット z）、テーマ単位の一様抽選、BL を含むこと、ショット ID からの断片のテスト。

functions/go/internal/sentence/scene_match_test.go
premium の場面合致によるテーマ・ショットの割り当て、ショット無しの扱い（会話へ戻す・BL はテーマ行を出す）のテスト。

functions/go/internal/uvm/lean_test.go
テーマ寄せ（帯全体でテーマに合う未出語を先に選ぶ）のテスト。

functions/go/internal/uvm/themesim_test.go
テーマ寄せの90日シミュレーション。合う語の割合・寄せる範囲（帯全体／est 以下）ごとの est と素通りを比べる。

functions/go/internal/uvm/themefiltersim_test.go
テーマに合う語だけを出題したときの90日シミュレーション（実データの合う語・推定の窓から合わない語を外す案との比較）。

functions/go/internal/themefit/themefit.go
語 × 個別テーマの適合表（theme_fit.json、Gemini Decisions で事前採点）を引く。テーマ指定の回で場面に結び付かない語を落とすのに使う。

functions/go/internal/themefit/neutral_data.go
テーマを選ばない語の一覧（生成物）。Fits が表を見ずに通す。

functions/go/cmd/themefit/main.go
語 × テーマの適合表（internal/themefit/theme_fit.json）を Gemini Decisions で作り直す。

functions/go/cmd/themefit/neutral.go
-neutral で、品詞（接続詞・副詞等）と表の点の平らさからテーマを選ばない語を選び neutral_data.go を書き出す。

functions/go/internal/sentence/theme_keep_test.go
テーマ指定の回にテーマに合わない語を外す・まとめたテーマの付け替え・おまかせでテーマを外すテスト。

functions/go/internal/themeshots/data.go
BL以外15テーマの参考例文23375件（正本。タイ暮らし・タイ旅行の7テーマと恋愛はエピソードを時系列で書かせた行を含み（旅行は旅の雑談・旅先の交流・旅のトラブルも、恋愛・趣味・推し活・仕事・伝統・あいさつ・礼儀作法・宗教・学校は12章の物語も、推し活は出演作・推しの素顔・ロケ地巡りの会話も、タイ暮らし・タイ旅行の7テーマと恋愛・仕事・趣味・伝統・宗教・礼儀作法はテーマの中心から少し外れた会話も）、その行は具体的な状況 shotSituation をプロンプトの場面の行に使う。Thai PBS [CC] の Foodwork・シットコム・Dohiru 等、短編映画 The Ghost Studio の字幕、Thai PBS ドラマ抜粋の自動字幕から採取。文のみで人名・注釈なし）。

functions/go/internal/themeshots/relation_data.go
場面の行が付くショット13462件の話し手から見た関係（地位・親しさ・性別）と話し手・聞き手の役（生成コード）。抽選の関係の代わりに使う。

functions/go/internal/themeshots/time_data.go
時点の要らないショット（依頼・質問・感想・あいさつ等）の一覧（生成コード）。この回と雰囲気の数文の回は時点の行を外す。

functions/go/internal/themeshots/written.go
媒体「解説・紹介文」の参考例文（BL・あいさつ以外14テーマ、Thai PBS ナレーター行と th.wikipedia の原文）。

functions/go/internal/themeshots/themeshots_test.go
参考例文データの形（英字・注釈なし、場面あり）と断片の組み立て、解説文の例文の出し分けのテスト。

functions/go/internal/sentence/shots_test.go
テーマ回の参考例文がサブテーマと関係の指定を置き換えることのテスト。

functions/go/internal/sentence/topic_group_test.go
まとめたテーマ（タイ暮らし・タイ旅行）の中身の検証、語ごとの解決、在庫を中身の他テーマから引くフォールバックのテスト。

functions/go/internal/uvm/session.go
key_word候補のランク帯算出・重み付き抽選・テーマ寄せ・テーマ未指定時のテーマ決定（uvm.py:get_session_words）。

functions/go/internal/uvm/excluded.go
key_wordにしない語（単独では古語・方言・単位でしか使わない語）の除外リスト。

functions/go/internal/uvm/exposure.go
例文の key_word の露出をUVMへ記録する（新規登録、既出は last_seen 更新と P の微増）。

functions/go/internal/uvm/session_golden_test.go
uvm.py の選定・露出まわりと突き合わせる差分テスト。

functions/go/internal/uvm/session_band_test.go
KeyWordBand（帯の下端＝境界）と capBand / capCandidates のテスト。

functions/go/internal/uvm/estimate_test.go
EstimateVocab のテスト。証拠が無ければ動かさない・0からと測定値からで挙動が同じ、を固定する。

functions/go/vocabtest_session_test.go
語彙テストのセッションdocの往復（選択肢の保存と、同じ段の再送）のテスト。

functions/go/internal/uvm/scoresim_test.go
語彙テストの測定精度シミュレーション（SIM=1 で実行）。段の階段・1段の問題数・通過本数・世界側の推測率/slip を差し替えて誤差と到達率を比べる。TestStages 等を触る前に回す。

functions/go/internal/uvm/skipsim_test.go
語彙テストの段の飛ばし・戻り・段構成（上限4000）の比較シミュレーション（SIM=1）。TestLadderV2 を決めた根拠。

functions/go/internal/uvm/irtsim_test.go
IRT（3PL・θ=logランク・適応出題）で測った場合の精度を、いまの階段と同条件で比べるシミュレーション（SIM=1）。世界モデル（pKnowの形）を線形/logで差し替えられる。本番コードは使わない検証専用。

functions/go/internal/uvm/downsim_test.go
「下振れは許容し上振れだけ抑える」前提で、階段のゲート/内挿率と IRT の c を掃き出すシミュレーション（SIM=1）。指標は全世界での上振れp90・下振れp10・世界ごとの中央値。

functions/go/internal/uvm/hybridsim_test.go
階段（最初の数段）と IRT を繋いだハイブリッド測定のシミュレーション（SIM=1）。初級者は階段の打ち切りで早く終わり、通過者だけ IRT に切り替える構成の出題数と誤差を測る。

functions/go/internal/uvm/matrixsim_test.go
受験有無 × まとめクイズ着手・放置の4セルで estimated_vocab の90日推移を比べるシミュレーション。母数の絞り方とヒント常用時の比較も含む。更新則・新語 prior・世界側の推測率/slip を差し替えるつまみを持つ。

functions/go/internal/uvm/recallsim_test.go
その日に例文で見た語をまとめクイズで正解したあと、何日後に再出題されるか（本番の選び方の写し）。FreshCorrectMultiplier の根拠。

functions/go/internal/uvm/dropsim_test.go
例文生成のたびに estimated_vocab が落ちる現象の再現と、前方帯の変更・回答済みのみを母数にする案の比較。

functions/go/internal/uvm/hintsim_test.go
ヒント段の推測率 g を旧値（0.63/0.80）と新値（0.55/0.63）で比べるシミュレーションと、PFloor から何問で P>0.5 に戻るかの固定テスト。

functions/go/internal/uvm/alphasim_test.go
P 更新則の比較シミュレーション（尤度比 vs 旧 α 則 vs 不正解α強化）。世界側の推測率・slip を振って、推定誤差と「実際は知らないのに P>0.5 の語」の割合を測る。

functions/go/internal/uvm/wordordersim_test.go
並び替えをまとめクイズに混ぜたときの P 更新の決め方（等倍 / ×0.5 / s=0.40 / 更新しない）を、世界側の slip・推測率を振って比べる。

functions/go/internal/uvm/migratesim_test.go
旧 α 則で溜まった doc を引き継いで新更新則へ切り替えたときの estimated_vocab の推移。切替時に飛ばないこと、その後の補正が緩やかなことを確かめる。

functions/go/internal/uvm/graded_test.go
IsGradedResult（採点区分）・ResultEvidence・UpdateP の向き（正解で上がり不正解で下がる）と、evidence を持たない既存 doc の移行のテスト。

functions/go/internal/sentence/freebank.go
（2026-11-17 から本番では未使用。free も CorpusBank から引く）free例文バンク（GCS）と free プール（free_pool_<lang>.json）の読み込みとキャッシュ、target_word一致の抽選。free の生成は PickUnseen（語に紐づく文を並び順で未出から、ヒアリングの用途に合うテーマを先に）で引き、出し切った語だけ LLM へ落とす。

functions/go/internal/sentence/freebank_test.go
free例文バンクの抽選（テーマ一致の優先・在庫の無いテーマの扱い）のテスト。

functions/go/internal/sentence/select.go
テーマ候補プールの決定とUVMからのターゲット語選定（sentence_service.py:select_uvm_target_words）。premium おまかせは枠ごとにテーマを無作為に決め、合う語を先に選ぶ。

functions/go/internal/sentence/history.go
users/{uid}/sentences から既出例文の本文（直近300件）を読む。バンクに同じ文を二度出させないための除外集合。

functions/go/internal/sentence/produce.go
単語選定→キャッシュ/LLM生成→ティア付与までの生成コア（sentence_handlers.py:produce_sentence）。ProduceBatch は n 本まとめて（選定1回・生成は並列）。毎日配信とアプリからの生成の共通経路。バンクが既出の文を返したら LLM 生成へ落とす（テーマ指定を守るため、在庫の別テーマへは逃がさない）。free の配信は LLM へ落とせないので、語を引き直し、未出が尽きたら最後に既出を許す。

functions/go/internal/sentence/doc.go
Firestoreへ保存する例文ドキュメントの組み立てとkey_wordの引き当て。

functions/go/internal/sentence/select_golden_test.go
sentence_service.py のテーマ決定と突き合わせる差分テスト。

functions/go/internal/sentence/produce_golden_test.go
sentence_handlers.py の生成コア・保存ドキュメントと突き合わせる差分テスト。

functions/go/internal/sentence/produce_batch_test.go
ProduceBatch（選定1回・生成並列・キャッシュミスの引き直し・一部失敗）のテスト。

functions/go/generate_thai_sentence.go
generateThaiSentence（callable）。認証・クォータ・権利判定（premium.IsEffectivePremium）・生成・保存・UVM更新。count を送るとその本数を1セットで作る（未指定は1本＝旧クライアント互換）。

functions/go/generate_thai_sentence_test.go
セット本数の解釈（count 未指定は1本・上限は sentence.SetSize）のテスト。

functions/go/cmd/corpus/main.go
静的コーパスの生成マニフェスト（語×テーマ×サブテーマ）を本番と同じ選出ロジックで作る。-labels でテーマ/サブテーマのラベルをJSON出力。 word_denylist.json で語を除外し、既定では rank の続きから補充して語数を保つ。

functions/go/cmd/sample/main.go
ターゲット語・語彙帯・テーマを指定して本番と同じ経路で例文を量産する ablation 用コマンド。Firestore を通さず LLM だけ叩く。

functions/go/cmd/vetwords/main.go
コーパスのターゲット語候補をLLMで1語ずつ判定し、除外すべき語（断片・誤記・固有名詞など）の提案JSONを出す。反映は人が見て決める。

functions/go/cmd/vetquizlang/main.go
Firestore の quiz_questions を走査し、解説・ダミー理由が指定と違う言語の件を洗い出す。-delete で消すと次の出題で作り直される。

functions/go/cmd/poolrecheck/main.go
GCS の例文プールを今の判定（Aspects＋PoolAspects）でティア別（-tier premium / free）に洗い直すコマンド。既定は dry run、-write でバックアップを取ってから書き戻す。-in でローカルの JSON（上げる前のキャッシュ例文）を判定する。

functions/go/cmd/poolpatch/main.go
GCS の例文プールの文を直す（replace）・外す・足すコマンド。確認と同じ形で pool_review に記録を残す。直した文・足す文は CheckFixed を通し品詞を揃える。既定は dry run、-write でバックアップを取ってから読んだ版のまま書き戻す。

functions/go/cmd/poolretag/main.go
GCS の例文プールの品詞を今のタガーで付け直すコマンド。確度の高い語だけを変え、手で直した文は -skip で外す。既定は dry run、-write でバックアップを取ってから書き戻す。

functions/go/cmd/poolrepron/main.go
GCS の例文プールの読み（語と文の pronunciation）を、指定した文字列を含む語だけ今の読み変換で付け直すコマンド。既定は dry run、-write でバックアップを取ってから書き戻す。

functions/go/cmd/pilot/main.go
cmd/corpus のマニフェストから本番と同じ経路で例文を生成し、judge の通過率と差し戻しの成功率を実測するコマンド。

functions/go/cmd/translate/main.go
cmd/gencorpus の出力に internal/corpustrans で日英の訳を付け直し、最終コーパスのJSONLを書くコマンド。生成時の日本語訳は下書き扱いで置き換える。-en-only は完成コーパスを入力に取り、英訳だけ差し替える（日本語は持ち越す）。

functions/go/cmd/usageeval/main.go
cmd/sample の出力を本番の judge にかけて文ごとの不合格の観点を出す。-questions で語ごとの問いだけを聞き、確率を出す（wordUsages に足す語の閾値選び）。

functions/go/cmd/nuancefit/main.go
働き（wordnuance）のある語ごとに、足切りを通った全場面を働きの有無で採点し、紐づくショットの違いを出す（例文は生成しない）。

functions/go/cmd/usagefill/main.go
最終コーパスの各文に「使い方」4項目（style / emotion / usage_scenarios / cultural_notes、日英）を付けてサイドカーJSONLに書く。-max-rank で頻度の高い語から流せる。

functions/go/internal/corpususage/usage.go
usagefill の中身。プロンプトとスキーマ（説明文は配信経路の sentence.ContextFieldSchema から引く）。style は en のラベル差し替えのため選択肢を enum で閉じる。

functions/go/cmd/gencorpus/main.go
静的コーパスの全量生成コマンド。マニフェストを 生成→判定→差し戻し→再判定 まで通し、ブロック単位でJSONLに追記する。同じ出力先を指すと続きから流せる。-no-shots でマニフェストのサブテーマを場面として効かせる。

functions/go/cmd/freeregen/main.go
free 例文バンク（free_sentences_<lang>.json）のうち指定テーマの項目だけを本番と同じ生成経路で作り直す（判定・差し戻し1回、通らなければ元の項目を残す）。プロンプトは premium と同じ。

functions/go/cmd/burst/main.go
毎日例文の5本セット配信で増える LLM 同時実行の実測コマンド。ユーザー数×本数を同時に叩き、1本/1ユーザー/全体の所要と失敗の内訳を出す。

functions/go/cmd/lifetimeaudit/main.go
買い切り doc の読み取り専用集計。返金通知用キー（lifetime_transaction_id）を持たない購入者＝dailyBatch の埋め戻し対象を数える。デプロイ後の確認にも使う。

functions/go/generate_thai_sentence_golden_test.go
sentence_handlers.py のクォータ・トライアル・生成条件と突き合わせる差分テスト。

scripts/ga4_quiz_offer_experiment.py
1問確認クイズ導線A/BテストのGA4ファネルを実験群別に集計する。

scripts/check.sh
アプリ・Go・JS・Python の解析とテストを手元で並列に回す。引数（app / go / js / tools）で絞れる。

scripts/deploy_go_functions.sh
Go の Cloud Functions を環境ごとのブランチ（tester は origin/tester、prod は origin/main）の worktree からデプロイする。

scripts/distribute_ios_prod.sh
iOS 本番版を origin/main からビルドして TestFlight へ上げる（版を引数で渡す。番号は自動）。

scripts/distribute_ios_tester.sh
iOS テスター版を origin/tester の worktree から手元の Mac でビルドし、TestFlight へ上げる。`--no-upload` でビルドだけ試せる。

scripts/yt_th_subs.sh
YouTube 動画のタイ語字幕の有無を1本ずつ待機を入れて確かめ、vtt を落とす（並列禁止、429 で止まる）。

docs/estimated_vocab_logic.md
estimated_vocab算出ロジックの詳細ドキュメント（estimate_vocab・moving_avg・sync_estimated_vocab）。

docs/sentence_generation_logic.md
例文生成ロジック（UVM単語選定→プロンプト構築→Gemini呼び出し→NLP後処理→Firestore保存）。

docs/design_english_version.md
英語版（app_language による UI・訳文の同時切替）の設計。l10n・プロンプト・free例文バンク・課金/分析への影響と段階リリース計画。

docs/design_korean_version.md
韓国語版（ko を3つ目の言語として追加）の設計。英語版との差分・リリース順・段階計画。

docs/design_daily_sentence.md
毎日例文の配信＋プッシュ通知の設計（配信ターゲティング、段階バックオフ、反応シグナル、必要フィールド）。

docs/design_daily_sentence_batch.md
毎日例文を5本セットで配信する設計（版ゲート・セットのデータモデル・クライアントの消化フロー・クォータ判断）。

docs/design_pronunciation_practice.md
発音練習（声調）の設計。例文詳細でお手本と自分の声のピッチを比較する。F0抽出・自己正規化・DTW対応づけ・採点。

docs/design_listening_playback.md
聞き流し再生と Cloud TTS（Chirp3-HD）音声の設計。部品ごとの中身ハッシュでファイル名を決め、just_audio のプレイリストで流す。

docs/pool_review_log.md
例文プール確認（pool-review）の回ごとの集計と、NG・修正した文の明細。分類別の傾向を追う。

docs/quiz_generation_logic.md
クイズ生成ロジック（SRS例文選出→Gemini穴埋め生成→サニタイズ→デフォルト補填）。

docs/secret_rotation.md
git履歴に露出したシークレット（Gemini/OpenAIキー、OAuth secret、Apple秘密鍵）のローテート手順。

docs/public_repo_checklist.md
リポジトリpublic化の前提作業（履歴パージ、stateバケット堅牢化、WIF制約、GitHub設定）。

docs/scene_gap_words.json
天気・家族の大きい場面を10ショットまで間引いて場面合致が付かなくなった語（頻度順）。場面を足すときの元。

docs/pool_fix_log.md
prod 例文プールを手で直した（削除・訳・空白）・見送った履歴。

docs/formal_borderline.json
語クラス formal（書き言葉・改まった場の語）に入れるか判断が分かれた語と、会話文を生成して確かめた判定結果。

---

## Infrastructure

terraform/modules/uvm-data/
GCSバケット（vocab_embeddings.npy, vocab_words.json, topic_embeddings.json格納）+ CF SA権限。

terraform/modules/monitoring/
予算アラート（billing budget）+ Cloud Monitoring アラートポリシー（5xx急増・生成失敗・生成数スパイク）。

terraform/modules/app-check/
Firebase App Check（iOS App Attest）の構成とサービス別適用モード、デバッグトークン。

docs/infra_hardening.md
予算/監視アラート・App Check・Firestore PITR の設計とロールアウト手順。

ios/NotificationService/
iOS の通知拡張（Notification Service Extension）。毎日例文の通知に fcm_options.image のスースーの絵を付ける。CI では NSE_PROVISIONING_PROFILE_BASE64 のプロファイルで署名する。

public/notif/
通知に付けるスースーの絵（betta_cheer/normal/happy.png）。Firebase Hosting（prod）で公開し、deliverDailySentence が URL を載せる。

## Scripts

scripts/notice.py
アプリ内のお知らせ（種別・タイトル・バージョン・本文）を送信・一覧・取り消しする（tester / prod）。`--uid` で人を選べる。`--send` を付けるまでは文面を見せるだけ。

scripts/play_release.py
Google Play Developer API でトラック一覧・draft公開・トラック昇格・段階公開の操作をする。skill: play-release。

scripts/play_console.py
Play Console のリリース以外（テスター・掲載文・画像・レビュー返信・商品・クラッシュ率）を API で扱う。skill: play-release。

scripts/sim_scan_floor.py
key_word帯の後方下限・読み取り上限のシミュレーション（取りこぼし率・境界との差・Firestore読取数）。

scripts/build_vocab_test_items.py
語彙テストの出題語（vocab_test_items_<lang>.json）をGeminiで作りGCSへ上げる。段の定義は uvm.TestStages と揃える。--lang で全言語ぶんを1回で作り出題語を揃える。--from-ja は ja を正として他言語の訳だけ埋める（出題語と rank を動かさない）。

scripts/build_freq_rank.py
タイ語コーパスからPyThaiNLPで単語頻度ランキングを構築。corpus_word_filter.pyのDENYLIST（終助詞・感嘆詞＋拘束形態素）を除外して採番する。

scripts/export_corpus_bank.py
コーパスのJSONLを例文バンク（GCS）の形へ言語別に書き出すスクリプト。word_denylist.json の語はここでも落とす。

scripts/fw_trans_audit.py
プール・静的コーパスの訳で機能語（ทัน・เพิ่ง・คง 等）の意味が落ちた文の候補をルールで拾い（scan）、確定した訳を当てる（apply）。手順は fw-trans-audit スキル。

scripts/pack_corpus.py
cmd/translate の最終JSONLを、アプリ同梱の読み取り専用SQLite（corpus_sentences / corpus_words / corpus_meta）にまとめる。列名はアプリ側の既存テーブルに合わせ、word_denylist.json の語は弾く。

scripts/strip_denylist.py
word_denylist.json の _strip_freq_rank 分類（断片・誤記・固有名詞）を freq_rank から除去しrankを連番で振り直す。--write で書き換え、upload_corpus.sh でGCSへ反映。

functions/go/cmd/sample/main.go
プロンプト改訂の効果を見るサンプル生成CLI。ランク帯から語を散らしテーマを割り当てて生成し、JSONと1行要約を出す。-seed で語を固定でき改訂前後を対照できる。 -fix で judge をかけ、不合格を指摘つきで差し戻して作り直す。

functions/go/cmd/tfcompare/main.go
時点の決め方の実験。今の抽選と、語＋ショットを Gemini Decisions に渡して確率で選ぶ形を、同じ語・ショットで生成して比べる。

functions/go/cmd/tfshot/main.go
時点の要らないショットで、時点の行を付ける・外すを同じ語・抽選で生成して比べる実験。

scripts/harvest_sentences.py
Firestoreの既存例文（users/{uid}/sentences）をsentence_flags除外・thai_text重複排除してbank_out/harvest_{ja,en}.jsonへ吸い出す。静的コーパスの種。

scripts/word_denylist.json
静的コーパスのkey_wordから外す語（王室・性的・罵倒・犯罪・固有名詞・ファンタジー・断片・誤記の8分類）。freq_rankが字幕コーパス由来のため。_strip_freq_rank が true の分類は稼働中の freq_rank からも落とす。uvm/excluded.goとは方針が別。

scripts/build_theme_embeddings.py
テーマ・サブテーマのembeddingを差分生成。ラベルは cmd/corpus -labels が書き出した prompts_data.go 由来のJSONを読む。--all で全再生成。

scripts/build_pos_dict.py
コーパスの grammatical_role を語ごとに集計して品詞辞書（quiz_posdict_data.go）を生成。最頻品詞が8割未満の語は入れない。

scripts/build_time_frames.py
頻度上位語ごとに各時点への適合をJevで判定し time_frames.json を生成。

scripts/label_shot_needs.py
ショットに「時点が要るか」「関係が要るか」を Gemini Decisions で付け（scripts/corpus/shot_needs.jsonl）、--gen で time_data.go を作る。

scripts/build_shot_embeddings.py
参考セリフ（bldrama/data.go・themeshots/data.go）のembeddingを差分生成しshot_embeddings.jsonへ。

scripts/build_embeddings.py
freq_rank_top10000からVertex AI gemini-embedding-001でembedding生成。

scripts/upload_corpus.sh
UVMデータ（embeddings, vocab_words, freq_rank, topic_embeddings）をGCSにアップロード。

scripts/ga4_acquisition.py
prod GA4 の流入分析（日次新規・流入元・国・OS/バージョン別）。SAインパーソネーションで認証。

scripts/ga4_review_tab.py
prod GA4 の復習タブ利用状況（タブ表示・語の詳細と review_tab イベントのユーザー数・回数）をバージョン別に出す。

scripts/run_mock.sh
モックをシミュレーターで起動し、.dart を保存するたびに自動でホットリロードする（アプリは再起動しない）。

scripts/ga4_retention.py
prod GA4 の first_open 起点コホートリテンション（weekly/daily）。既定で米国を除外、--all/--only/--exclude で範囲変更。

scripts/ga4_register_dimension.py
prod GA4 のイベント／ユーザースコープのカスタムディメンションとカスタム指標を、実装スキーマに対して plan／check／apply／list する（登録は遡及しない）。

scripts/ga4_funnel.py
prod GA4 の Activation Funnel を Data API の閉鎖型ファネルとして集計。各イベントの独立ユーザー数ではなく、順番どおり到達したユーザーの遷移率と離脱数をまとめクイズ完了まで表示し、語彙テスト中に閉じた人数も出す。--startup は起動〜ヒアリング開始と、離脱ではない人（既存アカウント・入れ直し）の数。

scripts/ga4_language_resolution.py
prod GA4 の初回起動時の言語決定の内訳（storefront取得失敗率・country×langの食い違い・storefront→langの整合性）。日本以外のユーザーが日本語UIで起動していないかの確認に使う。

scripts/prod_quota_reach.py
例文生成の日次上限への到達率をCloud Loggingから集計（tier別・人日ベース・生成数分布）。上限値を上下させる判断材料。ログ保持30日ぶんのみ。

scripts/notif_reprompt_experiment.py
通知コーチング再案内A/B（show / holdout）の群別トークン取得率と継続率を users.notif_reprompt_experiment から集計。

scripts/notif_body_experiment.py
通知本文A/B（訳 / 使う場面）の群別反応率（次の配信までに開いたか）を deliverDailySentence のログから集計。

## Tests (Flutter)

test/helpers/fake_firebase.dart
FirebaseAuth/Firestore/PurchaseService/AnalyticsServiceのテスト用フェイク実装。

test/services/daily_sentence_service_test.dart
配信セットの並び替え（daily_set_index 昇順・旧形式のdoc IDフォールバック）のテスト。

test/presentation/widgets/pronunciation_result_test.dart
発音練習の結果画面を、合成したピッチで採点から表示まで通すテスト（直す語が最初から開くか、発音ずれの表示など）。

test/presentation/providers/managed_subscription_store_provider_test.dart
購読の管理・解約ページを案内するストアの判定（有効な購読・切れた購読・買い切り）のテスト。

test/presentation/providers/daily_set_provider_test.dart
配信セットのカーソル（開始・前進・使い切り・再開・欠損時の詰め・待機列・旧キー移行）のテスト。

test/services/onboarding_paywall_flow_test.dart
初回のペイウォールの見送り（100語超）・プレミアム・保留の残し方のテスト。

test/services/daily_set_progress_store_test.dart
端末間マージ（カーソルの単調性・完了セットの非復活・待機列の統合）のテスト。

test/services/uvm_update_queue_test.dart
UVM更新の再送キュー（溜める・古い順に送る・送っても無駄なものは捨てる）のテスト。

test/services/streak_sync_test.dart
連続記録の端末間同期（初回だけの全件送信・圏外の再送・リセット中の停止・別アカウントの除外）のテスト。

test/services/quiz_stats_sync_test.dart
クイズ累積統計のセッション加算（連続日数・遅れて届いた日付）と端末間の合算のテスト。

test/presentation/screens/today_screen_initial_state_test.dart
起動直後（読み込み前・読み込み中）にサンプル例文を出さないことのテスト。

test/presentation/screens/today_screen_feed_test.dart
全画面の例文のテスト（最初の例文の案内・確認クイズ導線の計測・保存）。

test/presentation/providers/quiz_prepare_race_test.dart
確認クイズの事前生成中に開始しても生成APIを二重に叩かないことのテスト（サーバーの生成ロックで409になる回帰）。

test/services/firebase_auth_service_test.dart
匿名→正規アカウントのリンク（昇格）・既存アカウントフォールバックのテスト。

test/presentation/providers/subscription_provider_test.dart
premium復帰フロー（Firestore tier反映・自動/手動復元・匿名ガード）のテスト。


test/presentation/screens/vocab_test_screen_test.dart
語彙テスト画面の進行（段の連結・わからない・free の断り文言・あとで）のテスト。

test/presentation/widgets/premium_trial_ended_dialog_test.dart
体験終了ダイアログが語彙スコアの落差を出す条件（測定値が free 上限超のときだけ）のテスト。

test/presentation/widgets/vocab_cap_sheet_test.dart
語彙上限シートを出し直す間隔（VocabCapSheet.isDue）のテスト。

## note 記事

tools/note/make_header.py
note 記事の見出し画像（1280×670、アプリの青に代表のタイ語・読み・タイトル）を作る。

tools/note/articles/
公開した note 記事の原稿（1本1ファイル、1行目がタイトル）。

## 検索向けサイト（mainichi-thai.com）

site/build.py
articles/（日本語）と articles/en/（英語）から記事・トップ・sitemap・robots を site/dist/ に作る。

site/make_audio.py
layout: cards の記事のフレーズ音声（Chirp3-HD）を site/static/audio/ に作る。

site/make_lines.py
site/lines.json の例文（{line:id} で記事に出す、声調の線付きカード）の音声と音節の時刻を作る。声調の線は tools/x_post/pitch.py を使う。

site/articles/
記事の原稿（ファイル名が URL）。見出し画像は site/static/img/ に同じ名前で置く。

site/firebase.json
記事サイト専用の Hosting 設定。アプリの規約・ダウンロードページ（public/）とは別サイト。

## X 自動投稿

tools/x_post/README.md
X（@everydaythai775）へ毎日の例文を自動投稿する仕組みの全体像と、必要なシークレットの手順。

tools/x_post/pick_sentence.py
枠ごとにテーマを表示回数から決め、テーマと語数で絞った候補から8件を抽選し、品質がよく目を引く1件を Gemini に選ばせる。1行目の書き出しは Gemini が考える（日本語の X は意味当ての問いで、訳はリプライに回す）。投稿済みと履歴は x_post/posted.json で管理。

tools/x_post/pick_study_post.py
Tips・ガイド・機能紹介・語の使い方の枠で study_posts.json から投稿文を1件抽選する（一巡するまで重複なし）。語の使い方のクイズの答えは reply.txt に書く。機能紹介は機能を選んでから書き出しの型を均等に選ぶ。ガイドは貼る欄を guide_shot.env に書く。

tools/x_post/study_posts.json
Tips・ガイド・機能紹介・語の使い方の X 投稿文（確認済みの完成文。機能紹介は書き出しの型ちがいを variants に、語の使い方のクイズは答えを reply に持つ）。

tools/x_post/feature_captions.json
機能紹介（20時枠）に貼る画像の並びと見出し。ストア用スクショの合成（store_screenshots.dart の CAPTIONS / OUT）に渡して feature_images/ を作る。

tools/x_post/issue_x_token.py
別の X アカウントの Access Token を PIN 方式で発行し、Secret Manager の x-access-token-<lang> へ直接入れる。

tools/x_post/synth_tts.py
Google Cloud TTS（Chirp3-HD）で例文の読み上げ音声を作る。声は本番（ttsaudio/voice.go）と同じ男女判定で選ぶ。通常速度で1回だけ。

tools/x_post/build_video.py
例文の縦動画の連番フレームに frames.json の音声（と --bgm の BGM）を重ね、mp4 にする（--format x は 4:5、tiktok は 9:16）。

tools/x_post/build_nuance_short.py
語の使い方（study_posts.json の short）から YouTube ショートを作る（問いかけ→✕→○ネイティブ音声→使い分け→アプリの5場面、TTS は Chirp3-HD）。

tools/x_post/build_scene_short.py / scene_short.html
「こんな時なんて言う？」の縦動画（build_pitch_short.py が線を出せなかったときの代わり）。pick_sentence.py --style scene の例文（3〜6語）から、タイ語・読み・訳（日本語でも読む）→単語ごとの意味→学習単語の解説を Chrome でコマ撮りする（--opening で冒頭を ask=場面＋問いかけ / scene=場面だけ / none=いきなり例文 から選ぶ）。

tools/x_post/build_pitch_short.py / pitch_short.html
例文の声調を線で見せる縦動画（YouTube の12時〈日英韓〉）。最後にアプリの紹介（CTA。発音採点の録画と画面は cta_images/<lang>/）を付ける。線を出せなければ build_scene_short.py に切り替える。

tools/x_post/pitch.py
読み上げ音声から音節の切れ目（タイ語の音声認識モデル）を出し、声調の線を作る（上の動画用。依存は requirements-pitch.txt）。

tools/x_post/syllables.py
例文の単語分解を声調の線の音節に分ける（ๆ は前の音節で当てはめる）。線を引けない文の判定（pick_sentence.py 用）。

tools/x_post/tone_notes.py
例文の学習単語の声調の決まり方と発音のコツを、綴りと読みから規則で文にする（声調の線の動画を付けた X 投稿のリプライ用）。

tools/x_post/slot_claim.py
同じ日の同じ枠を1回しか出さないための印（YouTube と TikTok 用の Drive）。

tools/x_post/kana.py
アプリのローマ字読みを規則でカナにする（上の動画用）。

tools/x_post/build_card_video.py
Tips・ガイドのカード画像を、本文の長さに合わせた尺の静止画の縦動画にする（YouTube Shorts 用、--bgm で BGM）。

tools/x_post/build_quiz.py
動画の確認クイズ（単語→意味の4択）を例文の単語分解から作る。ダミーは同じ例文のほかの語の意味。

tools/x_post/upload_to_drive.py
TikTok 用の素材（Tips かガイドの日本語の画像と説明文。tiktok ジョブが1日1回）を Google Drive のフォルダに置く。--replace で前の日の分をゴミ箱へ移す（洗い替え）。--record で TikTok の投稿済みに記録する。

tools/x_post/issue_drive_token.py
Drive に置くための OAuth（drive.file）を本人のアカウントで許可し、フォルダを作って secret google-drive-upload に入れる。

tools/x_post/fetch_bgm.py
動画に敷く BGM を GCS（x_post/bgm/）から日付と枠で1曲選んで取る。取れなければ BGM なし。

tools/x_post/post_to_x.py
Xへ投稿し、投稿済みをGCSへ記録する。動画1本＋画像3枚。拒まれたら動画のみ→画像のみ→テキストのみへ退避する。

tools/x_post/post_to_threads.py
Threadsへ投稿し、投稿済みを x_post/threads/posted.json へ記録する。メディアはGCSの署名付きURLで渡し、動画＋画像はカルーセル。長期トークンを古ければ延長する。

tools/x_post/post_to_youtube.py
例文の縦動画（と Tips・ガイドのカード動画）を YouTube Shorts に出し、投稿済みを x_post/youtube/posted.json へ記録する。再生回数の取り直しもここ。

tools/x_post/issue_youtube_token.py
YouTube 投稿用の OAuth の鍵を作り、secret youtube-upload に入れる。

tools/x_post/platforms.py
投稿先（X / Threads / TikTok〈Drive に置いた分〉/ YouTube）と言語（ja / en / ko）ごとの投稿済み記録の置き場所と、履歴の投稿IDの取り出し。

tools/x_post/install_ffmpeg.sh
ランナーに ffmpeg を入れる。Ubuntu の apt ソースが抜けたランナーでは公式アーカイブを足して入れ直す。

tools/x_post/fetch_fonts.sh
スクリーンショット描画に使う日本語フォントを取得する（リポジトリには置かない）。

test/screenshots/tip_card_screenshot.dart
Tips・ガイドの投稿文をアプリと同じ色・フォントの 9:16 カード画像にする（TikTok の写真投稿用、日英）。

test/screenshots/x_post_common.dart
SNS 投稿用の画面書き出し（例文の動画・Tips のカード）で共有する部品（フォント・テーマのフォールバック・描画の取り出し・指マーク・TTS 差し替え）。

test/screenshots/tiktok_video_screenshot.dart
例文の縦動画（9:16）。X 用（X_POST_SHORT）は 4:5 で、例文・読み・訳だけでお手本を2回。付けなければ、例文詳細→各欄→学習単語の詳細→確認クイズの約1分の版（今はどの枠でも使っていない）。

.github/workflows/check.yml
scripts/check.sh を GitHub で回すワークフロー。自動では起動せず、手動（workflow_dispatch）だけ。

scripts/tests/test_choose_theme.py
X の声調の線の動画の枠で、どのテーマも動画で決めた本数を試すことのテスト。

scripts/tests/test_study_posts.py
X の投稿文の検査（文字数など）と、アプリの Tips（arb）が X の文言と揃っているかのテスト。

.github/workflows/post-daily-x.yml
X / Threads / YouTube Shorts 投稿と TikTok 素材（platform=tiktok は Tips・ガイドのカード画像を Drive に置く別ジョブ）のワークフロー。platform で投稿先、lang でアカウントの言語、kind で例文 / Tips / ガイドを切り替え、Cloud Scheduler が枠ごとに起動する。dry_run で投稿せず確認できる。

## TikTok 動画（試作）

tools/tiktok/common.py
TikTok 用の縦動画（1080x1920）を組む共通部品。

tools/tiktok/sentence.py
例文の X 投稿の素材（text.txt・post.mp4）から縦動画を組む。

tools/tiktok/tip.py
Tips の台本（scripts.json の kind=tip）から縦動画を組む。

tools/tiktok/feature.py
機能紹介の台本（scripts.json の kind=feature）から縦動画を組む。

tools/tiktok/phrase.py
短いひとこと（phrases.json）から縦動画を組む。

tools/tiktok/scripts.json / scripts_ko.json / scripts_en.json / phrases.json / phrases_ko.json
Tips・機能紹介の台本と、ひとことの文面（日本語・韓国語）。

tools/tiktok/shots/
機能紹介で使うアプリ画面のスクショ（en / ko）。

tools/tiktok/shot_captions.json
shots/en を store_screenshots.dart で作り直すときの見出しと切り抜き位置。

## App Store スクリーンショット

tools/store_screenshots/compose.py / shots.json
ストア用スクショ（例文のテーマの色を背景にした6枚。ja/en/ko × iPhone/iPad/Android）の合成と、その並び・見出し・色。出力は build/store_shots/v2。

tools/store_screenshots/captions.json
ストア用スクショの並び順・撮る画面・見出し（ja/en/ko、`**` で強調）。

tools/store_screenshots/captions_travel.json / captions_work.json
カスタムプロダクトページ（旅行・仕事、ja/en）用の見出し。素材は store_mock_screens.dart を SET=travel / SET=work で描く。

tools/store_screenshots/capture.sh
シミュレータ（iPhone 6.9／iPad 13）をステータスバー固定で起動し、captions.json の順に素材を build/store_shots/raw へ撮る。

tools/store_screenshots/fetch_fonts.sh
見出し・ヘッダー用の日本語・韓国語フォント（NotoSansJP/KR）を取得する。

tools/store_screenshots/header.py
商品ページヘッダー（3840x1646）を言語ごとに描く。背景のタイ語は pango-view で描く。

test/screenshots/store_mock_screens.dart
ストア用スクショと X の機能紹介の素材13画面（ja/en/ko × iPhone/iPad/Android）を差し込んだデータで描き、build/store_shots/raw へ書き出す。発音練習は合成ピッチを本物の採点に通す。09以降（お手本再生・通知時刻・連続日数）は X 用。00_notif（ロック画面の通知）は A/B テスト用1枚目の切り抜き。

test/screenshots/store_mock_data.dart
上記に描く例文・クイズ・復習タブの語の見本データ（ja/en/ko）。`--dart-define=SET=travel|work` でカスタムプロダクトページ用の例文に替える。

test/screenshots/store_screenshots.dart
素材に見出し・端末の枠を合成し build/store_shots/out へ書き出す。切り抜きは別の素材からも取れ、押した位置に波紋を描ける。`_test.dart` ではないので通常の `flutter test` では走らない。

## E2E (Maestro)

.maestro/smoke.yaml
起動〜3タブ遷移のスモークフロー。シミュレータ上の実アプリを座標/テキストで操作する。

.maestro/README.md
Maestroの実行手順（起動コマンド、studio、スクショの出力先）。

## 語彙一覧（履歴タブ）

lib/presentation/screens/vocab_history_screen.dart
復習タブ本体。出会った語を3列のサムネイルで並べ、P を円グラフで示す。まとめクイズに出やすい語を先に置く（splitByQuizBand）

lib/presentation/screens/review_feed_screen.dart
復習タブで選んだ語の例文を全画面の縦スワイプで見る画面（SentenceFeed を使う）

lib/presentation/screens/vocab_word_screen.dart
語の詳細の旧画面。アプリでは review_feed_screen.dart に置き換え済みで、ストア画像の書き出しだけが使う

lib/presentation/widgets/vocab_gauge.dart
覚え具合の円グラフ（VocabPie）・ゲージと状態ラベル・色

lib/presentation/widgets/vocab_guide_card.dart
復習タブの上に閉じるまで出す案内カード

lib/presentation/widgets/learning_app_bar.dart
例文と確認クイズで共通の上部（段の名前・連続日数・語彙スコア）。

lib/presentation/widgets/learned_word_card.dart
クイズで「覚えた」に入った語を知らせるカード

lib/presentation/providers/vocab_progress_provider.dart
語彙一覧の取得と例文情報の結合

lib/services/vocab_progress_sync.dart
getVocabProgress の差分同期（カーソルとアカウント切替）

lib/data/models/vocab_word.dart
VocabWord / VocabEntry / 状態判定

functions/go/get_vocab_progress.go
語彙一覧の差分を返す callable
