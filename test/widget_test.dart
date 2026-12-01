import 'package:flutter_test/flutter_test.dart';
import 'package:login_firebase/main.dart';

void main() {
  testWidgets('App renders LoginScreen correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Selamat Datang'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
