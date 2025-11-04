class Sale {
  final String productId;
  final String productName;
  final int quantity;
  final double price;
  final double total;
  final String? notes;

  Sale({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    required this.total,
    this.notes,
  });

  factory Sale.fromJson(Map<String, dynamic> json) {
    return Sale(
      productId: json['productId'],
      productName: json['productName'],
      quantity: json['quantity'],
      price: json['price'].toDouble(),
      total: json['total'].toDouble(),
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'price': price,
      'total': total,
      'notes': notes,
    };
  }
}
