import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/route.dart' as app_route;
import '../models/client.dart';
import 'auth_service.dart';

class RouteService {
  static const String baseUrl =
      'https://tostadaslospericos.com.mx/api/index.php';
  static final List<Client> _clients = [
    Client(
      id: '1',
      name: 'Juan Pérez',
      businessName: 'Abarrotes Pérez',
      street: 'Av. Principal',
      colony: 'Centro',
      municipality: 'Cuauhtémoc',
      state: 'CDMX',
      number: '123',
      postalCode: '06000',
      phone: '555-0101',
      latitude: 19.4326,
      longitude: -99.1332,
      notes: 'Cliente regular, compra tostadas rojas',
      isActive: true,
    ),
    Client(
      id: '2',
      name: 'María García',
      businessName: 'Tienda García',
      street: 'Calle Secundaria',
      colony: 'Norte',
      municipality: 'Gustavo A. Madero',
      state: 'CDMX',
      number: '456',
      postalCode: '07000',
      phone: '555-0202',
      latitude: 19.4326,
      longitude: -99.1332,
      notes: 'Prefiere tostadas clásicas',
      isActive: true,
    ),
    Client(
      id: '3',
      name: 'Carlos López',
      businessName: 'Mini Super López',
      street: 'Blvd. Comercial',
      colony: 'Sur',
      municipality: 'Coyoacán',
      state: 'CDMX',
      number: '789',
      postalCode: '04000',
      phone: '555-0303',
      latitude: 19.4326,
      longitude: -99.1332,
      notes: 'Nuevo cliente',
      isActive: true,
    ),
    Client(
      id: '4',
      name: 'Ana Martínez',
      businessName: 'Abarrotes Martínez',
      street: 'Calle Comercial',
      colony: 'Este',
      municipality: 'Iztapalapa',
      state: 'CDMX',
      number: '321',
      postalCode: '09000',
      phone: '555-0404',
      latitude: 19.4326,
      longitude: -99.1332,
      notes: 'Cliente potencial',
      isActive: true,
    ),
  ];

  static final List<app_route.RouteClient> _aperturadorClients = [];
  static final Map<String, int?> _clientIdToZoneId = {};
  static final Map<String, int?> _clientIdToRutaId = {};
  static int? _currentVehiculoId;
  static app_route.Route? _currentRoute;

