import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raven/features/common/ui/widgets/empty_list.dart';

void main() {
  testWidgets('empty state renders title, subtitle, icon, and action', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyStateWidget(
            title: 'Nothing here',
            subtitle: 'Try adding an item',
            icon: Icons.inbox,
            actionButtonText: 'Add',
            onAction: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Nothing here'), findsOneWidget);
    expect(find.text('Try adding an item'), findsOneWidget);
    expect(find.byIcon(Icons.inbox), findsOneWidget);
    await tester.tap(find.text('Add'));
    expect(tapped, isTrue);
  });
}
