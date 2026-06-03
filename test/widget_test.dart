import 'package:flutter_test/flutter_test.dart';
import 'package:campus_fair/main.dart';

void main() {
  testWidgets('App launches', (tester) async {
    await tester.pumpWidget(const CampusFairApp());
    await tester.pump();
  });
}
