# X（Twitter）自動投稿

`@everydaythai775` に毎日の例文を自動投稿する。手で出していた
「今日のタイ語＋アプリ画面のスクショ」を、アプリを操作する縦動画1本にして出す。
TikTok（@daily_thai4）用は Tips・ガイドのカード画像を作り、Google Drive に置く（下記「TikTok 用の素材」）。

## 流れ

| 手順 | 中身 |
| --- | --- |
| `pick_sentence.py` | 枠のテーマを決め、テーマと語数で絞った候補から8件を抽選し、Gemini に品質がよく目を引く1件を選ばせる |
| `synth_tts.py` | Google Cloud TTS（th-TH）で読み上げ音声を作る（通常速度で1回） |
| `build_quiz.py` | 動画の確認クイズ（単語→意味の4択）を単語分解から作る（約1分の版だけ。今は使っていない） |
| `test/screenshots/tiktok_video_screenshot.dart` | 動画の連番フレームを書き出す（X 用の、例文・読み・訳だけの版） |
| `build_video.py` | 連番フレームに音声を重ねて mp4 にする |
| `post_to_x.py` | X に投稿し、投稿済みを GCS に記録する |
| `upload_to_drive.py` | 動画（Tips・ガイドの枠は日英の画像と説明文）を Google Drive に置く |

実行は `.github/workflows/post-daily-x.yml`（毎日 08:00 JST。`x_post_extra_slots` で枠を足せる）。

prod の1日の枠:

| 時刻 | 中身 |
| --- | --- |
| 08:00 | 例文（意味当て）。人気の3テーマ（タイ旅行・タイ生活・恋愛）だけ。枠の名前は 0700 のまま（2026-12-25 に 07:00 から移した） |
| 10:00 | Tips（下記「Tips・ガイド」） |
| 12:00 | 例文（意味当て）。朝に出さない7テーマ（趣味・学校・タイ文化・あいさつ・仕事・推し活・BLドラマ）だけで、どれが受けるかを比べる（2026-12-25 から） |
| 15:00 | ガイド（ガイド画面の1欄の画像付き） |
| ~~17:00~~ | 語の使い方（2026-12-13 に開始。難しすぎるため 2026-12-15 に取りやめ） |
| ~~18:00~~ | Tips（2026-12-23 に 20:00 で始め、12-24 に 18:00 へ移し、12-25 に停止。機能紹介は 2026-12-12 に停止） |

Scheduler は枠の名前（`slot`: 0700 / 1000 / 1200 / 1500）をワークフローに渡す。

## 例文のソース

`gs://<project>-uvm-data/` の `corpus_sentences_ja.json`（静的コーパス）と
`corpus_pool_ja.json`（運用中に貯めたプール）を候補にする（premium の CorpusBank と同じ2本）。

### テーマの決め方（コード）

`inputs.themes`（`terraform/prod.tfvars` の `x_post_themes` / 枠ごとの `themes`）に並べたテーマから、
枠ごとに選ぶ。空なら全10テーマ（`タイ旅行` `タイ生活` `恋愛` `BLドラマ` `仕事` `推し活`、2026-12-21 に足した `趣味` `学校` `タイ文化` `あいさつ`）。
「こんな時なんて言う？」の動画（YouTube・TikTok）も同じ10テーマ（`BLドラマ` は 2026-12-21 から。人物名の入った文は使わず、書き出しに作品名・人物名が入ったら書き直させる）。

1. その枠で投稿が5件未満のテーマがあれば、その中から抽選する（探索）
2. 試し終えたら2割は抽選、8割は点数の高いテーマにする。
   点数 ＝ 枠×テーマの表示回数の中央値 × 曜日の補正（そのテーマの曜日、薄ければ平日／週末の中央値の全体比。3件以上あるときだけ）
3. 候補が残らないテーマは飛ばして次の順位へ

声調の線の動画の枠（X の 12:00）は、点数を同じ動画の投稿（履歴の `video` が `pitch`）だけでつける。前の形式とは表示の水準が違うため（2026-12-30 から）。試した件数には前の形式の投稿も数え、5件ではなく4件で試し終える。動画でまだ出していないテーマは点数が0なので、2割の抽選で出るまで選ばれない。

### 候補の絞り込み（コード）