  // Métodos para vendedor
  static Future<void> loadTodayRouteFromApi() async {
    final user = AuthService.currentUser;
    if (user == null) return;
    // Usar ruta del día con orden/hora estimada
    final cacheBuster = DateTime.now().millisecondsSinceEpoch;
    final uri = Uri.parse(
        '$baseUrl?action=route.hoy&vendedor_id=${user.id}&_=$cacheBuster');
    
    final headers = {
      'Cache-Control': 'no-cache, no-store, must-revalidate',
      'Pragma': 'no-cache',
      'Expires': '0',
    };
    
    // Console log del request/response
    // ignore: avoid_print
    print('[route.clientes] GET ' + uri.toString());
    // ignore: avoid_print
    print('[route.clientes] Headers: $headers');
    
    final res = await http.get(uri, headers: headers);
    // ignore: avoid_print
    print('[route.clientes] status=' + res.statusCode.toString());
    // ignore: avoid_print
    print('[route.clientes] body=' + res.body);
    List<Map<String, dynamic>> apiRows = [];
    if (res.statusCode == 200) {
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      if (json['status'] == 'success') {
        final data = (json['data'] as List).cast<Map<String, dynamic>>();
        apiRows = data;
      }
    }

    final routeClients = apiRows.asMap().entries.map((entry) {
      final c = entry.value;
      final cid = (c['id'] ?? '').toString();
      final phone = (c['telefono'] ?? '').toString();
      final direccion = (c['direccion'] ?? '').toString();
      final order =
          int.tryParse((c['orden_visita'] ?? (entry.key + 1)).toString()) ??
              (entry.key + 1);
      final hora = (c['hora_estimada'] ?? '').toString();
      final horaShort =
          hora.isNotEmpty && hora.length >= 5 ? hora.substring(0, 5) : null;
      final zoneId =
          c['zona_id'] != null ? int.tryParse(c['zona_id'].toString()) : null;
      final rutaId =
          c['ruta_id'] != null ? int.tryParse(c['ruta_id'].toString()) : null;
      _clientIdToZoneId[cid] = zoneId;
      _clientIdToRutaId[cid] = rutaId;

      // Mapear estado desde estatus_ruta
      final estatusRutaRaw = c['estatus_ruta'];
      final estatusRuta = estatusRutaRaw == null
          ? ''
          : estatusRutaRaw.toString().toLowerCase().trim();
      app_route.VisitStatus initialStatus = app_route.VisitStatus.pending;
      // ignore: avoid_print
      print(
          '[DEBUG] Cliente ${cid}: estatus_ruta_raw = $estatusRutaRaw, mapeado = "$estatusRuta"');

      if (estatusRutaRaw != null) {
        switch (estatusRuta) {
          case 'en progreso':
            initialStatus = app_route.VisitStatus.inProgress;
            break;
          case 'completado':
            initialStatus = app_route.VisitStatus.completed;
            break;
          case 'cancelado':
            initialStatus = app_route.VisitStatus.cancelled;
            break;
          case 'cerrado':
            initialStatus = app_route.VisitStatus.closed;
            break;
          default:
            initialStatus = app_route.VisitStatus.pending;
        }
      }

      return app_route.RouteClient(
        clientId: cid,
        clientName: (c['nombre'] ?? '').toString(),
        businessName: (c['nombre'] ?? '').toString(),
        address: direccion,
        phone: phone,
        order: order,
        estimatedTime: horaShort,
        status: initialStatus,
      );
    }).toList();

    // El estado ya viene desde rutas_cliente.estatus_ruta, no necesitamos consultar historial

    _currentRoute = app_route.Route(
      id: 'route-${DateTime.now().toIso8601String()}',
      date: DateTime.now(),
      clients: routeClients,
      status: app_route.RouteStatus.pending,
      vendedorId: user.id,
    );
  }

  // Re-consulta periódica para refrescar ruta (nuevos clientes/orden)
  static Future<void> refreshRoutePeriodically(
      {Duration interval = const Duration(minutes: 5)}) async {
    while (true) {
      await Future.delayed(interval);
      try {
        await loadTodayRouteFromApi();
      } catch (_) {}
    }
  }

  static int? getZoneIdForClient(String clientId) {
    return _clientIdToZoneId[clientId];
  }

  static int? getRutaIdForClient(String clientId) {
    return _clientIdToRutaId[clientId];
  }

  static Client? getClientById(String id) {
    try {
      return _clients.firstWhere((client) => client.id == id);
    } catch (e) {
      return null;
    }
  }

  static app_route.Route getTodayRoute() {
    // Si no se cargó desde API, NO usar datos dummy; devolver una ruta vacía
    if (_currentRoute == null) {
      _currentRoute = app_route.Route(
        id: 'route-empty-${DateTime.now().toIso8601String()}',
        date: DateTime.now(),
        clients: const [],
        status: app_route.RouteStatus.pending,
        vendedorId: AuthService.currentUser?.id ?? 'vendedor',
      );
    }
    return _currentRoute!;
  }

  static void startRoute() {
    if (_currentRoute != null) {
      _currentRoute = _currentRoute!.copyWith(
        status: app_route.RouteStatus.inProgress,
        startTime: DateTime.now(),
      );
    }
    // Registrar en historial (best-effort)
    _sendHistorialSafe(
        accion: 'RUTA_INICIADA', descripcion: 'Ruta iniciada desde app');
  }

  static void completeRoute() {
    if (_currentRoute != null) {
      _currentRoute = _currentRoute!.copyWith(
        status: app_route.RouteStatus.completed,
        endTime: DateTime.now(),
      );
    }
    _sendHistorialSafe(
        accion: 'RUTA_COMPLETADA', descripcion: 'Ruta completada desde app');
  }

