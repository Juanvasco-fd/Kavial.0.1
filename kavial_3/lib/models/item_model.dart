class Item {
  final int id;
  final String name;
  final String? description;
  final double price;

  Item({
    required this.id,
    required this.name,
    this.description,
    required this.price,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      price:
          (json['price'] is int
              ? (json['price'] as int).toDouble()
              : json['price'] as double),
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'description': description, 'price': price};
  }

  Item copyWith({int? id, String? name, String? description, double? price}) {
    return Item(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
    );
  }

  @override
  String toString() {
    return 'Item(id: $id, name: $name, price: $price)';
  }
}
