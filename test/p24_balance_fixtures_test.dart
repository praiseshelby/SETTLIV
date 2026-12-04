import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:settliv/data/engine/balance_engine.dart';
import 'package:settliv/data/engine/split_calculator.dart';
import 'package:settliv/data/models/expense.dart';

void main() {
  test('Generates >= 10 BalanceEngine equal-split fixtures for landing/test/sim.test.mjs',
      () {
    const engine = BalanceEngine();
    final scenarios = <Map<String, dynamic>>[
      {
        'name': '2 people, one pays even',
        'rows': [
          {'id': 'a', 'paidPaise': 10000},
          {'id': 'b', 'paidPaise': 0},
        ],
      },
      {
        'name': '3 people, remainder 1 paisa to payer',
        'rows': [
          {'id': 'a', 'paidPaise': 10000},
          {'id': 'b', 'paidPaise': 0},
          {'id': 'c', 'paidPaise': 0},
        ],
      },
      {
        'name': '3 people, both pay uneven',
        'rows': [
          {'id': 'a', 'paidPaise': 120000},
          {'id': 'b', 'paidPaise': 45000},
          {'id': 'c', 'paidPaise': 0},
        ],
      },
      {
        'name': '4 people, 2 pay with odd paise',
        'rows': [
          {'id': 'a', 'paidPaise': 10001},
          {'id': 'b', 'paidPaise': 5003},
          {'id': 'c', 'paidPaise': 0},
          {'id': 'd', 'paidPaise': 0},
        ],
      },
      {
        'name': '5 people, 3 payers',
        'rows': [
          {'id': 'a', 'paidPaise': 250000},
          {'id': 'b', 'paidPaise': 75000},
          {'id': 'c', 'paidPaise': 12500},
          {'id': 'd', 'paidPaise': 0},
          {'id': 'e', 'paidPaise': 0},
        ],
      },
      {
        'name': '6 people, single payer',
        'rows': [
          {'id': 'a', 'paidPaise': 0},
          {'id': 'b', 'paidPaise': 99999},
          {'id': 'c', 'paidPaise': 0},
          {'id': 'd', 'paidPaise': 0},
          {'id': 'e', 'paidPaise': 0},
          {'id': 'f', 'paidPaise': 0},
        ],
      },
      {
        'name': '3 people, all equal',
        'rows': [
          {'id': 'a', 'paidPaise': 30000},
          {'id': 'b', 'paidPaise': 30000},
          {'id': 'c', 'paidPaise': 30000},
        ],
      },
      {
        'name': '2 people, zero spend',
        'rows': [
          {'id': 'a', 'paidPaise': 0},
          {'id': 'b', 'paidPaise': 0},
        ],
      },
      {
        'name': '4 people, large lakh amounts',
        'rows': [
          {'id': 'a', 'paidPaise': 123456700},
          {'id': 'b', 'paidPaise': 4500000},
          {'id': 'c', 'paidPaise': 0},
          {'id': 'd', 'paidPaise': 1250000},
        ],
      },
      {
        'name': '6 people, 5 payers mixed',
        'rows': [
          {'id': 'a', 'paidPaise': 15432},
          {'id': 'b', 'paidPaise': 8765},
          {'id': 'c', 'paidPaise': 4321},
          {'id': 'd', 'paidPaise': 9999},
          {'id': 'e', 'paidPaise': 100},
          {'id': 'f', 'paidPaise': 0},
        ],
      },
      {
        'name': '3 people, tiny 1 paisa',
        'rows': [
          {'id': 'a', 'paidPaise': 1},
          {'id': 'b', 'paidPaise': 0},
          {'id': 'c', 'paidPaise': 0},
        ],
      },
      {
        'name': '4 people, 2 equal payers',
        'rows': [
          {'id': 'a', 'paidPaise': 50000},
          {'id': 'b', 'paidPaise': 50000},
          {'id': 'c', 'paidPaise': 0},
          {'id': 'd', 'paidPaise': 0},
        ],
      },
    ];

    final fixtures = <Map<String, dynamic>>[];

    for (var sIdx = 0; sIdx < scenarios.length; sIdx++) {
      final sc = scenarios[sIdx];
      final rows = (sc['rows'] as List).cast<Map<String, dynamic>>();
      final memberIds = rows.map((r) => r['id'] as String).toList();
      final expenses = <Expense>[];

      for (var i = 0; i < rows.length; i++) {
        final pid = rows[i]['id'] as String;
        final paid = rows[i]['paidPaise'] as int;
        if (paid <= 0) continue;
        final shares = SplitCalculator.splitEqual(
          totalPaise: paid,
          memberIds: memberIds,
          paidBy: pid,
        );
        expenses.add(
          Expense(
            id: 'exp_${sIdx}_$i',
            groupId: 'g1',
            title: 'Item $i',
            amount: paid,
            paidBy: pid,
            shares: shares,
            splitMode: SplitMode.equal,
            category: ExpenseCategory.other,
            date: DateTime(2026, 12, 1),
          ),
        );
      }

      final summary = engine.computeGroupSummary(
        groupId: 'g1',
        memberIds: memberIds,
        expenses: expenses,
        settlements: const [],
      );

      fixtures.add({
        'name': sc['name'],
        'rows': rows,
        'expected': {
          'totalPaise': summary.totalSpend,
          'netBalances': summary.netBalances,
          'debts': summary.debts
              .map((d) => {
                    'fromPersonId': d.fromPersonId,
                    'toPersonId': d.toPersonId,
                    'amount': d.amount,
                  })
              .toList(),
        },
      });
    }

    expect(fixtures.length, greaterThanOrEqualTo(10));
    final file = File('landing/test/balance_fixtures.json');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(fixtures));
  });
}