確認済み（プールの `reviewed` が付いた文。印の無いプールは絞らない）→ 破綻の除外（下記。語数7〜11もここ）→ テーマ → 投稿済みを外す（尽きたら戻す）→ BLドラマは作品で絞る、
のあと、残った候補から `SELECT_CANDIDATES`（8）件を抽選する（`--seed` で再現できる）。
その中から Gemini に1件選ばせる（自然なタイ語と正確な訳 → 具体的な場面 → タイムラインで目を引く、の順で見る）。
`chooser` は `gemini`、`reason` は Gemini の理由。応答が無い・番号がおかしいときは8件から抽選し、`chooser` は `抽選`、`reason` は空。

`BLドラマ` は、本文か使い方に作品の見当がつく語（登場人物名やそのカタカナ、猫・幽霊・占いなど）が
ある例文だけを候補にし、さらに作品を1つ抽選して絞る（`BL_DRAMA_MARKERS`）。

### 投稿本文

```
〜の時の〇〇👇（テーマの決まり文句）

タイ語
発音

日本語訳
```

1行目からタイ語だと読み飛ばされるので、日本語の書き出しから始める。訳を最後に置き、先にタイ語を読ませる。ハッシュタグは付けない。

日本語アカウントの例文の枠（kind=sentence）は、投稿のあとアプリへのリンクを自分へのリプライで付ける（`--link-reply`）。
本文にリンクを入れると表示が落ちるという話があるので本文には入れない。
声調の線の動画を付けた投稿（12時）も意味当てで、書き出しを「〜、どういう意味？（声調解説付き）👇」にする（`post_to_x.py`。線を出せず、いつもの動画にした日は足さない）。
この投稿のリプライには、単語ごとの意味のあとに、学習単語（`key_word`）だけの声調の解説（音節ごとの声調と、子音の種類・記号・終わり方から決まる理由）と発音のコツ（日本語に無い音・出し方が違う音を音節ごとに全部）も付ける。綴りと読みから規則で作り（`tone_notes.py`）、規則と読みが合わない音節は理由を書かない。280字に収めて出し直すときは省く。
リプライは「単語ごとの意味（1行1語）→ アプリの一言 → リンク」。単語には読みと意味の括弧書きも付ける。アカウントは Premium で長文を出せるので280字を超えてよい。X に拒まれたときだけ、意味の括弧書き → アプリの一言 → 単語の読みの順に省いて280字に収め、出し直す。
計測名は `app?c=x_reply_words`。2026-12-20 までは単語に触れる型 `x_reply_word` とアプリの機能の型 `x_reply_feature` を交互に出していた（2026-11-29〜30 は `x_reply`）。付けた投稿は履歴に `link_reply_id` と `link_reply_campaign` が残る。
書き出し（👇まで）は Gemini（gemini-3.1-flash-lite）に型を決めずに考えさせる。日本語は字数の上限なし（アカウントが Premium。2026-12-21 に20字の上限を外した）、英語は45字まで（280字の残りが少なければそちら）。決まりに合わなければ理由を添えて3回まで考え直させ、それでも駄目なとき・Gemini が使えないときだけテーマの決まり文句（`FALLBACK_HOOKS`）に替える。

日本語の X の書き出しは、意味当て（履歴の `hook_type` が `hidden`）だけ（2026-12-23 から。2026-12-13〜23 は使う場面から入る `scene` と交互に出していた。型の無い過去の投稿は `scene`）。

- 書き出しは `HIDDEN_HOOKS` の3つの形（〜にこう言われたら、どういう意味？／〜がひとこと。何て言ってる？／〜のこのひとこと、どういう意味？）を投稿ごとに順に回す。同じ見た目が続くと読み飛ばされるため
- Gemini には場面と話し手だけを選ばせ、文はコードで組む。文ごと書かせると主語がずれたり、タイ語での言い方を聞く問いになったりした
- 組み立てた書き出しは、例文と食い違わないか（済んだことがまだ途中になっている・話し手が逆・説明文をせりふにしている）を Gemini に見直させる。「車を降りたよ」に「車の中で」と付いたため（2026-12-29）
- 3回考え直しても合わなければ、候補8件の別の例文に替える。どれも駄目なら「このタイ語、どういう意味？」（`HIDDEN_FALLBACK_HOOK`）
- 本文の訳は「意味はリプで💬」に替える。訳はリンクのリプライの先頭に書く（`reply.txt`、計測名 `x_reply_hidden`）。動画の訳も「意味はリプで」に替える（`X_POST_HIDDEN_TEXT`）

