import 'model_values.dart';

class Payment {
  const Payment({
    this.id,
    this.quotationId,
    this.repairId,
    required this.customerName,
    required this.amount,
    required this.paymentMethod,
    required this.status,
    this.referenceNumber,
    required this.createdAt,
  });

  final int? id;
  final int? quotationId;
  final int? repairId;
  final String customerName;
  final double amount;
  final String paymentMethod;
  final String status;
  final String? referenceNumber;
  final DateTime createdAt;

  factory Payment.fromMap(Map<String, dynamic> map) => Payment(
    id: map['id'] == null ? null : intFromMap(map['id']),
    quotationId: map['quotation_id'] == null ? null : intFromMap(map['quotation_id']),
    repairId: map['repair_id'] == null ? null : intFromMap(map['repair_id']),
    customerName: map['customer_name']?.toString() ?? '',
    amount: doubleFromMap(map['amount']),
    paymentMethod: map['payment_method']?.toString() ?? '',
    status: map['status']?.toString() ?? 'Not Paid',
    referenceNumber: nullableStringFromMap(map['reference_number']),
    createdAt: dateTimeFromMap(map['created_at']),
  );

  Map<String, dynamic> toMap() => {
    'id': id, 'quotation_id': quotationId, 'repair_id': repairId,
    'customer_name': customerName, 'amount': amount,
    'payment_method': paymentMethod, 'status': status,
    'reference_number': referenceNumber, 'created_at': createdAt.toIso8601String(),
  };
}
