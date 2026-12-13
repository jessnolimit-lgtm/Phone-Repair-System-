import 'model_values.dart';

class RepairJob {
  const RepairJob({
    this.id,
    required this.customerId,
    this.quotationId,
    this.paymentId,
    required this.deviceBrand,
    required this.deviceModel,
    this.imei,
    required this.problemDescription,
    this.diagnosis,
    required this.status,
    this.estimatedCost = 0,
    this.finalCost = 0,
    this.laborCost = 0,
    this.quotationTotal = 0,
    this.paymentAmount = 0,
    this.outstandingBalance = 0,
    this.technician,
    required this.receivedAt,
    this.repairStartedAt,
    this.repairCompletedAt,
    this.releasedAt,
    this.expectedCompletion,
    this.completedAt,
    this.notes,
  });

  final int? id;
  final int customerId;
  final int? quotationId;
  final int? paymentId;
  final String deviceBrand;
  final String deviceModel;
  final String? imei;
  final String problemDescription;
  final String? diagnosis;
  final String status;
  final double estimatedCost;
  final double finalCost;
  final double laborCost;
  final double quotationTotal;
  final double paymentAmount;
  final double outstandingBalance;
  final String? technician;
  final DateTime receivedAt;
  final DateTime? repairStartedAt;
  final DateTime? repairCompletedAt;
  final DateTime? releasedAt;
  final DateTime? expectedCompletion;
  final DateTime? completedAt;
  final String? notes;

  factory RepairJob.fromMap(Map<String, dynamic> map) => RepairJob(
    id: map['id'] == null ? null : intFromMap(map['id']),
    customerId: intFromMap(map['customer_id']),
    quotationId: map['quotation_id'] == null ? null : intFromMap(map['quotation_id']),
    paymentId: map['payment_id'] == null ? null : intFromMap(map['payment_id']),
    deviceBrand: map['device_brand']?.toString() ?? '',
    deviceModel: map['device_model']?.toString() ?? '',
    imei: nullableStringFromMap(map['imei']),
    problemDescription: map['problem_description']?.toString() ?? '',
    diagnosis: nullableStringFromMap(map['diagnosis']),
    status: map['status']?.toString() ?? 'Received',
    estimatedCost: doubleFromMap(map['estimated_cost']),
    finalCost: doubleFromMap(map['final_cost']),
    laborCost: doubleFromMap(map['labor_cost']),
    quotationTotal: doubleFromMap(map['quotation_total']),
    paymentAmount: doubleFromMap(map['payment_amount']),
    outstandingBalance: doubleFromMap(map['outstanding_balance']),
    technician: nullableStringFromMap(map['technician']),
    receivedAt: dateTimeFromMap(map['received_at']),
    repairStartedAt: map['repair_started_at'] == null ? null : dateTimeFromMap(map['repair_started_at']),
    repairCompletedAt: map['repair_completed_at'] == null ? null : dateTimeFromMap(map['repair_completed_at']),
    releasedAt: map['released_at'] == null ? null : dateTimeFromMap(map['released_at']),
    expectedCompletion: map['expected_completion'] == null ? null : dateTimeFromMap(map['expected_completion']),
    completedAt: map['completed_at'] == null ? null : dateTimeFromMap(map['completed_at']),
    notes: nullableStringFromMap(map['notes']),
  );

  Map<String, dynamic> toMap() => {
    'id': id, 'customer_id': customerId, 'quotation_id': quotationId,
    'payment_id': paymentId, 'device_brand': deviceBrand,
    'device_model': deviceModel, 'imei': imei,
    'problem_description': problemDescription, 'diagnosis': diagnosis,
    'status': status, 'estimated_cost': estimatedCost, 'final_cost': finalCost,
    'labor_cost': laborCost, 'quotation_total': quotationTotal,
    'payment_amount': paymentAmount, 'outstanding_balance': outstandingBalance,
    'technician': technician, 'received_at': receivedAt.toIso8601String(),
    'repair_started_at': repairStartedAt?.toIso8601String(),
    'repair_completed_at': repairCompletedAt?.toIso8601String(),
    'released_at': releasedAt?.toIso8601String(),
    'expected_completion': expectedCompletion?.toIso8601String(),
    'completed_at': completedAt?.toIso8601String(), 'notes': notes,
  };
}