直訳の型も試したが、単語分解は語全体の意味しか持たず部品の直訳が作れないため、崩れた直訳や誤りが出て入れていない。

投稿済みと、投稿の履歴は `gs://<project>-uvm-data/x_post/posted.json` に持つ。履歴の1件には
tweet_id・本文・訳・テーマ・投稿日時に加え、`slot` `weekday` `theme_reason` `reason` `hook` `chooser`
`word_count` `char_count` `scene` `grammar` と表示回数・反応を残す。理由の文章は枠ごとに直近10件だけ残し、
数字と特徴は集計用に1000件まで残す。枠を記録する前の投稿は、投稿時刻から枠と曜日を割り出す。

## 破綻の除外

抽選の前に、機械的に分かるものだけ落とす。

- 本文・発音・訳のどれかが空
- 発音表記に算用数字が残っている（例: 「50 บาท」が「5 bàat」。生成側の取りこぼし）
- 本文が80文字を超える（詳細画面の見栄えが崩れる）
- 単語分解が空、または分解した語が本文に見つからない
- 語数（単語分解の数）が7〜11の範囲に無い

自然さや訳の妥当性はプールの確認（pool-review）で見ている。

## 表示回数の取り直し

その枠の投稿のうち、表示回数をまだ持っていないものと、投稿から3日以内（まだ伸びる）のものだけを
X から取り直す。取り直した値は `post_to_x.py` が `posted.json` の履歴に書き戻し、それより古い投稿はその値を使う。

投稿が通るたびに、アカウントのフォロワー数・フォロー数・投稿数を `x_post/followers.json`（JST の日付ごと、同じ日は上書き）に残す。
API では今の値しか取れないので、推移を流入の分析に使うため。記録に失敗しても投稿は止めない。

X の読み取りは PPU のクレジットを消費する。クレジットが無い（402）・鍵が無い場合は
履歴に残した値だけを使う。

## Tips・ガイド

ワークフローの `kind` が `tip` / `guide` / `feature` / `nuance` の枠は、例文の代わりに `study_posts.json` の
投稿文を出す（`pick_study_post.py`）。投稿文はアプリの Tips（ローディング画面）と
ガイド（タイ文字・発音・語順・声調）から書き起こした完成文で、その場で生成はしない
（タイ語の誤りを避けるため）。足す・直すときはこのファイルを編集する。

タイ語の単語・文には、2回目以降に出てくる所も含めて、すぐ後ろにローマ字の読み（声調記号つき）を添える
（例: 「ขอให้ khɔ̌ɔ hâi を付ければ」）。読みは同じ投稿の中で揃える。文字そのものを説明する所
（เ・ไ・ห などの文字、子音の一覧、数字）は付けない。リンクのリプライの単語にも、単語分解の `pronunciation` を添える。

- 同じ kind の中から抽選する。一巡するまで同じ文は出さず、全部出したら最初から繰り返す
  （投稿済みキー `study:<id>:<巡目>` を posted.json に積み、巡目が一番若いものから選ぶ）。
  新しく足した文は今の巡に入り、その巡の残りと一緒に抽選する。
  巡の変わり目で同じ文が続かないよう、直近30日（`RECENT_DAYS`）に出した文は外す。全部が直近に入るときは、出したのが古い方の半分から選ぶ。
- ガイドの文は `image.screen`（script / pron / word_order / tone）の画面から、`image.from`
  の見出しを含む欄（Card）を `test/screenshots/guide_screenshot.dart` で切り出して1枚貼る。
  見出しにタイ文字が入るもの（語順ガイドなど）は、日本語だけの部分を `from` に書く。
  欄の中の一部だけを貼るときは `to` に次の見出しを書くと、`from` からその手前までを切り出す。
  `from`・`to` に札の語を書くこともでき、同じ語が上にもあるときは `after` に書いた見出しより下で探す。
  折りたたまれた欄（声調変化表など）は、開く見出しを `image.expand` に書くと開いてから撮る。
  描けなかったときは本文だけで出す。
- 一部の文は、読んだ人に体験を聞く一言を `ask` に持つ（例: 「パクチー、好きですか？」）。返信をもらうため、
  日本語の X にだけ本文の最後に付ける。`text` は変えないので、アプリ・TikTok との文言は揃ったまま。
  付けた投稿は履歴に `ask: true` が残るので、表示回数と反応を比べられる。毎回付けると見飽きるので一部だけにする。
