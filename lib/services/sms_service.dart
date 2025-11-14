import 'package:telephony/telephony.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/transaction_model.dart';
import 'transaction_parser.dart';

class SmsService {
  final Telephony telephony = Telephony.instance;
  final TransactionParser parser = TransactionParser();

  Future<bool> requestPermissions() async {
    final status = await Permission.sms.request();
    return status.isGranted;
  }

  Future<bool> hasPermissions() async {
    final status = await Permission.sms.status;
    return status.isGranted;
  }

  Future<List<TransactionModel>> readTransactionMessages({int? daysBack}) async {
    if (!await hasPermissions()) {
      throw Exception('SMS permission not granted');
    }

    final DateTime cutoffDate = daysBack != null
        ? DateTime.now().subtract(Duration(days: daysBack))
        : DateTime.now().subtract(Duration(days: 90)); // Default 90 days

    List<SmsMessage> messages = await telephony.getInboxSms(
      columns: [SmsColumn.ADDRESS, SmsColumn.BODY, SmsColumn.DATE],
    );

    List<TransactionModel> transactions = [];

    for (var message in messages) {
      final messageDate = DateTime.fromMillisecondsSinceEpoch(message.date ?? 0);

      if (messageDate.isBefore(cutoffDate)) continue;

      // Check if the message is from a bank or payment service
      if (!_isBankMessage(message.address ?? '')) continue;

      // Parse the message
      final transaction = parser.parseMessage(message.body ?? '', messageDate);
      if (transaction != null) {
        transactions.add(transaction);
      }
    }

    return transactions;
  }

  bool _isBankMessage(String address) {
    // Common bank sender patterns (Indian and UAE banks)
    final bankPatterns = [
      'BANK',
      'PAYTM',
      'GPAY',
      'PHONEPE',
      'AMAZONPAY',
      'UPI',
      'VISA',
      'MASTERCARD',
      'CREDIT',
      'DEBIT',
      'ATM',
      // Indian Banks
      'HDFC',
      'ICICI',
      'SBI',
      'AXIS',
      'KOTAK',
      'PNB',
      'BOB',
      'CANARA',
      // UAE Banks
      'MASHREQ',
      'MASHREQBANK',
      'NBD',
      'EMIRATES',
      'ENBDBANK',
      'RAK',
      'RAKBANK',
      'RAKBK',
    ];

    final upperAddress = address.toUpperCase();
    return bankPatterns.any((pattern) => upperAddress.contains(pattern));
  }

  // Listen for new SMS messages in real-time
  void listenForNewMessages(Function(TransactionModel) onNewTransaction) {
    telephony.listenIncomingSms(
      onNewMessage: (SmsMessage message) {
        if (!_isBankMessage(message.address ?? '')) return;

        final transaction = parser.parseMessage(
          message.body ?? '',
          DateTime.fromMillisecondsSinceEpoch(message.date ?? 0),
        );

        if (transaction != null) {
          onNewTransaction(transaction);
        }
      },
      listenInBackground: false,
    );
  }
}
