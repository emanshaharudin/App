import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:games1/main.dart';
import 'package:games1/games/tic_tac_toe.dart';

void main() {
  testWidgets('Retro Games Hub lobby loads properly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const GamesHubApp());

    // Verify that Lobby Screen title is displayed.
    expect(find.text('Retro Games Hub'), findsOneWidget);

    // Verify that three games cards are present.
    expect(find.text('Tic-Tac-Toe'), findsOneWidget);
    expect(find.text('Snake Game'), findsOneWidget);
    expect(find.text('Memory Match'), findsOneWidget);
  });

  testWidgets('Tic-Tac-Toe game can be opened and played', (WidgetTester tester) async {
    await tester.pumpWidget(const GamesHubApp());

    // Tap on the Tic-Tac-Toe game card
    await tester.tap(find.text('Tic-Tac-Toe'));
    await tester.pumpAndSettle();

    // Verify Tic-Tac-Toe game is loaded and Player X's Turn is shown
    expect(find.text("Player X's Turn"), findsOneWidget);

    // Tap a grid cell to place 'X'
    final cellFinder = find.descendant(
      of: find.byType(GridView),
      matching: find.byType(GestureDetector),
    );

    // Let's tap the first cell
    await tester.tap(cellFinder.at(0));
    await tester.pumpAndSettle();

    // Player X's turn should have placed 'X'
    expect(find.text('X'), findsOneWidget);

    // AI scheduled move Timer needs to run and complete
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
  });
}
