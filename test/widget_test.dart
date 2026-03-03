import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:expense_app/main.dart';

void main() {
  // ─── ExpenseListScreen ────────────────────────────────────────────────────

  group('ExpenseListScreen', () {
    testWidgets('shows app bar title', (WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseApp());
      expect(find.text('Expense Tracker'), findsOneWidget);
    });

    testWidgets('shows 3 dummy expenses on launch',
        (WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseApp());

      expect(find.text('Groceries'), findsOneWidget);
      expect(find.text('Electric Bill'), findsOneWidget);
      expect(find.text('Netflix Subscription'), findsOneWidget);
    });

    testWidgets('shows total amount banner', (WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseApp());

      // 5000 + 1200 + 390 = 6590
      expect(find.text('\₱6590.00'), findsOneWidget);
      expect(find.text('Total Expenses'), findsOneWidget);
    });

    testWidgets('FAB is visible', (WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseApp());
      expect(find.text('Add Expense'), findsOneWidget);
    });

    testWidgets('tapping FAB opens Add Expense screen',
        (WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseApp());

      await tester.tap(find.text('Add Expense'));
      await tester.pumpAndSettle();

      expect(find.text('Enter expense details'), findsOneWidget);
      expect(find.text('Save Expense'), findsOneWidget);
    });

    testWidgets('tapping an expense tile opens Edit screen',
        (WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseApp());

      await tester.tap(find.text('Groceries'));
      await tester.pumpAndSettle();

      expect(find.text('Edit Expense'), findsOneWidget);
      expect(find.text('Update your expense'), findsOneWidget);
    });

    testWidgets('edit screen prefills existing title and amount',
        (WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseApp());

      await tester.tap(find.text('Groceries'));
      await tester.pumpAndSettle();

      final fields =
          tester.widgetList<TextFormField>(find.byType(TextFormField)).toList();

      expect(fields[0].controller?.text, 'Groceries');
      expect(fields[1].controller?.text, '5000');
    });
  });

  // ─── AddEditExpenseScreen — Add mode ─────────────────────────────────────

  group('AddEditExpenseScreen (add mode)', () {
    Future<void> openAddScreen(WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseApp());
      await tester.tap(find.text('Add Expense'));
      await tester.pumpAndSettle();
    }

    testWidgets('title and amount fields are empty on open', (tester) async {
      await openAddScreen(tester);

      final fields =
          tester.widgetList<TextFormField>(find.byType(TextFormField)).toList();

      expect(fields[0].controller?.text, isEmpty);
      expect(fields[1].controller?.text, isEmpty);
    });

    testWidgets('Cancel returns to list screen without adding',
        (WidgetTester tester) async {
      await openAddScreen(tester);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.text('Expense Tracker'), findsOneWidget);
      expect(find.text('Groceries'), findsOneWidget);
      expect(find.text('Electric Bill'), findsOneWidget);
      expect(find.text('Netflix Subscription'), findsOneWidget);
    });

    testWidgets('Save with empty title shows validation error',
        (WidgetTester tester) async {
      await openAddScreen(tester);

      await tester.enterText(find.byType(TextFormField).last, '10');
      await tester.tap(find.text('Save Expense'));
      await tester.pump();

      expect(find.text('Title cannot be empty'), findsOneWidget);
    });

    testWidgets('Save with empty amount shows validation error',
        (WidgetTester tester) async {
      await openAddScreen(tester);

      await tester.enterText(find.byType(TextFormField).first, 'Coffee');
      await tester.tap(find.text('Save Expense'));
      await tester.pump();

      expect(find.text('Amount cannot be empty'), findsOneWidget);
    });

    testWidgets('Save with non-numeric amount shows validation error',
        (WidgetTester tester) async {
      await openAddScreen(tester);

      await tester.enterText(find.byType(TextFormField).first, 'Coffee');
      await tester.enterText(find.byType(TextFormField).last, 'abc');
      await tester.tap(find.text('Save Expense'));
      await tester.pump();

      expect(find.text('Please enter a valid number'), findsOneWidget);
    });

    testWidgets('Save with amount of 0 shows validation error',
        (WidgetTester tester) async {
      await openAddScreen(tester);

      await tester.enterText(find.byType(TextFormField).first, 'Coffee');
      await tester.enterText(find.byType(TextFormField).last, '0');
      await tester.tap(find.text('Save Expense'));
      await tester.pump();

      expect(find.text('Amount must be greater than 0'), findsOneWidget);
    });

    testWidgets('Save with valid data adds expense to list',
        (WidgetTester tester) async {
      await openAddScreen(tester);

      await tester.enterText(find.byType(TextFormField).first, 'Coffee');
      await tester.enterText(find.byType(TextFormField).last, '4');
      await tester.tap(find.text('Save Expense'));
      await tester.pumpAndSettle();

      expect(find.text('Expense Tracker'), findsOneWidget);
      expect(find.text('Coffee'), findsOneWidget);
    });

    testWidgets('total updates after adding a new expense',
        (WidgetTester tester) async {
      await openAddScreen(tester);

      await tester.enterText(find.byType(TextFormField).first, 'Coffee');
      await tester.enterText(find.byType(TextFormField).last, '4');
      await tester.tap(find.text('Save Expense'));
      await tester.pumpAndSettle();

      // 187.00 + 4.00 = 191.00
      expect(find.text('\₱4223.00'), findsOneWidget);
    });
  });