- 機能紹介（`feature`）はアプリの機能を1つずつ紹介する文で、`image_file` に書いた固定の画像
  （`feature_images/`）を1枚貼る。文は1機能に書き出しの型ちがいを `variants` で2〜3本持つ
  （`problem`＝「〇〇問題」、`question`＝問いかけ、`scene`＝使う場面から入る）。まず機能を上の
  一巡の決まりで均等に選び、次にその機能の型を均等に選ぶ。選んだ機能と型は履歴の
  `feature_id`・`hook_type` に残るので、型ごとに表示回数を比べられる。ストア用スクショと同じ素材・同じ合成で、ストアから外した画面
  （例文の分解・復習タブ）も残すので枚数はストアより多い。並びと見出しは `feature_captions.json`。
  ランキング・お手本再生・通知時刻・連続日数と 12〜19（語彙テスト・使い方・語の例文一覧・
  並び替え問題・学習の流れ・検索・覚えたカード・ヒアリング）はストアに出さない画面で、素材は
  `store_mock_screens.dart` の 06_ranking / 09_audio / 10_notify / 11_streak / 12_vocabtest〜19_interview。
  ストアの素材を撮り直したら作り直して写す。

  ```bash
  flutter test test/screenshots/store_screenshots.dart --dart-define=DEVICE=iphone \
    --dart-define=CAPTIONS=tools/x_post/feature_captions.json --dart-define=OUT=build/x_post_feature
  cp build/x_post_feature/iphone/ja/*.png tools/x_post/feature_images/
  ```
- 語の使い方（`nuance`）は、辞書の訳のまま使うと誤用になる語（`functions/go/internal/wordnuance` の表など）を
  1語1本で見せる文。型は「✕○の対比」「クイズ」「言いがちな誤用」の3つを回す。タイ語にはすべて読みを付け、
  文は「タイ語／読み／＝訳」の3行にする。クイズの答えは `reply` に持ち、自分へのリプライに
  アプリへのリンク（`app?c=x_reply_nuance`）と一緒に付ける。`reply` の無い文は `LINK_REPLY_NUANCE` の文にリンクを付ける。
  Tips と違ってアプリ・TikTok には出さない（文言を揃える決まりの外）。
- 本文の長さに上限は無い（アカウントが Premium）。書式は
  `python tools/x_post/pick_study_post.py --check` で確かめられる。

## 画面の描画

シミュレータではなく `flutter test` 上で `DetailScreen`・`QuizScreen` を描画する。サインインも
実機も要らず、実UIのピクセルがそのまま得られる。テスト環境にはシステムフォントが
無いので、タイ語（`google_fonts/`）・日本語（`fetch_fonts.sh` が取得）・
MaterialIcons を明示的に読み込んでいる。

`_test.dart` で終わらないファイル名なので、通常の `flutter test` では走らない。

## 事前に必要なもの

1. X Developer Portal でアプリを作り、**Read and write** 権限の OAuth 1.0a
   認証情報（API Key / API Secret / Access Token / Access Token Secret）を発行する。
   これは本人しか取得できない。
2. 発行した4つを Secret Manager に入れる（枠は Terraform が作る）。

   ```bash
   printf '%s' '<値>' | gcloud secrets versions add x-api-key \
     --project=thai-memo-prod --data-file=-
   # x-api-secret / x-access-token / x-access-token-secret も同様
   ```
3. `terraform apply` で `texttospeech.googleapis.com` の有効化と
   シークレットの枠を作る。

## 添付するもの

動画1本。X は 4:5（1080x1350）、YouTube・TikTok は 9:16（1080x1920）。

X は例文・読み・訳だけの画面で、お手本を2回聞いて終わる（約10秒。`--dart-define=X_POST_SHORT=true`）。
約1分は長すぎるとみて 2026-12-20 に短くした。前後の表示回数と反応で比べる。単語の意味はリプライに書く。

`X_POST_SHORT` を付けないと、約1分の次の流れになる（X・TikTok とも 2026-12-20 まで使っていた。今はどの枠でも使っていない）。

1. 例文詳細で「お手本を聞く」を押し、読み上げを繰り返しながら例文を読む間を置く
   （英語版は長め）。読み上げが言い終わったところで止める
2. 「使い方」の欄 → 単語を1語ずつ、画面の中央に送って見せる（語数で1語の秒数を決め、全体で約1分）
3. 学習単語の行で単語の詳細（声調解説）を開く。収まらなければ中を下まで送る
4. 確認クイズに切り替え、考える間を置いて正解を押す。`build_quiz.py` がクイズを
   作れなかった例文は、3 で終える

