project_id                    = "thai-memo-prod"
region                        = "asia-northeast1"
firebase_project_display_name = "Thai Memo Prod"
google_client_id              = "219961294368-6lf7vceshitof77mflvjm0jujcbok68j.apps.googleusercontent.com" # TODO: GCP Console > APIs & Services > Credentials から取得
apple_client_id               = "com.thaimemo.thaiMemo"
apple_team_id                 = "5KTT2C466P"
apple_key_id                  = "JGPGZZ5HRP"
ci_service_account_email      = "github-actions-deployer@thai-memo-prod.iam.gserviceaccount.com"
github_repo                   = "mnbst/thai-memo"
github_allowed_refs           = ["refs/heads/main"]
alert_email                   = "gcp.demo.776@gmail.com"
billing_account               = "0189A7-F96D31-DD85EC"
budget_amount                 = 10000
enable_firestore_protection   = true
ios_app_id                    = "1:219961294368:ios:88e70ed652a72f10b70645"

# X 投稿のテーマ。変えたら terraform apply するだけでよい（プッシュ不要）。
# 空なら全テーマから、枠ごとの表示回数を見て選ぶ（tools/x_post/README.md）。
# 朝は表示の中央値が高い3テーマだけ（2026-12-25 から。11月以降で旅行 549・恋愛 523・生活 510）。
x_post_themes = "タイ旅行,タイ生活,恋愛"

# 朝以外の X 投稿枠。Actions の実行に数分かかるので、投稿は指定時刻の数分後になる。
# 10:00 と 15:00 は例文ではなく Tips・ガイド（tools/x_post/study_posts.json）を出す。
# 2026-11-24 に 17:00（例文）と 20:00（機能紹介）を止めたが、残った枠の表示は戻らなかったので
# 2026-11-30 に 17:00 を戻し、20:00 は機能紹介を19機能×書き出し3型に増やして戻した。
# 2026-12-12 に 20:00 を再び止めた。同じ文の3周目に入り表示が全投稿で最低（216〜362）になったため。
# 2026-12-23 に 12:00 の例文（中央値 511）を止め、20:00 に Tips を足した。表示が一番多い Tips
# （10:00 で中央値 1,097）を夜に置き、時間帯の良し悪しを見る。2週間後に中央値 700 以上なら続け、500 以下なら 12:00 へ移す。
# 2026-12-24 に 12:00 の例文を戻した（枠を減らしてもほかの枠の表示は増えないため）。20:00 の Tips は遅すぎるので
# 18:00 へ移した。
# 2026-12-25 に 12:00（例文）と 18:00（Tips）を止めた。残りは 7:00（例文）・10:00（Tips）・15:00（ガイド）。
# 同日、朝を 8:00 に移し、12:00 の例文を朝に出さない7テーマで戻した。どのテーマが受けるかを比べる
# （各5本そろうまで均等に出す。1月中旬に見直す）。12時台は X の反応が一番多い時間帯。
# 2026-12-26 に 12:00 の動画を、YouTube の12時と同じ声調の線の形（タイ語の読み上げだけ。場面・訳は本文、
# 単語の意味はリプライ）に替えた。同日、本文は朝と同じ意味当て（訳はリプライ）に戻した。前の形の 12:00 の例文（中央値 511）と表示を比べる。
x_post_extra_slots = {
  "1000" = { schedule = "0 10 * * *", kind = "tip" }
  "1200" = { schedule = "0 12 * * *", themes = "趣味,学校,タイ文化,あいさつ,仕事,推し活,BLドラマ", style = "pitch" }
  "1500" = { schedule = "0 15 * * *", kind = "guide" }
  # 2026-12-13 に 17:00 を例文から語の使い方に替えた。17:00 の例文は表示の中央値が全枠で最低（394）だったため。
  # 同日、สบายดี の回で誤った使い分けを出した（ネイティブの指摘）ため止め、2026-12-14 に戻したが、
  # 内容が難しすぎるので 2026-12-15 に取りやめた。
  # "1700" = { schedule = "0 17 * * *", kind = "nuance" }
}

# 英語アカウント（@daily_thai11）の例文枠（米国西部の時刻）。2026-11-04 に投稿を停止。
# 再開するときはこれにする（昼休みと夜。東部の 15 時・22 時）:
# x_post_en_slots = {
#   "1200" = { schedule = "0 12 * * *" }
#   "1900" = { schedule = "0 19 * * *" }
# }
x_post_en_slots = {}

# TikTok 用の Tips・ガイドのカード画像（Drive に置くだけ）。12:10 JST。
# 12:00 の枠は X・YouTube・TikTok を5分ずつずらす。同時に起動すると GitHub の順番待ち（concurrency）で
# 止まったまま動かないことがあった（2026-12-21、X の投稿が出なかった）。
# 2026-12-27 に毎日から2日に1回（奇数日）へ減らした。Tips とガイドの交互はワークフローが日付で決める。
# 2026-12-28 から、しばらく手動で出す（post-daily-x.yml を platform=tiktok で手で起動する）。戻すときの値:
# tiktok_daily_schedule = "10 12 1-31/2 * *"
tiktok_daily_schedule = ""

# Threads への自動投稿（X と同じ枠で、例文は別の文）。threads-access-token に
# トークンを入れてから true にする（tools/x_post/README.md の「Threads」）。
threads_post_enabled = false

# YouTube Shorts。2026-11-19 開始。
# Tips のカード動画（study_posts.json の youtube_first の文。ガイドは出さない）。
# 12時は、声調を線で見せる例文の動画（build_pitch_short.py）。前の形の例文の動画
# （「こんな時なんて言う？」）は再生がカード動画の1/5〜1/10 だったので 2026-12-25 に止めた。
# 例文も Tips も12時（Tips は 2026-12-27 に9時から移した）で、それぞれ日本語・英語・韓国語を1本ずつ出す（文は別々。19時の例文は 2026-12-26 に止めた）。
# 2026-12-27 に毎日から2日に1回へ減らし、Tips（1・5・9…29日）と例文（3・7・11…31日）を交互に出す。
# 投稿の間隔と再生の伸びに相関は無く（YouTube 公式）、反応の弱い動画を重ねないため。月の変わり目だけ間隔や順番がずれる。
# API の投稿の上限は1日100本（2026-06 から。前は6本）。
# 2026-12-28 から、しばらく手動で出す（post-daily-x.yml を platform=youtube で手で起動する）。戻すときの値:
# youtube_post_slots = {
#   "1200-tip"    = { schedule = "57 11 1-29/4 * *", kind = "tip" } # 動画作りに2分ほどかかる
#   "1200-tip-en" = { schedule = "58 11 1-29/4 * *", kind = "tip", lang = "en" }
#   "1200-tip-ko" = { schedule = "59 11 1-29/4 * *", kind = "tip", lang = "ko" }
#   "1200"        = { schedule = "56 11 3-31/4 * *", kind = "sentence" } # 動画作りに3分ほどかかるので、12時に出るよう早めに起動する
#   "1200-en"     = { schedule = "57 11 3-31/4 * *", kind = "sentence", lang = "en" }
#   "1200-ko"     = { schedule = "58 11 3-31/4 * *", kind = "sentence", lang = "ko" }
# }
youtube_post_slots = {}

# 配信の鍵は GitHub の prod 環境（Environment secrets）にある。
# ci-google-play-service-account は scripts/play_release.py が読むので残す。
deploy_ci_secrets = ["ci-google-play-service-account"]