// ─── AddEditExpenseScreen — Edit mode ────────────────────────────────────

  group('AddEditExpenseScreen (edit mode)', () {
    testWidgets('shows app bar title', (WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseApp());
      expect(find.text('Expense Tracker'), findsOneWidget);
    });

    testWidgets('shows 5 dummy PH expenses on launch',
        (WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseApp());
      expect(find.text('Palengke (Groceries)'), findsOneWidget);
      expect(find.text('Meralco Bill'), findsOneWidget);
      expect(find.text('Globe Load'), findsOneWidget);
      expect(find.text('Jollibee'), findsOneWidget);
      expect(find.text('LRT/MRT Beep Card'), findsOneWidget);
    });

    testWidgets('shows total amount in peso', (WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseApp());
      // 850 + 2400 + 149 + 320 + 500 = 4219.00
      expect(find.text('₱4219.00'), findsOneWidget);
      expect(find.text('Total Expenses'), findsOneWidget);
    });

    testWidgets('FAB is visible', (WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseApp());
      expect(find.text('Add Expense'), findsOneWidget);
    });

    testWidgets('tapping FAB opens Add Expense screen',
        (WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseApp());
      await tester.tap(find.text('Add Expense'));
      await tester.pumpAndSettle();
      expect(find.text('Enter expense details'), findsOneWidget);
      expect(find.text('Save Expense'), findsOneWidget);
    });

    testWidgets('tapping an expense opens Edit screen',
        (WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseApp());
      await tester.tap(find.text('Palengke (Groceries)'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Expense'), findsOneWidget);
      expect(find.text('Update your expense'), findsOneWidget);
    });

    testWidgets('edit screen prefills existing title and amount',
        (WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseApp());
      await tester.tap(find.text('Palengke (Groceries)'));
      await tester.pumpAndSettle();
      final fields =
          tester.widgetList<TextFormField>(find.byType(TextFormField)).toList();
      expect(fields[0].controller?.text, 'Palengke (Groceries)');
      expect(fields[1].controller?.text, '850.00');
    });
  });

  group('AddEditExpenseScreen (add mode)', () {
    Future<void> openAddScreen(WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseApp());
      await tester.tap(find.text('Add Expense'));
      await tester.pumpAndSettle();
    }

    testWidgets('fields are empty on open', (tester) async {
      await openAddScreen(tester);
      final fields =
          tester.widgetList<TextFormField>(find.byType(TextFormField)).toList();
      expect(fields[0].controller?.text, isEmpty);
      expect(fields[1].controller?.text, isEmpty);
    });

    testWidgets('Cancel returns to list without adding',
        (WidgetTester tester) async {
      await openAddScreen(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Expense Tracker'), findsOneWidget);
      expect(find.text('Palengke (Groceries)'), findsOneWidget);
    });

    testWidgets('Save with empty title shows error',
        (WidgetTester tester) async {
      await openAddScreen(tester);
      await tester.enterText(find.byType(TextFormField).last, '100');
      await tester.tap(find.text('Save Expense'));
      await tester.pump();
      expect(find.text('Title cannot be empty'), findsOneWidget);
    });

    testWidgets('Save with empty amount shows error',
        (WidgetTester tester) async {
      await openAddScreen(tester);
      await tester.enterText(find.byType(TextFormField).first, 'Grab');
      await tester.tap(find.text('Save Expense'));
      await tester.pump();
      expect(find.text('Amount cannot be empty'), findsOneWidget);
    });

    testWidgets('Save with non-numeric amount shows error',
        (WidgetTester tester) async {
      await openAddScreen(tester);
      await tester.enterText(find.byType(TextFormField).first, 'Grab');
      await tester.enterText(find.byType(TextFormField).last, 'abc');
      await tester.tap(find.text('Save Expense'));
      await tester.pump();
      expect(find.text('Please enter a valid number'), findsOneWidget);
    });

    testWidgets('Save with amount 0 shows error', (WidgetTester tester) async {
      await openAddScreen(tester);
      await tester.enterText(find.byType(TextFormField).first, 'Grab');
      await tester.enterText(find.byType(TextFormField).last, '0');
      await tester.tap(find.text('Save Expense'));
      await tester.pump();
      expect(find.text('Amount must be greater than 0'), findsOneWidget);
    });

    testWidgets('Save with valid data adds expense to list',
        (WidgetTester tester) async {
      await openAddScreen(tester);
      await tester.enterText(find.byType(TextFormField).first, 'Grab Ride');
      await tester.enterText(find.byType(TextFormField).last, '150.00');
      await tester.tap(find.text('Save Expense'));
      await tester.pumpAndSettle();
      expect(find.text('Expense Tracker'), findsOneWidget);
      expect(find.text('Grab Ride'), findsOneWidget);
    });

    testWidgets('total updates after adding expense',
        (WidgetTester tester) async {
      await openAddScreen(tester);
      await tester.enterText(find.byType(TextFormField).first, 'Grab Ride');
      await tester.enterText(find.byType(TextFormField).last, '150.00');
      await tester.tap(find.text('Save Expense'));
      await tester.pumpAndSettle();
      // 4219.00 + 150.00 = 4369.00
      expect(find.text('₱4369.00'), findsOneWidget);
    });
  });

  group('AddEditExpenseScreen (edit mode)', () {
    Future<void> openEditPalengke(WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseApp());
      await tester.tap(find.text('Palengke (Groceries)'));
      await tester.pumpAndSettle();
    }

    testWidgets('Cancel does not change expense', (WidgetTester tester) async {
      await openEditPalengke(tester);
      await tester.enterText(find.byType(TextFormField).first, 'Changed');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Palengke (Groceries)'), findsOneWidget);
      expect(find.text('Changed'), findsNothing);
    });

    testWidgets('Save updated values reflects on list',
        (WidgetTester tester) async {
      await openEditPalengke(tester);
      await tester.enterText(find.byType(TextFormField).first, 'SM Groceries');
      await tester.enterText(find.byType(TextFormField).last, '1200.00');
      await tester.tap(find.text('Update Expense'));
      await tester.pumpAndSettle();
      expect(find.text('SM Groceries'), findsOneWidget);
      expect(find.text('Palengke (Groceries)'), findsNothing);
    });

    testWidgets('total updates after editing expense',
        (WidgetTester tester) async {
      await openEditPalengke(tester);
      await tester.enterText(find.byType(TextFormField).last, '1000.00');
      await tester.tap(find.text('Update Expense'));
      await tester.pumpAndSettle();
      // 1000 + 2400 + 149 + 320 + 500 = 4369.00
      expect(find.text('₱4369.00'), findsOneWidget);
    });
  });

