import 'package:flutter_test/flutter_test.dart';
import 'package:sampah_cuan/main.dart';

void main() {
  testWidgets('SampahCuan app berhasil dibuka', (WidgetTester tester) async {
    await tester.pumpWidget(const SampahCuanApp());

    expect(find.text('SampahCuan'), findsOneWidget);
    expect(find.text('Masuk Sebagai'), findsOneWidget);
  });
}
