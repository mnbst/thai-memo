- 出力する情報は常に必要最小限ででわかりやすいものにしてください
- デプロイ（firebase deploy / terraform apply / deploy スクリプト）の前に、出し先の環境（tester/prod）をユーザーに確認する
- 画面の変更やモックは、`flutter run` でシミュレータに起動して確かめてよい（許可は不要）。コード変更後は `flutter analyze` も通す
- アプリの読み込み中 tips（`lib/l10n/app_*.arb` の `loadTip_*`）の ja・en は、X（`tools/x_post/study_posts.json` の text・text_en）と同じ文言にする（段落を見出し・タイ語・要点に分けるだけ。ko は X に無いので別）。X と TikTok / YouTube ショート（`tools/tiktok/scripts.json`）も同じ文言に揃える。どれかを直したら残りも揃える
- サーバー側の動作を変える（削除・上限変更など）ときは、旧クライアントのためにユーザーdocのフラグ等で分岐し、旧ユーザーには従来の動作を残す

# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

# Context management

Before writing new code:

- Read `docs/code_index.md` to understand the codebase structure and locate relevant files.
- Inspect relevant files.
- Do not keep investigation logs in context.
- Run `compact` after analysis.
- Then start implementation.

Goal: minimize token usage.

## Code index maintenance

ファイルの新規追加・削除・大幅な役割変更を行った場合、`docs/code_index.md` を更新すること。説明は1行で簡潔に。

## Project Overview

「まいにちタイ語」はタイ語学習Flutterアプリ。Google Gemini AIとFirebase Cloud Functionsで毎日タイ語例文を生成し、単語分解・発音・日本語訳を提供する。UIとエラーメッセージは日本語。

Main code: lib/
Backend: Cloud Functions
Infra: Terraform

Ignore:
android/
ios/
build/
node_modules/

## Build & Development Commands

```bash
# Install dependencies
flutter pub get

# Run code generation (JSON serialization)
dart run build_runner build --delete-conflicting-outputs

# Run the app
flutter run

# Run tests
flutter test
flutter test test/widget_test.dart  # single test

# Static analysis
flutter analyze

# Cloud Functions - JavaScript (Auth triggers only)
cd functions/javascript && npm install && npm run build
cd functions/javascript && npm run deploy

# Cloud Functions - Go
cd functions/go && go test ./...
# tester は origin/tester、prod は origin/main から（作業ツリーから出さない）
scripts/deploy_go_functions.sh tester deliverDailySentence   # 先に tester ブランチへマージする
scripts/deploy_go_functions.sh prod deliverDailySentence dailyBatch

# iOS（手元の Mac でビルドして TestFlight へ。--no-upload でビルドだけ）
# 本番は main、テスター版は tester に、先にマージして push する。作業ブランチからは出さない
scripts/distribute_ios_prod.sh 1.4.53         # origin/main から
scripts/distribute_ios_tester.sh              # origin/tester から

# Firestore Rules デプロイ
firebase deploy --only firestore:rules

# Infrastructure (in terraform/ directory)
# 環境: tester, prod（dev は 2026-11 に tester へ統合）
# シークレットは secrets/<env>.tfvars（gitignore済み）に分離。2つの -var-file が必須。
cd terraform
terraform init -backend-config=backends/<env>.tfbackend -reconfigure
terraform plan  -var-file=<env>.tfvars -var-file=secrets/<env>.tfvars
terraform apply -var-file=<env>.tfvars -var-file=secrets/<env>.tfvars
```

## Architecture

Clean Architecture with three layers:

- **data/** — Datasources (SQLite via `database_helper.dart`, secure storage, backend API, Gemini API), models with JSON serialization (`json_serializable`), repository implementations
- **domain/** — Use cases (`GenerateSentence`, `GetSentences`, `DeleteSentence`)
- **presentation/** — Riverpod providers (`StateNotifierProvider` for sentence state), screens (Home with 4 tabs: 例文/クイズ/履歴/設定), widgets

Key services outside the layers:
- `FirebaseAuthService` — Google/Appleサインイン（匿名認証は非対応）
- `PurchaseService` — アプリ内課金・サブスクリプション検証
- `AdmobService` — 広告管理（Premium時は非表示）
- `TtsService` — タイ語発音のText-to-Speech

## State Management

Flutter Riverpod v2. Providers are defined in `lib/presentation/providers/sentence_provider.dart`. The main controller is `SentenceController` (StateNotifier) managing sentence generation, favorites, and deletion.

## Data Flow for Sentence Generation

1. App authenticates via Google/Apple Sign-in (Firebase Auth)
2. `BackendApiService` calls `generateThaiSentence` Cloud Function (asia-northeast1)
3. Cloud Function retrieves Gemini API key from GCP Secret Manager, calls Gemini API
4. Response is parsed into `ThaiSentence` + `WordBreakdown` models and saved to local SQLite DB

## Database

SQLite (`thai_memo.db`) with tables: `sentences`, `word_breakdowns`, `generation_logs`, `quiz_results`, `quiz_stats`, `daily_activity`, `streak_stats`. Foreign keys enabled with CASCADE delete. Schema constants in `lib/core/database_constants.dart`.

## Backend

- Cloud Functions:
  - `functions/go/` — Go 1.27: callable、生成、課金、通知、定期バッチの13関数
  - `functions/javascript/` — TypeScript (Node.js 22): `onUserCreate`、`deleteUserData` のAuthトリガー2関数
- Terraform IaC in `terraform/` for GCP resources (2環境: tester/prod、backend configで切り替え)
- Region: asia-northeast1 (Tokyo)
- GCP プロジェクト: tester=`thai-memo-67139` / prod=`thai-memo-prod`。dev は 2026-11 に tester へ統合し、手元のデバッグビルド（ENV 未指定）も tester を使う。CI の SA は `github-actions-deployer@<project>.iam.gserviceaccount.com`（tester/prod）
- Go 関数は `scripts/deploy_go_functions.sh`（tester は origin/tester、prod は origin/main を取り出した worktree から `gcloud functions deploy --gen2`）、JS AuthトリガーはFirebase CLIで個別デプロイする（`firebase deploy --only "functions:js-functions:<関数名>"`。codebase名を省くと No function matches）。ローカルの作業ツリーから出すと main の変更が抜けることがある。tester で試すときも、先に tester ブランチへマージしてから出す。
- Go 関数のデプロイには `--service-account=functions-runtime@<project>.iam.gserviceaccount.com` を必ず付ける（詳細は `functions/go/functions.go` 冒頭）。
