import 'package:flutter_test/flutter_test.dart';

import 'package:voluntain/app/app.dart';

void main() {
  testWidgets('Login and registration are separate pages', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const VoluntainApp());

    expect(find.text('Вход'), findsOneWidget);
    expect(find.text('Введите e-mail'), findsOneWidget);
    expect(find.text('Введите пароль'), findsOneWidget);
    expect(find.text('Регистрация'), findsOneWidget);
    expect(find.text('Введите имя'), findsNothing);

    await tester.tap(find.text('Регистрация'));
    await tester.pumpAndSettle();

    expect(find.text('Регистрация'), findsAtLeastNWidgets(1));
    expect(find.text('Введите имя'), findsOneWidget);
    expect(find.text('Введите телефон'), findsOneWidget);
    expect(find.text('Придумайте пароль'), findsOneWidget);
    expect(find.text('Уже есть аккаунт?'), findsOneWidget);
  });
}
