class Client {
  final String id;
  final String name;
  final String businessName;
  final int? zoneId;
  final String street;
  final String colony;
  final String municipality;
  final String state;
  final String number;
  final String postalCode;
  final String phone;
  final double latitude;
  final double longitude;
  final String? notes;
  final bool isActive;

  Client({
    required this.id,
    required this.name,
    required this.businessName,
    this.zoneId,
    required this.street,
    required this.colony,
    required this.municipality,
    required this.state,
    required this.number,
    required this.postalCode,
    required this.phone,
    required this.latitude,
    required this.longitude,
    this.notes,
    required this.isActive,
  });

  // Getter para dirección completa
  String get address {
    return '$street $number, $colony, $municipality, $state, CP: $postalCode';
  }

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'],
      name: json['name'],
      businessName: json['businessName'],
      zoneId: json['zoneId'],
      street: json['street'],
      colony: json['colony'],
      municipality: json['municipality'],
      state: json['state'],
      number: json['number'],
      postalCode: json['postalCode'],
      phone: json['phone'],
      latitude: json['latitude'].toDouble(),
      longitude: json['longitude'].toDouble(),
      notes: json['notes'],
      isActive: json['isActive'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'businessName': businessName,
      'zoneId': zoneId,
      'street': street,
      'colony': colony,
      'municipality': municipality,
      'state': state,
      'number': number,
      'postalCode': postalCode,
      'phone': phone,
      'latitude': latitude,
      'longitude': longitude,
      'notes': notes,
      'isActive': isActive,
    };
  }
}
