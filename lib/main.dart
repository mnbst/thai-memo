import 'dart:async';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/loading_tip_deck.dart';
import 'firebase_options_dev.dart';
import 'firebase_options_prod.dart';
import 'firebase_options_tester.dart';
import 'services/analytics_service.dart';

/// App Check デバッグトークン。dev/tester の Firebase に登録済みの値を
/// `--dart-define-from-file=dart_defines.json`（git 管理外）で渡す。
/// 未指定なら null を渡し、SDK 既定のトークン探索に任せる。
const String? _appCheckDebugToken =
    String.fromEnvironment('APP_CHECK_DEBUG_TOKEN') == ''
        ? null
        : String.fromEnvironment('APP_CHECK_DEBUG_TOKEN');

void main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // フォントは google_fonts/ に同梱済み。実行時に fonts.gstatic.com へ
  // 取りに行かせない（オフライン・低速回線でのフォールバックを防ぐ）。
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('google_fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['google_fonts'], license);
  });

  // Flutter は支援技術が接続されるまでセマンティクスツリーを構築しないため、
  // Maestro などアクセシビリティ経由でUIを読む自動化ツールからは中身が空に見える。
  // debug ビルドでのみ常時有効にする（release は従来どおり必要時のみ構築）。
  if (kDebugMode) {
    SemanticsBinding.instance.ensureSemantics();
  }

  // Initialize Firebase（環境に応じて設定を切替）
  final firebaseOptions = AppConfig.isProd
      ? ProdFirebaseOptions.currentPlatform
      : AppConfig.isTester
          ? TesterFirebaseOptions.currentPlatform
          : DefaultFirebaseOptions.currentPlatform;
  try {
    await Firebase.initializeApp(options: firebaseOptions);
  } on FirebaseException catch (e) {
    if (e.code != 'duplicate-app') rethrow;
  }

  await AnalyticsService.instance.configureCollection();

  // クラッシュと未処理の例外を Crashlytics に送る。debug は手元で見えるので送らない。
  await FirebaseCrashlytics.instance
      .setCrashlyticsCollectionEnabled(!kDebugMode);
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  // App Check（未 activate だとダミートークンが送られサーバ側の検証が失敗する）。
  // シミュレータは App Attest を使えないため debug provider を使う。SDK は
  // デバッグトークンをプロセス環境変数からしか読まず flutter run では渡せないので、
  // dart-define で受け取って明示的に渡す（未指定だと SDK がランダム UUID を生成し、
  // 未登録なのでトークン交換に失敗する）。
  // 取得に失敗してもアプリは継続させる（現状 enforcement は UNENFORCED）。
  try {
    await FirebaseAppCheck.instance.activate(
      providerApple: kDebugMode
          ? const AppleDebugProvider(debugToken: _appCheckDebugToken)
          : const AppleAppAttestProvider(),
      providerAndroid: kDebugMode
          ? const AndroidDebugProvider(debugToken: _appCheckDebugToken)
          : const AndroidPlayIntegrityProvider(),
    );
  } catch (e, stack) {
    debugPrint('App Check activation failed: $e');
    FirebaseCrashlytics.instance
        .recordError(e, stack, reason: 'App Check activate failed');
  }
  // トークンを取れないと SDK はダミーを送り、サーバーには「invalid」としか
  // 見えない。端末側の理由（App Attest / Play Integrity のエラー）を
  // Crashlytics に残し、App Check を必須にできるか判断する材料にする。
  unawaited(_reportAppCheckTokenFailure());

  // Run app with Riverpod
  await LoadingTipDeck.instance.load();

  runApp(const ProviderScope(child: ThaiMemoApp()));
}

/// App Check のトークンを一度取ってみて、取れなければ致命的でない例外として
/// Crashlytics に送る。取れたトークンは SDK がキャッシュし、以後の呼び出しで使う。
Future<void> _reportAppCheckTokenFailure() async {
  try {
    await FirebaseAppCheck.instance.getToken().timeout(
          const Duration(seconds: 20),
        );
  } catch (e, stack) {
    debugPrint('App Check token fetch failed: $e');
    await FirebaseCrashlytics.instance
        .recordError(e, stack, reason: 'App Check token fetch failed');
  }
}
