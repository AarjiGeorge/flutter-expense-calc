class TransactionModel {
  final int? id;
  final String title;
  final double amount;
  final String type; // 'debit' or 'credit'
  final String category;
  final DateTime date;
  final String? description;
  final String? originalMessage;
  final bool isManual; // true if manually entered, false if from SMS

  TransactionModel({
    this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.description,
    this.originalMessage,
    this.isManual = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'type': type,
      'category': category,
      'date': date.toIso8601String(),
      'description': description,
      'originalMessage': originalMessage,
      'isManual': isManual ? 1 : 0,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'],
      title: map['title'],
      amount: map['amount'],
      type: map['type'],
      category: map['category'],
      date: DateTime.parse(map['date']),
      description: map['description'],
      originalMessage: map['originalMessage'],
      isManual: map['isManual'] == 1,
    );
  }

  TransactionModel copyWith({
    int? id,
    String? title,
    double? amount,
    String? type,
    String? category,
    DateTime? date,
    String? description,
    String? originalMessage,
    bool? isManual,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      date: date ?? this.date,
      description: description ?? this.description,
      originalMessage: originalMessage ?? this.originalMessage,
      isManual: isManual ?? this.isManual,
    );
  }
}
