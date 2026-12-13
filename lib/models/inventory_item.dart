import 'model_values.dart';

class InventoryItem {
  const InventoryItem({
    this.id,
    required this.partName,
    this.category,
    this.compatibleDevice,
    required this.quantity,
    required this.reorderLevel,
    required this.costPrice,
    required this.sellingPrice,
    this.supplier,
    required this.createdAt,
  });

  final int? id;
  final String partName;
  final String? category;
  final String? compatibleDevice;
  final int quantity;
  final int reorderLevel;
  final double costPrice;
  final double sellingPrice;
  final String? supplier;
  final DateTime createdAt;

  factory InventoryItem.fromMap(Map<String, dynamic> map) => InventoryItem(
    id: map['id'] == null ? null : intFromMap(map['id']),
    partName: map['part_name']?.toString() ?? '',
    category: nullableStringFromMap(map['category']),
    compatibleDevice: nullableStringFromMap(map['compatible_device']),
    quantity: intFromMap(map['quantity']),
    reorderLevel: intFromMap(map['reorder_level'], 1),
    costPrice: doubleFromMap(map['cost_price']),
    sellingPrice: doubleFromMap(map['selling_price']),
    supplier: nullableStringFromMap(map['supplier']),
    createdAt: dateTimeFromMap(map['created_at']),
  );

  Map<String, dynamic> toMap() => {
    'id': id, 'part_name': partName, 'category': category,
    'compatible_device': compatibleDevice, 'quantity': quantity,
    'reorder_level': reorderLevel, 'cost_price': costPrice,
    'selling_price': sellingPrice, 'supplier': supplier,
    'created_at': createdAt.toIso8601String(),
  };
}
