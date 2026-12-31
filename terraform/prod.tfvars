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
# 朝はこの3テーマだけ（2026-12-25 から）。
x_post_themes = "タイ旅行,タイ生活,恋愛"

# 朝以外の X 投稿枠。Actions の実行に数分かかるので、投稿は指定時刻の数分後になる。
# 10:00 と 15:00 は例文ではなく Tips・ガイド（tools/x_post/study_posts.json）を出す。
# 12:00 は声調の線の動画（style = "pitch"）で、朝に出さないテーマを出す。
x_post_extra_slots = {
  "1000" = { schedule = "0 10 * * *", kind = "tip" }
  "1200" = { schedule = "0 12 * * *", themes = "趣味,学校,タイ文化,あいさつ,仕事,推し活,BLドラマ", style = "pitch" }
  # ガイドの枠は 2027-01-01 から止めている。戻すときの値:
  # "1500" = { schedule = "0 15 * * *", kind = "guide" }
  # 語の使い方の枠は 2026-12-15 から止めている。戻すときの値:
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

# YouTube Shorts。Tips のカード動画（study_posts.json の youtube_first の文）だけを、毎日9時に
# 日本語（@mainichi_thai）と英語（@daily_thai_en）のチャンネルへ1本ずつ出す（2026-12-31 から）。
# 例文と韓国語は止めている。動画作りに2分ほどかかるので早めに起動する。
youtube_post_slots = {
  "0900-tip"    = { schedule = "57 8 * * *", kind = "tip" }
  "0900-tip-en" = { schedule = "57 8 * * *", kind = "tip", lang = "en" }
}

# 配信の鍵は GitHub の prod 環境（Environment secrets）にある。
# ci-google-play-service-account は scripts/play_release.py が読むので残す。
deploy_ci_secrets = ["ci-google-play-service-account"]
