import 'package:flutter_test/flutter_test.dart';

import 'package:transparent_png_export_example/main.dart';

void main() {
  testWidgets('marketing preview smoke test', (tester) async {
    await tester.pumpWidget(const MarketingPreviewApp());

    expect(find.text('Marketing screenshot demo'), findsOneWidget);
    expect(find.text('1280'), findsOneWidget);

    await tester.tap(find.text('Simulate activity'));
    await tester.pump();

    expect(find.text('1317'), findsOneWidget);
  });
}
