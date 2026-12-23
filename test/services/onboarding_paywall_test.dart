import 'package:flutter_test/flutter_test.dart';
import 'package:thai_memo/services/onboarding_paywall.dart';

void main() {
  test('初回のペイウォールを引き継ぐのは、まだ見ていない人だけ', () {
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
      isTrue,
    );
    expect(
      onboardingPaywallUnfinished(
          {'first_set_size': 1, 'quiz_generated_count': 3}),
      isFalse,
    );
    // 1セット目のあとに見た人には、端末を替えても出し直さない。
    expect(
      onboardingPaywallUnfinished({
        'first_set_size': 1,
        'quiz_generated_count': 1,
        'onboarding': {'paywall_open': DateTime(2026, 12, 24)},
      }),
      isFalse,
    );
  });

  test('1セット目で見送るのは、上限シートを見た100語超の人だけ', () {
    bool defers(bool isFirstSet, int testedVocab) => defersOnboardingPaywall(
        isFirstSet: isFirstSet, testedVocab: testedVocab);
    expect(defers(true, 0), isFalse);
    expect(defers(true, 100), isFalse);
    expect(defers(true, 101), isTrue);
    expect(defers(false, 101), isFalse);
  });
}
