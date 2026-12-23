// 購読の管理・解約ページを案内するストアの判定。
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thai_memo/core/platform/store_platform.dart';
import 'package:thai_memo/presentation/providers/remaining_quota_provider.dart';

StorePlatform? _store(Map<String, dynamic>? subscription) {
  final container = ProviderContainer(overrides: [
    userDocProvider.overrideWithValue(
        AsyncValue.data({if (subscription != null) 'subscription': subscription})),
  ]);
  addTearDown(container.dispose);
  return container.read(managedSubscriptionStoreProvider);
}

void main() {
  test('有効な購読は、購読したストアを返す', () {
    for (final status in ['active', 'canceled', 'grace_period']) {
      expect(_store({'platform': 'android', 'status': status}),
          StorePlatform.googlePlay);
      expect(
          _store({'platform': 'ios', 'status': status}), StorePlatform.appStore);
    }
  });

  test('購読が無い・切れている・手動付与なら返さない', () {
    expect(_store(null), isNull);
    expect(_store({'platform': 'ios', 'status': 'expired'}), isNull);
    expect(_store({'platform': 'manual', 'status': 'active'}), isNull);
  });

  test('買い切りの人は、前の購読の自動更新が続いているときだけ返す', () {
    final lifetime = {'platform': 'ios', 'status': 'active', 'lifetime': true};
    expect(_store(lifetime), isNull);
    expect(_store({...lifetime, 'auto_renewing': true}), StorePlatform.appStore);
  });
}
