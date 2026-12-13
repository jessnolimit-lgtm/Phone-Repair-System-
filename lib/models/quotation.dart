import 'model_values.dart';

class Quotation {
  const Quotation({
    this.id,
    required this.customerName,
    required this.device,
    this.problem,
    required this.partsCost,
    required this.laborCost,
    required this.total,
    required this.status,
    required this.createdAt,
  });

  final int? id;
  final String customerName;
  final String device;
  final String? problem;
  final double partsCost;
  final double laborCost;
  final double total;
  final String status;
  final DateTime createdAt;

  factory Quotation.fromMap(Map<String, dynamic> map) => Quotation(
    id: map['id'] == null ? null : intFromMap(map['id']),
    customerName: map['customer_name']?.toString() ?? '',
    device: map['device']?.toString() ?? '',
    problem: nullableStringFromMap(map['problem']),
    partsCost: doubleFromMap(map['parts_cost']),
    laborCost: doubleFromMap(map['labor_cost']),
    total: doubleFromMap(map['total']),
    status: map['status']?.toString() ?? 'Draft',
    createdAt: dateTimeFromMap(map['created_at']),
  );

  Map<String, dynamic> toMap() => {
    'id': id, 'customer_name': customerName, 'device': device,
    'problem': problem, 'parts_cost': partsCost, 'labor_cost': laborCost,
    'total': total, 'status': status, 'created_at': createdAt.toIso8601String(),
  };
}