  static Future<void> updateClientVisit(
    String clientId,
    app_route.VisitStatus status, {
    DateTime? arrivalTime,
    DateTime? departureTime,
    String? notes,
    List<app_route.Sale>? sales,
    String? photoUrl,
    File? photoFile,
  }) async {
    if (_currentRoute != null) {
      final clientIndex = _currentRoute!.clients.indexWhere(
        (client) => client.clientId == clientId,
      );

      if (clientIndex != -1) {
        final updatedClient = _currentRoute!.clients[clientIndex].copyWith(
          status: status,
          arrivalTime: arrivalTime?.toString().substring(11, 16),
          departureTime: departureTime?.toString().substring(11, 16),
          notes: notes,
          sales: sales ?? _currentRoute!.clients[clientIndex].sales,
          photoUrl: photoUrl,
        );

        final updatedClients = List<app_route.RouteClient>.from(
          _currentRoute!.clients,
        );
        updatedClients[clientIndex] = updatedClient;

        _currentRoute = _currentRoute!.copyWith(clients: updatedClients);
      }
    }

    // Subir imagen si existe
    String? imagenUrl;
    if (photoFile != null) {
      try {
        print('📸 [UPDATE_VISIT] Subiendo imagen...');
        imagenUrl = await uploadImage(photoFile);
        print('📸 [UPDATE_VISIT] URL obtenida: $imagenUrl');
      } catch (e) {
        print('📸 [UPDATE_VISIT] Error subiendo imagen: $e');
      }
    }

    // Enviar historial según estado (best-effort)
    final accion = switch (status) {
      app_route.VisitStatus.inProgress => 'LLEGADA',
      app_route.VisitStatus.completed => 'VENTA',
      app_route.VisitStatus.cancelled => 'VISITA_CANCELADA',
      app_route.VisitStatus.closed => 'ESTABLECIMIENTO_CERRADO',
      app_route.VisitStatus.pending => null,
    };
    if (accion != null) {
      String? descripcion = notes;
      if (status == app_route.VisitStatus.completed &&
          sales != null &&
          sales.isNotEmpty) {
        final total = sales.fold<double>(0.0, (sum, s) => sum + s.total);
        descripcion = 'Venta completada. Total: ' + total.toStringAsFixed(2);
      }

      print('📝 [UPDATE_VISIT] Registrando en historial: $accion');
      await sendHistorialEvent(
        accion: accion,
        descripcion: descripcion,
        imagenUrl: imagenUrl,
        clienteId: int.tryParse(clientId),
        zonaId: getZoneIdForClient(clientId),
        rutaId: getRutaIdForClient(clientId),
        vehiculoId: _currentVehiculoId,
      );
      // Persistir estado de la ruta
      await saveRouteStatus(clientId: clientId, status: status, notes: notes);
    }
  }

  // Registrar devolución con foto y lote
  static void addReturnItem(
    String clientId, {
    required String productId,
    required String productName,
    required int quantity,
    required String lot,
    String? reason,
    String? photoUrl,
  }) {
    if (_currentRoute == null) return;

    final clientIndex = _currentRoute!.clients.indexWhere(
      (c) => c.clientId == clientId,
    );
    if (clientIndex == -1) return;

    final currentClient = _currentRoute!.clients[clientIndex];
    final newReturn = app_route.ReturnItem(
      productId: productId,
      productName: productName,
      quantity: quantity,
      lot: lot,
      reason: reason,
      photoUrl: photoUrl,
      timestamp: DateTime.now(),
    );

    final updatedReturns =
        List<app_route.ReturnItem>.from(currentClient.returns)..add(newReturn);

    final updatedClient = currentClient.copyWith(returns: updatedReturns);
    final updatedClients =
        List<app_route.RouteClient>.from(_currentRoute!.clients);
    updatedClients[clientIndex] = updatedClient;

    _currentRoute = _currentRoute!.copyWith(clients: updatedClients);

    _sendHistorialSafe(
      accion: 'DEVOLUCION',
      descripcion: 'Devuelto $quantity x $productName (lote $lot)'.trim(),
    );
  }

