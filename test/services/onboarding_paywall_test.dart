import 'package:flutter_test/flutter_test.dart';
import 'package:thai_memo/services/onboarding_paywall.dart';

void main() {
  test('初回のペイウォールを引き継ぐのは、2回目のまとめクイズの前だけ', () {
    expect(onboardingPaywallUnfinished(null), isFalse);
    // 例文1つの最初のセットで始めていない、これまでのユーザー。
    expect(onboardingPaywallUnfinished({'quiz_generated_count': 0}), isFalse);
    expect(onboardingPaywallUnfinished({'first_set_size': 1}), isTrue);
    expect(
      onboardingPaywallUnfinished(
          {'first_set_size': 1, 'quiz_generated_count': 1}),
      isTrue,
    );
    expect(
      onboardingPaywallUnfinished(
          {'first_set_size': 1, 'quiz_generated_count': 2}),
      isFalse,
    );
  });
}
