import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/onboarding/domain/onboarding_answers.dart';

import '../profile/fakes.dart';

void main() {
  test('MOB-P6-017 reads the six older codes as the four purposes', () {
    expect(OnboardingGoal.fromCodes(['habits', 'debt', 'budget', 'track']), [
      OnboardingGoal.track,
      OnboardingGoal.debt,
    ]);
    expect(OnboardingGoal.fromCodes(['habits', 'something new']), isEmpty);
  });

  test('the profile reads them in one place', () {
    expect(initial.purposes, isEmpty);
    expect(initial.withPurposes([OnboardingGoal.save]).purposes, [
      OnboardingGoal.save,
    ]);
  });
}