  // ------------ Integración API ------------
  static Future<List<Map<String, dynamic>>> fetchZonasAsignadas() async {
    final user = AuthService.currentUser;
    if (user == null) return [];
    final uri =
        Uri.parse('$baseUrl?action=zonas_asignadas&vendedor_id=${user.id}');
    
    final headers = {
      'Cache-Control': 'no-cache, no-store, must-revalidate',
      'Pragma': 'no-cache',
      'Expires': '0',
    };
    print('🗺️ [ZONAS] URL: $uri');
    print('🗺️ [ZONAS] Headers: $headers');
    
    final res = await http.get(uri, headers: headers);
    print('🗺️ [ZONAS] Status: ${res.statusCode}');
    
    if (res.statusCode != 200) return [];
    final json = jsonDecode(res.body) as Map<String, dynamic>;
    if (json['status'] != 'success') return [];
    final list = (json['data'] as List).cast<Map<String, dynamic>>();
    return list;
  }

  // Subir imagen y obtener URL
  static Future<String?> uploadImage(File imageFile) async {
    try {
      final uri = Uri.parse('$baseUrl?action=imagen.subir');
      final bytes = await imageFile.readAsBytes();
      final b64 = base64Encode(bytes);
      final ext =
          imageFile.path.toLowerCase().endsWith('.png') ? 'png' : 'jpeg';
      final dataUrl = 'data:image/$ext;base64,$b64';

      print('📸 [UPLOAD] Subiendo imagen a: $uri');
      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'imagen': dataUrl,
        }),
      );

      print('📸 [UPLOAD] Respuesta: ${res.statusCode} - ${res.body}');

      if (res.statusCode == 200) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        if (json['status'] == 'success') {
          print('📸 [UPLOAD] Imagen subida exitosamente: ${json['url']}');
          return json['url'] as String?;
        }
      }

      print(
          '📸 [UPLOAD] Error subiendo imagen: ${res.statusCode} - ${res.body}');
      return null;
    } catch (e) {
      print('📸 [UPLOAD] Excepción subiendo imagen: $e');
      return null;
    }
  }

  static Future<void> sendHistorialEvent({
    required String accion,
    String? descripcion,
    String? imagenBase64,
    String? imagenUrl,
    int? zonaId,
    int? clienteId,
    String? ventaId,
    double? latitud,
    double? longitud,
    int? rutaId,
    int? vehiculoId,
    String? observaciones,
    String? auxiliar,
  }) async {
    final user = AuthService.currentUser;
    if (user == null) return;
    final uri = Uri.parse('$baseUrl?action=historial.guardar');
    final body = {
      'vendedor_id': int.tryParse(user.id) ?? user.id,
      'accion': accion,
      if (descripcion != null) 'descripcion': descripcion,
      if (imagenBase64 != null) 'imagen_base64': imagenBase64,
      if (imagenUrl != null) 'imagen_path': imagenUrl,
      if (zonaId != null) 'zona_id': zonaId,
      if (clienteId != null) 'cliente_id': clienteId,
      if (ventaId != null) 'venta_id': ventaId,
      if (latitud != null) 'latitud': latitud,
      if (longitud != null) 'longitud': longitud,
      if (rutaId != null) 'ruta_id': rutaId,
      if (vehiculoId != null) 'vehiculo_id': vehiculoId,
      if (observaciones != null) 'observaciones': observaciones,
      if (auxiliar != null) 'auxiliar': auxiliar,
      'tipo_ruta': 'VENDEDOR',
    };

    // Log detallado del body
    print('📤 [HISTORIAL] Enviando a $uri');
    print('📤 [HISTORIAL] Body completo: ${jsonEncode(body)}');
    if (imagenUrl != null) {
      print('📤 [HISTORIAL] ✅ imagen_path incluido: $imagenUrl');
    } else {
      print('📤 [HISTORIAL] ⚠️ imagen_path NO incluido');
    }

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    print(
        '📤 [HISTORIAL] Respuesta: ${response.statusCode} - ${response.body}');
  }

  // Crear venta en API y registrar historial
  static Future<String?> createSale({
    required String clientId,
    required List<app_route.Sale> sales,
    String metodoPago = 'Efectivo',
    double? montoPagado,
    double? cambio,
  }) async {
    final user = AuthService.currentUser;
    if (user == null) return null;
    final uri = Uri.parse('$baseUrl?action=ventas.crear');
    final items = sales
        .map((s) => {
              'product_id': int.tryParse(s.productId) ?? s.productId,
              'quantity': s.quantity,
              'price': s.price,
            })
        .toList();
    final res = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'vendedor_id': int.tryParse(user.id) ?? user.id,
        'cliente_id': int.tryParse(clientId) ?? clientId,
        'metodo_pago': metodoPago,
        'items': items,
      }),
    );
    if (res.statusCode != 200) return null;
    final json = jsonDecode(res.body) as Map<String, dynamic>;
    if (json['status'] != 'success') return null;
    final ventaId = (json['venta_id'] ?? '').toString();
    // Registrar historial con detalle completo
    final total = sales.fold<double>(0.0, (sum, s) => sum + s.total);
    final detalle = {
      'metodo_pago': metodoPago,
      'total': total,
      'items': sales
          .map((s) => {
                'product_id': s.productId,
                'product_name': s.productName,
                'quantity': s.quantity,
                'price': s.price,
                'total': s.total,
              })
          .toList(),
    };

    // Agregar información de efectivo si aplica
    if (metodoPago == 'Efectivo' && montoPagado != null) {
      detalle['monto_pagado'] = montoPagado;
      if (cambio != null) {
        detalle['cambio'] = cambio;
      }
    }
    await sendHistorialEvent(
      accion: 'VENTA',
      descripcion: jsonEncode(detalle),
      clienteId: int.tryParse(clientId),
      ventaId: ventaId,
      zonaId: getZoneIdForClient(clientId),
      rutaId: getRutaIdForClient(clientId),
      vehiculoId: _currentVehiculoId,
    );
    return ventaId;
  }

  static Future<void> saveRouteStatus({
    required String clientId,
    required app_route.VisitStatus status,
    String? notes,
  }) async {
    final user = AuthService.currentUser;
    if (user == null) return;
    String estado = 'PENDIENTE';
    switch (status) {
      case app_route.VisitStatus.inProgress:
        estado = 'EN_CURSO';
        break;
      case app_route.VisitStatus.completed:
        estado = 'COMPLETADA';
        break;
      case app_route.VisitStatus.cancelled:
        estado = 'CANCELADA';
        break;
      case app_route.VisitStatus.closed:
        estado = 'CERRADA';
        break;
      case app_route.VisitStatus.pending:
        estado = 'PENDIENTE';
        break;
    }
    final uri = Uri.parse('$baseUrl?action=route.estado.guardar');
    final payload = {
      'vendedor_id': int.tryParse(user.id) ?? user.id,
      'cliente_id': int.tryParse(clientId) ?? clientId,
      'estado': estado,
      if (notes != null) 'observaciones': notes,
    };
    // ignore: avoid_print
    print('[saveRouteStatus] Enviando: $payload');
    final res = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    // ignore: avoid_print
    print('[saveRouteStatus] Respuesta: ${res.statusCode} - ${res.body}');
  }

  static Future<String?> createPedido({
    required String clientId,
    required int? zonaId,
    required List<app_route.Sale> items,
    String fechaEntregaISO = '',
  }) async {
    final user = AuthService.currentUser;
    if (user == null) return null;
    final uri = Uri.parse('$baseUrl?action=pedidos.crear');
    final payload = {
      'vendedor_id': int.tryParse(user.id) ?? user.id,
      'cliente_id': int.tryParse(clientId) ?? clientId,
      'zona_id': zonaId,
      'fecha_pedido': DateTime.now().toIso8601String().substring(0, 10),
      if (fechaEntregaISO.isNotEmpty)
        'fecha_entrega': fechaEntregaISO.substring(0, 10),
      'items': items
          .map((s) => {
                'product_id': int.tryParse(s.productId) ?? s.productId,
                'quantity': s.quantity,
              })
          .toList(),
    };
    final res = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    if (res.statusCode != 200) return null;
    final json = jsonDecode(res.body) as Map<String, dynamic>;
    if (json['status'] != 'success') return null;
    return (json['pedido_id'] ?? '').toString();
  }

  static void _sendHistorialSafe({
    required String accion,
    String? descripcion,
  }) {
    // No bloquear UI: fire-and-forget
    sendHistorialEvent(accion: accion, descripcion: descripcion);
  }

  // Métodos para aperturador
  static List<app_route.RouteClient> getAperturadorClients() {
    return _aperturadorClients;
  }

  static void registerNewClient(Client client) {
    final newRouteClient = app_route.RouteClient(
      clientId: client.id,
      clientName: client.name,
      businessName: client.businessName,
      address: client.address,
      phone: client.phone,
      order: _aperturadorClients.length + 1,
      status: app_route.VisitStatus.pending,
    );

    _aperturadorClients.add(newRouteClient);
    _clients.add(client);
  }

  static void updateAperturadorClientVisit(
    String clientId,
    app_route.VisitStatus status, {
    List<app_route.Sale>? sales,
    String? notes,
  }) {
    final clientIndex = _aperturadorClients.indexWhere(
      (client) => client.clientId == clientId,
    );

    if (clientIndex != -1) {
      final updatedClient = _aperturadorClients[clientIndex].copyWith(
        status: status,
        sales: sales ?? _aperturadorClients[clientIndex].sales,
        notes: notes,
      );

      _aperturadorClients[clientIndex] = updatedClient;
    }
  }

  // Método específico para completar venta del aperturador
  static void completeAperturadorSale(
    String clientId,
    List<app_route.Sale> sales,
  ) {
    final clientIndex = _aperturadorClients.indexWhere(
      (client) => client.clientId == clientId,
    );

    if (clientIndex != -1) {
      final updatedClient = _aperturadorClients[clientIndex].copyWith(
        status: app_route.VisitStatus.completed,
        sales: sales,
        notes: 'Venta completada por aperturador',
      );

      _aperturadorClients[clientIndex] = updatedClient;
    }
  }

  // Método para obtener estadísticas del aperturador
  static Map<String, dynamic> getAperturadorStats() {
    final totalClients = _aperturadorClients.length;
    final completedSales = _aperturadorClients
        .where((client) => client.status == app_route.VisitStatus.completed)
        .length;
    final totalRevenue = _aperturadorClients
        .expand((client) => client.sales)
        .fold(0.0, (sum, sale) => sum + sale.total);

    return {
      'totalClients': totalClients,
      'completedSales': completedSales,
      'totalRevenue': totalRevenue,
    };
  }

  static List<app_route.Sale> createSaleFromProducts(
    List<Map<String, dynamic>> products,
  ) {
    return products.map((product) {
      return app_route.Sale(
        productId: product['productId'],
        productName: product['productName'],
        quantity: product['quantity'],
        price: product['price'],
        total: product['price'] * product['quantity'],
        notes: product['notes'] ?? '',
      );
    }).toList();
  }

  static String getStatusText(app_route.VisitStatus status) {
    switch (status) {
      case app_route.VisitStatus.pending:
        return 'Pendiente';
      case app_route.VisitStatus.inProgress:
        return 'En Progreso';
      case app_route.VisitStatus.completed:
        return 'Completada';
      case app_route.VisitStatus.cancelled:
        return 'Cancelada';
      case app_route.VisitStatus.closed:
        return 'Cerrado';
    }
  }

  static String getRouteStatusText(app_route.RouteStatus status) {
    switch (status) {
      case app_route.RouteStatus.pending:
        return 'Pendiente';
      case app_route.RouteStatus.inProgress:
        return 'En Progreso';
      case app_route.RouteStatus.completed:
        return 'Completada';
      case app_route.RouteStatus.cancelled:
        return 'Cancelada';
    }
  }

  // Limpiar todos los cachés al iniciar sesión
  static void clearCache() {
    print('🧹 [RUTAS] Limpiando caché...');
    _aperturadorClients.clear();
    _clientIdToZoneId.clear();
    _clientIdToRutaId.clear();
    _currentVehiculoId = null;
    _currentRoute = null;
    print('🧹 [RUTAS] Caché limpiado exitosamente');
  }
}
