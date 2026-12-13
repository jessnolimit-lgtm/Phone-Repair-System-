import 'model_values.dart';

class Customer {
  final int? id;
  final String name;
  final String phone;
  final String? email;
  final String? address;
  final DateTime createdAt;

  const Customer({
    this.id,
    required this.name,
    required this.phone,
    this.email,
    this.address,
    required this.createdAt,
  });

  factory Customer.fromMap(Map<String, dynamic> map) => Customer(
    id: map['id'] == null ? null : intFromMap(map['id']),
    name: map['name']?.toString() ?? '',
    phone: map['phone']?.toString() ?? '',
    email: nullableStringFromMap(map['email']),
    address: nullableStringFromMap(map['address']),
    createdAt: dateTimeFromMap(map['created_at']),
  );

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
