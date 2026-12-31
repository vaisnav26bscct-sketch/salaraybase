import 'package:flutter_test/flutter_test.dart';
import 'package:salarybase/app.dart';

void main() {
  testWidgets('Welcome screen displays logo, tagline, and actions',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SalaryBaseApp());

    expect(find.text('SalaryBase'), findsOneWidget);
    expect(
      find.text('Know your worth, negotiate with confidence'),
      findsOneWidget,
    );
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
