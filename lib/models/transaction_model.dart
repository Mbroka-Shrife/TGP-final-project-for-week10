class TransactionModel {
  final int id;
  final String userName;
  final String type;
  final String amount;
  final String reference;
  final String balanceAfter;

  TransactionModel({
    required this.id,
    required this.userName,
    required this.type,
    required this.amount,
    required this.reference,
    required this.balanceAfter,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      userName: json['user']['name'], 
      type: json['type'],
      amount: json['amount'],
      reference: json['reference'],
      balanceAfter: json['balance_after'],
    );
  }
}