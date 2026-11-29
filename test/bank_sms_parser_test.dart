import 'package:flutter_test/flutter_test.dart';
import 'package:settliv/data/models/expense.dart';
import 'package:settliv/features/add_expense/logic/bank_sms_parser.dart';

void main() {
  final fixedNow = DateTime(2026, 11, 29, 10, 0);

  group('BankSmsParser', () {
    test('1. Federal Bank FASTag SMS extracts amount, merchant, date+time, category, source and ignores balance/phone/plate/helpline', () {
      const sms =
          'Rs.160.00 paid for Vettichira Toll Plaza on 14-Nov-2026 01:00:47 for KL10AJ2490 via Federal Bank FASTag. Bal Rs.-94.75. Call 18002669520 for discrepancy. Always wear seat belt in front and rear seats while travelling. In case of emergency, kindly call NHAI Helpline 1033 -Federal Bank';
      final res = BankSmsParser.parse(sms, now: fixedNow);

      expect(res.amountPaise, 16000);
      expect(res.txnType, SmsTxnType.debit);
      expect(res.merchant, 'Vettichira Toll Plaza');
      expect(res.date, DateTime(2026, 11, 14, 1, 0, 47));
      expect(res.category, ExpenseCategory.travel);
      expect(res.source, 'Federal Bank FASTag');
      expect(res.hasAnyParsedField, isTrue);
    });

    test('2. HDFC Bank debit SMS', () {
      const sms =
          'Spent Rs.499.00 on HDFC Bank Card XX1234 at Swiggy on 10-Nov-2026. Avl Limit Rs.45000.00. Not you? Call 18002586161.';
      final res = BankSmsParser.parse(sms, now: fixedNow);

      expect(res.amountPaise, 49900);
      expect(res.txnType, SmsTxnType.debit);
      expect(res.merchant, 'Swiggy');
      expect(res.date, DateTime(2026, 11, 10));
      expect(res.category, ExpenseCategory.food);
      expect(res.source, 'HDFC Bank');
    });

    test('3. SBI debit SMS', () {
      const sms =
          'Dear UPI user A/C X1234 debited by Rs 320.00 on 05-11-2026 trf to Zomato Refno 630912345678 -SBI';
      final res = BankSmsParser.parse(sms, now: fixedNow);

      expect(res.amountPaise, 32000);
      expect(res.txnType, SmsTxnType.debit);
      expect(res.merchant, 'Zomato');
      expect(res.date, DateTime(2026, 11, 5));
      expect(res.category, ExpenseCategory.food);
      expect(res.source, 'SBI');
    });

    test('4. ICICI Bank debit SMS', () {
      const sms =
          'ICICI Bank Acct XX5678 debited for Rs 1250.00 on 14/11/26; Uber India credited. Info: UPI/123456789/Uber. Avl Bal INR 15400.00.';
      final res = BankSmsParser.parse(sms, now: fixedNow);

      expect(res.amountPaise, 125000);
      expect(res.txnType, SmsTxnType.debit);
      expect(res.date, DateTime(2026, 11, 14));
      expect(res.category, ExpenseCategory.travel);
      expect(res.source, 'ICICI Bank');
    });

    test('5. Axis Bank debit SMS', () {
      const sms =
          'INR 850.00 debited from Axis Bank A/c no. XX9012 on 14Nov26 at Blinkit. Avl Bal INR 9200.00.';
      final res = BankSmsParser.parse(sms, now: fixedNow);

      expect(res.amountPaise, 85000);
      expect(res.txnType, SmsTxnType.debit);
      expect(res.merchant, 'Blinkit');
      expect(res.date, DateTime(2026, 11, 14));
      expect(res.category, ExpenseCategory.groceries);
      expect(res.source, 'Axis Bank');
    });

    test('6. Kotak Bank debit SMS', () {
      const sms =
          'Sent Rs.649.00 from Kotak Bank AC X4321 to Airtel Postpaid on 12-Nov-2026. UPI Ref 123456789012.';
      final res = BankSmsParser.parse(sms, now: fixedNow);

      expect(res.amountPaise, 64900);
      expect(res.txnType, SmsTxnType.debit);
      expect(res.merchant, 'Airtel Postpaid');
      expect(res.category, ExpenseCategory.bills);
      expect(res.source, 'Kotak Bank');
    });

    test('7. UPI debit with VPA strips handle to readable Title Case name', () {
      const sms =
          'Paid Rs.240.00 to rahul.sharma@okicici on 18-Nov-2026 via UPI. Bal Rs.4500.00.';
      final res = BankSmsParser.parse(sms, now: fixedNow);

      expect(res.amountPaise, 24000);
      expect(res.txnType, SmsTxnType.debit);
      expect(res.merchant, 'Rahul Sharma');
    });

    test('8. Credit / refund SMS detects credit type', () {
      const sms =
          'Rs.599.00 credited to your HDFC Bank A/c XX1234 towards refund from Amazon on 19-Nov-2026.';
      final res = BankSmsParser.parse(sms, now: fixedNow);

      expect(res.amountPaise, 59900);
      expect(res.txnType, SmsTxnType.credit);
    });

    test('9. SMS with balance listed BEFORE the amount picks transaction amount, not balance', () {
      const sms =
          'Avl Bal Rs.25,000.00. Rs.780.00 debited for Ola Cabs on 20-Nov-2026.';
      final res = BankSmsParser.parse(sms, now: fixedNow);

      expect(res.amountPaise, 78000);
      expect(res.txnType, SmsTxnType.debit);
      expect(res.merchant, 'Ola Cabs');
      expect(res.category, ExpenseCategory.travel);
    });

    test('10. Amount with Indian commas Rs 1,23,456.50', () {
      const sms =
          'INR 1,23,456.50 paid to Nobroker Rent on 01-Nov-2026. Avl Bal INR 10,000.00.';
      final res = BankSmsParser.parse(sms, now: fixedNow);

      expect(res.amountPaise, 12345650);
      expect(res.txnType, SmsTxnType.debit);
      expect(res.merchant, 'Nobroker Rent');
      expect(res.category, ExpenseCategory.rent);
    });

    test('11. Rupee symbol without space ₹450.00', () {
      const sms = '₹450.00 spent at Starbucks Coffee on 22-Nov-2026.';
      final res = BankSmsParser.parse(sms, now: fixedNow);

      expect(res.amountPaise, 45000);
      expect(res.txnType, SmsTxnType.debit);
      expect(res.merchant, 'Starbucks Coffee');
      expect(res.category, ExpenseCategory.food);
    });

    test('12. Non-transaction OTP SMS returns no amount', () {
      const sms =
          '482910 is your OTP for transaction at Amazon. Valid for 10 minutes. Do not share with anyone.';
      final res = BankSmsParser.parse(sms, now: fixedNow);

      expect(res.amountPaise, isNull);
      expect(res.hasAnyParsedField, isFalse);
    });

    test('13. SMS containing only a phone number returns no amount', () {
      const sms = 'Please call 18002669520 or +91 9876543210 for assistance.';
      final res = BankSmsParser.parse(sms, now: fixedNow);

      expect(res.amountPaise, isNull);
      expect(res.hasAnyParsedField, isFalse);
    });

    test('14. Missing date falls back to today with low dateConfidence', () {
      const sms = 'Rs.199.00 paid for Netflix Subscription via UPI.';
      final res = BankSmsParser.parse(sms, now: fixedNow);

      expect(res.amountPaise, 19900);
      expect(res.date, fixedNow);
      expect(res.dateConfidence, SmsConfidence.low);
      expect(res.category, ExpenseCategory.fun);
    });
  });
}
