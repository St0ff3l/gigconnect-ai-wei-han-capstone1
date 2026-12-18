import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gigconnect/features/onboarding/account_type/account_type_cubit.dart';

import 'support/pump_app.dart';

void main() {
  group('AccountTypeCubit', () {
    test('starts with student selected, as in the design', () {
      expect(AccountTypeCubit().state, AccountType.student);
    });

    blocTest<AccountTypeCubit, AccountType>(
      'emits poster when poster is selected',
      build: AccountTypeCubit.new,
      act: (cubit) => cubit.select(AccountType.poster),
      expect: () => [AccountType.poster],
    );
  });

  testWidgets('welcome → account type → poster sign-up', (tester) async {
    await pumpApp(tester);
    expect(find.text('Gigs that fit your week.'), findsOneWidget);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Job poster'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Business name (optional)'), findsOneWidget);
  });

  testWidgets('need help opens and closes the help sheet', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Need help?'));
    await tester.pumpAndSettle();
    expect(find.text('Got it'), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.text('Got it'), findsNothing);
  });
}