実際に操作したときと同じ描画を `flutter_test` 上で1コマずつ撮り、音声は読み上げが
始まった位置ごとに重ねる。BGM は `fetch_bgm.py` が GCS の `x_post/bgm/` から1曲選んで取り、
`build_video.py --bgm` が小さく敷く（BGM を付けるのは YouTube だけ。X・TikTok は付けない）（ラウドネスを -28 LUFS にそろえ、読み上げの間はさらに下げ、最後はフェードアウト）。
音源は YouTube オーディオ ライブラリの「帰属表示が不要」の10曲（2026-12-04 から。旧 OpenTracks の曲は `x_post/bgm_old/`）。ライセンス上、音源ファイルは公開の場所に
置けないので、このリポジトリには入れない。曲を足すときは同じ場所に英数字の名前で mp3 を置く。
「こんな時なんて言う？」の動画はポップな4曲を `x_post/bgm_pop/` から順に回す（`--prefix x_post/bgm_pop/ --rotate`。YouTube だけ）。クレジットの要る曲はメタデータ `credit` に表記を入れると、説明欄に足される。
タイ語フォントはアプリ既定の Sarabun に固定する。

確認クイズのダミーは、同じ例文のほかの語の意味から選ぶ（生成しないので費用はかからない）。

## TikTok 用の素材（Google Drive）

TikTok（@daily_thai4）は日本語だけ（2026-11-29 に英語から切り替え。ワークフローの `TIKTOK_LANG`）。Drive のフォルダ（`issue_drive_token.py` が作る）へ置く。
洗い替えで、残るのは最新の1日分だけ。その日の分を置けたら、前の日の分をゴミ箱へ移す（`upload_to_drive.py --replace`）。移すのは `<日付>_tip_`・`_guide_`・`_sentence_` で始まるものだけで、手で置いた試し用の動画（`<日付>_app_*` など）は残る。

| 枠 | 置くもの |
| --- | --- |
| Tips かガイド（奇数日の1回、Terraform の `tiktok_daily_schedule`。ワークフローの `platform=tiktok`（tiktok ジョブ）、ガイドは1・5・9…日、Tips は3・7・11…日） | `<日付>_<tip|guide>_*`: 日本語の文字カード画像（`tip_card_screenshot.dart`。見出しは Tips / Guide）と説明文。置けたら `x_post/tiktok/posted.json` に記録して重ねない |

前の形の例文の動画（「こんな時なんて言う？」、9:16）は 2026-12-25 に止めた。11/29〜12/24 の視聴数の中央値が Tips・ガイド 307、例文 134 だった。声調の線を付けた形でも伸びず、2026-12-26 に例文は自動で作るのをやめた（Tips・ガイド以外は、その場で作って試す）。視聴者はどの回も日本が7〜9割で、タイが5〜21%（伸びた回ほどタイが多い）。

`study_posts.json` で `x_first: true` を付けた文は、日本語の X だけ今の巡で先に出す（2026-12-25 から。表示が伸びた型：文字の仕組みの「へえ」・定番の言葉の意外な意味・旅行ですぐ使う一言・失敗談。伸びなかったのは文化の雑学・抽象的な文法・音の聞き分け）。
`study_posts.json` で `tiktok_first: true` を付けた文は、TikTok だけ今の巡で先に出す（2026-12-25 から。タイ人も「そうそう」と言える、タイ語・タイの習慣の話）。

Tips・ガイドの英語の文は `study_posts.json` の `text_en`（Codex が書いた）。
カード画像には絵文字のフォントが無いので、絵文字は落とす（説明文には残る）。

### 始めるまで（本人の作業）

1. `terraform apply`（Drive API の有効化と secret `google-drive-upload` の枠）
2. GCP コンソールで OAuth クライアント ID（デスクトップ アプリ）を作り、JSON を落とす
3. 本人のアカウントで許可して鍵を入れる（フォルダもここで作る）

   ```bash
   uv run --with google-auth-oauthlib --with google-cloud-secret-manager --with requests \
     python tools/x_post/issue_drive_token.py --project thai-memo-prod \
     --client-secret ~/Downloads/client_secret_xxx.json
   ```

## ローカルでの確認

