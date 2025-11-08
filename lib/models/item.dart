import 'package:cloud_firestore/cloud_firestore.dart';

class Item {
  final String? id;
  final String name;
  final int quantity;
  final double price;
  final String category;
  final DateTime createdAt;

  Item({
    this.id,
    required this.name,
    required this.quantity,
    required this.price,
    required this.category,
    required this.createdAt,
  });

  /// Convert an Item object into a Firestore-compatible map
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
      'price': price,
      'category': category,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Create an Item object from Firestore data
  factory Item.fromMap(String id, Map<String, dynamic> map) {
    return Item(
      id: id,
      name: map['name'] ?? '',
      quantity: (map['quantity'] ?? 0) is int
          ? map['quantity']
          : int.tryParse(map['quantity'].toString()) ?? 0,
      price: (map['price'] ?? 0).toDouble(),
      category: map['category'] ?? '',
      createdAt: (map['createdAt'] is Timestamp)
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.tryParse(map['createdAt'].toString()) ??
              DateTime.now(),
    );
  }

  /// Create an Item from a Firestore DocumentSnapshot
  factory Item.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Item.fromMap(doc.id, data);
  }

  /// Convert to JSON (useful for exporting or debugging)
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'quantity': quantity,
        'price': price,
        'category': category,
        'createdAt': createdAt.toIso8601String(),
      };

  /// Copy the item with modified fields
  Item copyWith({
    String? id,
    String? name,
    int? quantity,
    double? price,
    String? category,
    DateTime? createdAt,
  }) {
    return Item(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'Item(id: $id, name: $name, quantity: $quantity, price: $price, category: $category, createdAt: $createdAt)';
  }
}