// ─── Delete ───────────────────────────────────────────────────────────────

  group('Delete expense', () {
    Future<void> openEditGroceries(WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseApp());
      await tester.tap(find.text('Groceries'));
      await tester.pumpAndSettle();
    }

    testWidgets('Cancel from edit does not change the expense',
        (WidgetTester tester) async {
      await openEditGroceries(tester);

      await tester.enterText(find.byType(TextFormField).first, 'Changed Title');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.text('Groceries'), findsOneWidget);
      expect(find.text('Changed Title'), findsNothing);
    });

    testWidgets('Save updated values reflects on list screen',
        (WidgetTester tester) async {
      await openEditGroceries(tester);

      await tester.enterText(find.byType(TextFormField).first, 'Weekly Shop');
      await tester.enterText(find.byType(TextFormField).last, '75');
      await tester.tap(find.text('Update Expense'));
      await tester.pumpAndSettle();

      expect(find.text('Weekly Shop'), findsOneWidget);
      expect(find.text('Groceries'), findsNothing);
    });

    testWidgets('total updates after editing an expense',
        (WidgetTester tester) async {
      await openEditGroceries(tester);

      await tester.enterText(find.byType(TextFormField).last, '100');
      await tester.tap(find.text('Update Expense'));
      await tester.pumpAndSettle();

      // 100 + 120 + 15 = 235
      expect(find.text('\₱235'), findsOneWidget);
    });
  });

  // ─── Delete ───────────────────────────────────────────────────────────────

  group('Delete expense', () {
    testWidgets('deleting an expense removes it from the list',
        (WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseApp());

      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pumpAndSettle();

      expect(find.text('Groceries'), findsNothing);
    });

    testWidgets('undo restores deleted expense', (WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseApp());

      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pump(); // show snackbar; pumpAndSettle would dismiss it

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      expect(find.text('Groceries'), findsOneWidget);
    });
  });
}