```bash
pip install -r tools/x_post/requirements.txt
tools/x_post/fetch_fonts.sh

python tools/x_post/pick_sentence.py --project thai-memo-prod --out build/x_post
python tools/x_post/synth_tts.py --sentence build/x_post/sentence.json --out build/x_post
flutter test test/screenshots/tiktok_video_screenshot.dart \
  --dart-define=X_POST_SENTENCE=build/x_post/sentence.json \
  --dart-define=X_POST_SHORT=true \
  --dart-define=TIKTOK_OUT=build/x_post \
  --dart-define=X_POST_AUDIO_MS=4000 --dart-define=X_POST_LANG=ja
python tools/x_post/build_video.py --out build/x_post --format x
python tools/x_post/post_to_x.py --project thai-memo-prod --out build/x_post --dry-run
```

GitHub Actions からは `workflow_dispatch` の `dry_run` で同じ確認ができる。
生成物は artifact `x-post-media` に上がる。

## Threads

X と同じワークフローを `platform=threads` で動かし、同じ枠の時刻に Threads にも出す。

- 中身の作りは X と同じ（例文は動画＋画像3枚、Tips・ガイドは同じ投稿文）。
- 例文は X と別の文にする。`pick_sentence.py --platform threads` は X と Threads の両方の
  投稿済みを外して選ぶ。同じ枠の2本はワークフローの `concurrency` で順に走るので、
  後の方が先の投稿を見て選べる（その分、後の方は数分遅れる）。
- 記録は `x_post/threads/posted.json`。テーマの点数は Threads 自身の表示回数（インサイトの views）で付ける。
- 投稿は `post_to_threads.py`。Threads はメディアを URL で取りに来るので、`x_post/threads/media/` に
  置いて署名付き URL を渡し、投稿後に消す。動画＋画像はカルーセルにする。
- トークンは長期トークン（60日）。投稿のたびに、Secret Manager の最新版が7日より古ければ延長して版を足す。
- Scheduler のジョブは `threads_post_enabled = true` で `post-daily-threads-<枠>` が作られる。

### 始めるまで（本人の作業）

