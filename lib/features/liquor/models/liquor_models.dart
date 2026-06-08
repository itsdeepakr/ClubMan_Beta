import 'package:cloud_firestore/cloud_firestore.dart';

/// A single liquor product item stored in the [liquor_items] collection.
class LiquorItemModel {
  final String id;
  final String name;
  final String category;   // e.g., Whisky, Beer, Wine, Rum
  final String brand;
  final double mrpPrice;
  final double clubPrice;  // Club-discounted selling price
  final int currentStock;
  final int openingStock;  // Set at start of each day
  final int wastage;
  final String unit;       // Bottle, Can, etc.
  final String? imageUrl;
  final bool isAvailable;

  const LiquorItemModel({
    required this.id,
    required this.name,
    required this.category,
    required this.brand,
    required this.mrpPrice,
    required this.clubPrice,
    required this.currentStock,
    this.openingStock = 0,
    this.wastage = 0,
    this.unit = 'Bottle',
    this.imageUrl,
    this.isAvailable = true,
  });

  factory LiquorItemModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LiquorItemModel(
      id: doc.id,
      name: data['name'] as String? ?? '',
      category: data['category'] as String? ?? '',
      brand: data['brand'] as String? ?? '',
      mrpPrice: (data['mrpPrice'] as num?)?.toDouble() ?? 0.0,
      clubPrice: (data['clubPrice'] as num?)?.toDouble() ?? 0.0,
      currentStock: (data['currentStock'] as num?)?.toInt() ?? 0,
      openingStock: (data['openingStock'] as num?)?.toInt() ?? 0,
      wastage: (data['wastage'] as num?)?.toInt() ?? 0,
      unit: data['unit'] as String? ?? 'Bottle',
      imageUrl: data['imageUrl'] as String?,
      isAvailable: data['isAvailable'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'category': category,
        'brand': brand,
        'mrpPrice': mrpPrice,
        'clubPrice': clubPrice,
        'currentStock': currentStock,
        'openingStock': openingStock,
        'wastage': wastage,
        'unit': unit,
        if (imageUrl != null) 'imageUrl': imageUrl,
        'isAvailable': isAvailable,
      };

  /// Items sold today = opening – current – wastage
  int get dailyConsumption =>
      (openingStock - currentStock - wastage).clamp(0, openingStock);

  double get discountPercent =>
      mrpPrice > 0 ? ((mrpPrice - clubPrice) / mrpPrice * 100) : 0;
}

/// A single liquor sales order (kitchen-style KMS workflow).
class LiquorOrderModel {
  final String id;
  final String memberId;
  final String memberName;
  final String tableOrRoom;
  final List<LiquorOrderItem> items;
  final double totalAmount;
  final double discountApplied;
  final String status;     // Pending | Preparing | Dispatched | Cancelled
  final DateTime createdAt;
  final DateTime? fulfilledAt;
  final String? notes;

  const LiquorOrderModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.tableOrRoom,
    required this.items,
    required this.totalAmount,
    this.discountApplied = 0.0,
    required this.status,
    required this.createdAt,
    this.fulfilledAt,
    this.notes,
  });

  factory LiquorOrderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final rawItems = data['items'] as List<dynamic>? ?? [];
    return LiquorOrderModel(
      id: doc.id,
      memberId: data['memberId'] as String? ?? '',
      memberName: data['memberName'] as String? ?? '',
      tableOrRoom: data['tableOrRoom'] as String? ?? '',
      items: rawItems
          .map((e) => LiquorOrderItem.fromMap(e as Map<String, dynamic>))
          .toList(),
      totalAmount: (data['totalAmount'] as num?)?.toDouble() ?? 0.0,
      discountApplied: (data['discountApplied'] as num?)?.toDouble() ?? 0.0,
      status: data['status'] as String? ?? 'Pending',
      createdAt:
          (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      fulfilledAt: (data['fulfilledAt'] as Timestamp?)?.toDate(),
      notes: data['notes'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'memberId': memberId,
        'memberName': memberName,
        'tableOrRoom': tableOrRoom,
        'items': items.map((i) => i.toMap()).toList(),
        'totalAmount': totalAmount,
        'discountApplied': discountApplied,
        'status': status,
        'createdAt': Timestamp.fromDate(createdAt),
        if (fulfilledAt != null)
          'fulfilledAt': Timestamp.fromDate(fulfilledAt!),
        if (notes != null) 'notes': notes,
      };
}

class LiquorOrderItem {
  final String itemId;
  final String itemName;
  final int quantity;
  final double unitPrice;
  final double mrp;

  const LiquorOrderItem({
    required this.itemId,
    required this.itemName,
    required this.quantity,
    required this.unitPrice,
    required this.mrp,
  });

  factory LiquorOrderItem.fromMap(Map<String, dynamic> m) => LiquorOrderItem(
        itemId: m['itemId'] as String? ?? '',
        itemName: m['itemName'] as String? ?? '',
        quantity: (m['quantity'] as num?)?.toInt() ?? 1,
        unitPrice: (m['unitPrice'] as num?)?.toDouble() ?? 0.0,
        mrp: (m['mrp'] as num?)?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toMap() => {
        'itemId': itemId,
        'itemName': itemName,
        'quantity': quantity,
        'unitPrice': unitPrice,
        'mrp': mrp,
      };

  double get lineTotal => quantity * unitPrice;
}
