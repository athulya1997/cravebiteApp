/// Payment transaction record stored for auditing and invoices.
class PaymentRecordModel {
  final String id;
  final String orderId;
  final String userId;
  final String method; // Razorpay, Stripe, UPI, Card, COD
  final String transactionId;
  final double amount;
  final String status; // Success, Pending, Failed
  final DateTime createdAt;

  const PaymentRecordModel({
    required this.id,
    required this.orderId,
    required this.userId,
    required this.method,
    required this.transactionId,
    required this.amount,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'orderId': orderId,
        'userId': userId,
        'method': method,
        'transactionId': transactionId,
        'amount': amount,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
      };

  factory PaymentRecordModel.fromJson(Map<String, dynamic> json) => PaymentRecordModel(
        id: json['id']?.toString() ?? '',
        orderId: json['orderId']?.toString() ?? '',
        userId: json['userId']?.toString() ?? '',
        method: json['method']?.toString() ?? 'UPI',
        transactionId: json['transactionId']?.toString() ?? '',
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        status: json['status']?.toString() ?? 'Success',
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      );
}