1. Threads アカウントを作る（Instagram アカウントから）。
2. [Meta for Developers](https://developers.facebook.com/apps) でアプリを作り、ユースケースに
   「Threads API にアクセス」を選ぶ。権限は `threads_basic` `threads_content_publish` `threads_manage_insights`。
3. アプリの「役割」で投稿する Threads アカウントを Threads テスターに追加し、Threads の
   設定 → アカウント → ウェブサイトのアクセス許可 → 招待 で承認する
   （自分のアカウントにだけ出すので、アプリ審査は要らない）。
4. ユースケースの設定画面の「User Token Generator」で短期トークンを出し、長期トークンに替える。

   ```bash
   curl -s "https://graph.threads.net/access_token?grant_type=th_exchange_token&client_secret=<アプリシークレット>&access_token=<短期トークン>"
   ```
5. 長期トークンを Secret Manager に入れる（枠は Terraform が作る）。

   ```bash
   printf '%s' '<長期トークン>' | gcloud secrets versions add threads-access-token \
     --project=thai-memo-prod --data-file=-
   ```
6. `workflow_dispatch` で `platform=threads` `dry_run=false` を1回手で流して確かめ、
   `terraform/prod.tfvars` の `threads_post_enabled = true` にして `terraform apply`。

## 英語アカウント

英語の X アカウント（@daily_thai11）にも例文を出す。ワークフローの `lang=en` で切り替える。

- 候補は `corpus_pool_en.json`（訳は英語、テーマ名は日本語のまま）。画面は英語の UI で撮る（`X_POST_LANG`）。
- 投稿済みと履歴は `x_post/en/posted.json`。日本語アカウントとは別に選ぶので、同じタイ語が両方に出ることはある。
- 出すのは例文だけ（Tips・ガイド・機能紹介と Threads は日本語だけ）。
- 開発者アプリ（`x-api-key` / `x-api-secret`）は共通で、Access Token だけ
  `x-access-token-en` / `x-access-token-secret-en` に分ける。発行は
  `python tools/x_post/issue_x_token.py --project thai-memo-prod --lang en --expect daily_thai11`
  （ブラウザで @daily_thai11 として許可し、出た PIN を `--pin` に付けてもう一度実行する。トークンは Secret Manager に直接入る）。
- 枠は Terraform の `x_post_en_slots`（米国西部の時刻。枠と曜日も `--tz America/Los_Angeles` で数える）。鍵を入れてから足して `terraform apply` する。

ダウンロードページ（`public/app.html`）は端末の言語（日本語・韓国語）、それ以外は時間帯
（Asia/Tokyo・Asia/Seoul）で ja / ko を選び、残りは en で出す。App Store は国を付けない
URL で、開いた人の国のストアへ飛ぶ。英語アカウントの BIO からは `?c=x_en_bio` で計測する。

## 声調の線の動画（YouTube の12時）

`build_pitch_short.py`（画面は `pitch_short.html`）。場面 → 例文を普通の速さで（声に合わせて線が伸びる）→ 訳 → ゆっくり（声調の名前と「上げる」「下げる」の言葉付き）→ 単語ごとの意味 → もう一度、の約20秒。

最後にアプリの紹介（発音採点 → 文字のしくみ → クイズ → アプリ名と検索。約16秒）を付け、合わせて約33秒にする（日英韓とも。X には付けない）。読み上げの文言と画像は `build_pitch_short.py` の `CTA`、締めの画面の言葉は `END_LABELS`。付けた動画は履歴に `cta: true` が残るので、付ける前（2026-12-26 まで）と再生回数を比べられる。
発音採点の場面は `cta_images/<lang>/score.mp4`（結果画面をシミュレーターで録画し、画面の部分だけ 844×1163・30fps に切り出したもの）を `score.png` に重ねる。画面を変えたら、`test/screenshots/pronunciation_result_mock_app.dart` を録画して差し替える。

- 線は声調ごとに決まった直線（`pitch.py` の `TONES`）。高声と上昇声は同じ向きで、高声は真ん中より上、上昇声は下に置く。読み上げの実際の高さは文の中で崩れ、習った声調と違って見えるので使わない。声調はローマ字読みの記号から決め（画面の読みはカナで、タイ文字と一緒に声に合わせて色が付く。カナにできない綴りだけローマ字）、線の横の長さは読み上げの音節の長さに合わせる。
- 音節の切れ目は、タイ語の音声認識モデル [airesearch/wav2vec2-large-xlsr-53-th](https://huggingface.co/airesearch/wav2vec2-large-xlsr-53-th)（AIResearch.in.th、CC BY-SA 4.0）に例文を当てはめて決める。モデルは約1.2GB で、GitHub のキャッシュに置く。Meta の MMS は商用不可なので使わない。
- 音声と文が合わないときは、同じ性別の別の声で録り直す（3人まで）。それでも駄目なら `build_scene_short.py` の線の無い動画にする（日本語だけ。英語・韓国語はその日は出さない）。
- 線の付いた動画で出した回は、履歴に `video: pitch` が残る。

## YouTube Shorts

毎日9時に、Tips のカード動画を日本語（@mainichi_thai）と英語（@daily_thai_en）のチャンネルへ1本ずつ出す（2026-12-31 から）。例文と韓国語は止めている。ワークフローの `platform=youtube`。鍵は言語ごとに分け、日本語は secret `youtube-upload`、英語は `youtube-upload-en`。

- 英語・韓国語（`lang=en` / `ko`）は、場面・訳・単語の意味・声調の言葉・題名・説明欄をその言語にし、読みはローマ字にする。例文は3言語で同じ文を使わない（記録は `x_post/<lang>/youtube/posted.json`）。韓国語は韓国語プールの確認済みの文、英語は確認済みの短い文がほとんど無いので日本語の確認済みの文を Gemini で英訳する。
- 英語・韓国語の Tips は `study_posts.json` の `text_en` / `text_ko`。`youtube_first` の文には両方要る（`--check` で確かめる）。
- 例文は X と別の文にする（`pick_sentence.py --platform youtube` がほかの投稿先の投稿済みを外す）。
- 「こんな時なんて言う？」の動画（2026-12-16〜24 は19時に出していた。今は声調の線を出せなかったときの代わり）は、場面の問いかけ → タイ語・読み・訳 → 単語ごとの意味 → 文をもう一度 → 学習単語の解説1文（例文の中での使い方ではなく、単語の一般的な意味とニュアンス。使う場面は限定しすぎるので書かない。アプリの確認クイズの解説を短くしたもの。作れなければ飛ばす）、の20〜25秒。広告に見えないよう、アプリの案内は入れず、最後の1秒だけ下に小さくアプリ名を出す。
  読み上げ（Chirp3-HD）は1語だけだと約2割が無音で返るので、`build_scene_short.py` が長さを見て録り直す。
  `pick_sentence.py --style scene` が、確認済みの3〜6語の文から選び、
  書き出し2行と絵文字を Gemini に考えさせて `scene.json` に書く。`build_scene_short.py` が `scene_short.html` を Chrome で1コマずつ撮る。
  カナは `kana.py` がローマ字から規則で作る。
- テーマの点数は、今の形式の投稿（履歴の `hook_type` が `konna`）だけでつける。前の形式とは再生回数の水準が違い、混ぜると形式を替えたあとに出したテーマに偏る（12/16〜20 は5日ともタイ生活だった）。
- 語の使い方のショート（`build_nuance_short.py`）は枠から外した。手で出すときは `kind=nuance`。
- 再生回数は、次に同じ種類を出すときに取り直して履歴（`x_post/youtube/posted.json`）に重ねる。Tips・ガイドのカード動画は `pick_study_post.py` が両方まとめて取る（2026-12-13 までは取っていなかった）。
- 同じ日の同じ枠は1本だけ出す（`slot_claim.py` が投稿の直前に `x_post/claims/` に印を作る。TikTok 用の Drive も同じ）。Scheduler の二重起動や、記録に失敗したあとの再実行で重ならない。枠を空にした手動の実行は確かめない。
- 書き出しは「〈場面〉、〈したいこと〉とき」（例: 屋台で、辛さをひかえてほしいとき）。Gemini には場面・したいことだけを選ばせ、文はコードで組む。動画では問いかけを省くので、場面だけで意味が通る形にしている
- 動画の最初の画面・読み上げ・タイトル・説明文は「〈場面〉、〈したいこと〉ときのタイ語」に揃える（次にタイ語の文が来ると分かるように。2026-12-25 から）。英語は「Thai for 〜」、韓国語は「〜 때 쓰는 태국어」。書き出しを作れなかったときの決まり文句も同じ形（「あいさつするときのタイ語」）。
- タイトルは「書き出し｜タイ語 #タイ語 #Shorts」（100字を超えたらタイ語を落とす）。声調の線の動画は頭に「【声調が見える】」（英語 `See the tones:`、韓国語 `[성조가 보이는 태국어]`）を付ける。説明欄は X と同じ本文に、
  アプリの案内と `app?c=youtube_shorts` のリンクを足す。カテゴリは教育。
- 記録は `x_post/youtube/posted.json`。テーマの点数は YouTube の再生回数で付ける（`videos.list`、1回 1 ユニット）。
- 投稿は `post_to_youtube.py`。`videos.insert` の上限は1日100本（2026-06 から専用の枠。前は1日6本ほどだった）。
- Scheduler のジョブは `terraform/prod.tfvars` の `youtube_post_slots` に枠を足すと `post-daily-youtube-<枠>` が作られる。
- YouTube に出す Tips は、`study_posts.json` で `youtube_first: true` を付けた文だけ（2026-12-25 から。出し終えたら同じ文の2巡目）。再生が伸びたのは、見出しにタイ文字が無く、日本語だけで話が分かってオチのある回だったため。
- `kind = "study"` の枠は Tips とガイドを日替わりで出す（今は使っていない）。TikTok と同じカード画像を
  `build_card_video.py` が本文の長さに合わせた尺（8〜30秒）の静止画動画にする。タイトルは本文の見出し。

### 始めるまで（本人の作業）

1. 投稿する YouTube チャンネルを作る。
2. `terraform apply`（YouTube Data API の有効化と secret `youtube-upload` の枠）。
3. GCP コンソールで OAuth 同意画面を「本番」にする（「テスト」のままだとリフレッシュトークンが7日で切れる）。
   OAuth クライアントは Drive 用（secret `google-drive-upload`）のものを使い回す。
4. チャンネルのアカウントで許可して鍵を入れる。

   ```bash
   uv run --with google-auth-oauthlib --with google-cloud-secret-manager --with requests \
     python tools/x_post/issue_youtube_token.py --project thai-memo-prod
   ```

   英語チャンネルの鍵は `--lang en` を付ける（別のチャンネルを選ぶと入れずに止まる）。
5. [YouTube API Services の監査](https://support.google.com/youtube/contact/yt_api_form)を申請する。
   監査を通す前のプロジェクトから上げた動画は**非公開に固定**されるので、通るまでは YouTube Studio で手で公開にする。
6. `workflow_dispatch` で `platform=youtube` を1回手で流して確かめ、`youtube_post_slots` に枠を足して `terraform apply`。
