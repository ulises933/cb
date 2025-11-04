enum RouteStatus { pending, inProgress, completed, cancelled }

enum VisitStatus { pending, inProgress, completed, cancelled, closed }

class Route {
  final String id;
  final DateTime date;
  final List<RouteClient> clients;
  final RouteStatus status;
  final DateTime? startTime;
  final DateTime? endTime;
  final String vendedorId;

  Route({
    required this.id,
    required this.date,
    required this.clients,
    required this.status,
    this.startTime,
    this.endTime,
    required this.vendedorId,
  });

  Route copyWith({
    String? id,
    DateTime? date,
    List<RouteClient>? clients,
    RouteStatus? status,
    DateTime? startTime,
    DateTime? endTime,
    String? vendedorId,
  }) {
    return Route(
      id: id ?? this.id,
      date: date ?? this.date,
      clients: clients ?? this.clients,
      status: status ?? this.status,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      vendedorId: vendedorId ?? this.vendedorId,
    );
  }

  factory Route.fromJson(Map<String, dynamic> json) {
    return Route(
      id: json['id'],
      date: DateTime.parse(json['date']),
      clients: (json['clients'] as List)
          .map((client) => RouteClient.fromJson(client))
          .toList(),
      status: RouteStatus.values.firstWhere(
        (e) => e.toString() == 'RouteStatus.${json['status']}',
      ),
      startTime:
          json['startTime'] != null ? DateTime.parse(json['startTime']) : null,
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      vendedorId: json['vendedorId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'clients': clients.map((client) => client.toJson()).toList(),
      'status': status.toString().split('.').last,
      'startTime': startTime?.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'vendedorId': vendedorId,
    };
  }
}

class RouteClient {
  final String clientId;
  final String clientName;
  final String businessName;
  final String address;
  final String phone;
  final int order;
  final String? estimatedTime; // HH:mm esperada
  final VisitStatus status;
  final String? arrivalTime;
  final String? departureTime;
  final String? notes;
  final String? photoUrl;
  final List<Sale> sales;
  final List<ReturnItem> returns;

  RouteClient({
    required this.clientId,
    required this.clientName,
    required this.businessName,
    required this.address,
    required this.phone,
    required this.order,
    this.estimatedTime,
    required this.status,
    this.arrivalTime,
    this.departureTime,
    this.notes,
    this.photoUrl,
    this.sales = const [],
    this.returns = const [],
  });

  RouteClient copyWith({
    String? clientId,
    String? clientName,
    String? businessName,
    String? address,
    String? phone,
    int? order,
    String? estimatedTime,
    VisitStatus? status,
    String? arrivalTime,
    String? departureTime,
    String? notes,
    String? photoUrl,
    List<Sale>? sales,
    List<ReturnItem>? returns,
  }) {
    return RouteClient(
      clientId: clientId ?? this.clientId,
      clientName: clientName ?? this.clientName,
      businessName: businessName ?? this.businessName,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      order: order ?? this.order,
      estimatedTime: estimatedTime ?? this.estimatedTime,
      status: status ?? this.status,
      arrivalTime: arrivalTime ?? this.arrivalTime,
      departureTime: departureTime ?? this.departureTime,
      notes: notes ?? this.notes,
      photoUrl: photoUrl ?? this.photoUrl,
      sales: sales ?? this.sales,
      returns: returns ?? this.returns,
    );
  }

  factory RouteClient.fromJson(Map<String, dynamic> json) {
    return RouteClient(
      clientId: json['clientId'],
      clientName: json['clientName'],
      businessName: json['businessName'],
      address: json['address'],
      phone: json['phone'],
      order: json['order'],
      estimatedTime: json['estimatedTime'],
      status: VisitStatus.values.firstWhere(
        (e) => e.toString() == 'VisitStatus.${json['status']}',
      ),
      arrivalTime: json['arrivalTime'],
      departureTime: json['departureTime'],
      notes: json['notes'],
      photoUrl: json['photoUrl'],
      sales: (json['sales'] as List?)
              ?.map((sale) => Sale.fromJson(sale))
              .toList() ??
          [],
      returns: (json['returns'] as List?)
              ?.map((r) => ReturnItem.fromJson(r))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'clientId': clientId,
      'clientName': clientName,
      'businessName': businessName,
      'address': address,
      'phone': phone,
      'order': order,
      'estimatedTime': estimatedTime,
      'status': status.toString().split('.').last,
      'arrivalTime': arrivalTime,
      'departureTime': departureTime,
      'notes': notes,
      'photoUrl': photoUrl,
      'sales': sales.map((sale) => sale.toJson()).toList(),
      'returns': returns.map((r) => r.toJson()).toList(),
    };
  }
}

class Sale {
  final String productId;
  final String productName;
  final int quantity;
  final double price;
  final double total;
  final String? notes;

  const Sale({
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

class ReturnItem {
  final String productId;
  final String productName;
  final int quantity;
  final String lot;
  final String? reason;
  final String? photoUrl;
  final DateTime timestamp;

  const ReturnItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.lot,
    this.reason,
    this.photoUrl,
    required this.timestamp,
  });

  factory ReturnItem.fromJson(Map<String, dynamic> json) {
    return ReturnItem(
      productId: json['productId'],
      productName: json['productName'],
      quantity: json['quantity'],
      lot: json['lot'],
      reason: json['reason'],
      photoUrl: json['photoUrl'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'lot': lot,
      'reason': reason,
      'photoUrl': photoUrl,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
