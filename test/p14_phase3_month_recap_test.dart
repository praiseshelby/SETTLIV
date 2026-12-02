import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:settliv/core/theme/app_theme.dart';
import 'package:settliv/data/models/expense.dart';
import 'package:settliv/features/insights/presentation/widgets/month_recap_card.dart';

void main() {
  final now = DateTime(2026, 11, 29, 12, 0);

  Expense makeExp({
    required String id,
    required ExpenseCategory category,
    required int amount,
    required DateTime date,
  }) {
    return Expense(
      id: id,
      groupId: 'g1',
      title: category.label,
      category: category,
      amount: amount,
      date: date,
      paidBy: 'u1',
      splitMode: SplitMode.equal,
      shares: {'u1': amount},
    );
  }

  group('Prompt 14 Phase 3: Month in Review card', () {
    testWidgets('Renders narrative headline, peak day, top 3 bars, comparison, and footer', (tester) async {
      final expenses = [
        makeExp(
          id: 'e1',
          category: ExpenseCategory.rent,
          amount: 1800000, // ₹18,000
          date: DateTime(2026, 11, 27),
        ),
        makeExp(
          id: 'e2',
          category: ExpenseCategory.food,
          amount: 320000, // ₹3,200
          date: DateTime(2026, 11, 10),
        ),
        makeExp(
          id: 'e3',
          category: ExpenseCategory.travel,
          amount: 150000, // ₹1,500
          date: DateTime(2026, 11, 12),
        ),
        makeExp(
          id: 'e4',
          category: ExpenseCategory.bills,
          amount: 80000, // ₹800 (4th category, should not be in top 3)
          date: DateTime(2026, 11, 5),
        ),
        // Last month expense for comparison
        makeExp(
          id: 'e_prev',
          category: ExpenseCategory.rent,
          amount: 1800000,
          date: DateTime(2026, 10, 15),
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: MonthRecapCard(
                expenses: expenses,
                currentUserId: 'u1',
                now: now,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('MONTH IN REVIEW · NOV 2026'), findsOneWidget);
      expect(find.textContaining('27 Nov'), findsWidgets);
      expect(find.text('Rent'), findsOneWidget);
      expect(find.text('Food'), findsOneWidget);
      expect(find.text('Travel'), findsOneWidget);
      expect(find.text('Bills'), findsNothing);
      expect(find.textContaining('than last month'), findsOneWidget);
      expect(find.text("Based on expenses you've logged"), findsOneWidget);
    });

    testWidgets('Empty month renders tasteful empty state and omits comparison', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: Scaffold(
            body: MonthRecapCard(
              expenses: const [],
              currentUserId: 'u1',
              now: now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('MONTH IN REVIEW · NOV 2026'), findsOneWidget);
      expect(
        find.text('No personal spending logged for Nov 2026 yet.'),
        findsOneWidget,
      );
      expect(
        find.text('Daily rhythm will appear once you log an expense'),
        findsOneWidget,
      );
      expect(find.textContaining('than last month'), findsNothing);
    });

    testWidgets('Renders cleanly at 320px with textScale 1.3 and reduced motion', (tester) async {
      final expenses = [
        makeExp(
          id: 'e1',
          category: ExpenseCategory.food,
          amount: 245000,
          date: DateTime(2026, 11, 14),
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(1.3),
              disableAnimations: true,
            ),
            child: Scaffold(
              body: SingleChildScrollView(
                child: MonthRecapCard(
                  expenses: expenses,
                  currentUserId: 'u1',
                  now: now,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Food'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
