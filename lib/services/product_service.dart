import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import 'auth_service.dart';

class ProductService {
  static const String _baseUrl =
      'https://tostadaslospericos.com.mx/api/index.php';

  static List<Product> _cache = [];
  static List<Map<String, dynamic>> _lotesCache = [];
  static List<Product> _unfilteredCache = [];

  static Future<List<Product>> fetchAllProducts() async {
    final user = AuthService.currentUser;
    final vendedorId = user?.id ?? '';
    print('🛒 [PRODUCTOS] Vendedor ID: $vendedorId');

    // Agregar timestamp para evitar caché del servidor
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final uri =
        Uri.parse('$_baseUrl?action=productos.listar&vendedor_id=$vendedorId&_t=$timestamp');
    print('🛒 [PRODUCTOS] URL: $uri');
    
    // Headers anti-caché para forzar datos frescos
    final headers = {
      'Cache-Control': 'no-cache, no-store, must-revalidate',
      'Pragma': 'no-cache',
      'Expires': '0',
    };
    print('🛒 [PRODUCTOS] Headers enviados: $headers');
    
    final res = await http.get(uri, headers: headers);
    print('🛒 [PRODUCTOS] Status Code: ${res.statusCode}');
    print('🛒 [PRODUCTOS] Response Body: ${res.body}');

    if (res.statusCode != 200) {
      print(
          '🛒 [PRODUCTOS] ❌ Error en status code, usando cache: ${_cache.length} productos');
      return _cache;
    }

    final json = jsonDecode(res.body) as Map<String, dynamic>;
    print('🛒 [PRODUCTOS] JSON decodificado: $json');

    if (json['status'] != 'success') {
      print('🛒 [PRODUCTOS] ❌ Status no es success: ${json['status']}');
      return _cache;
    }

    final data = (json['data'] as List).cast<Map<String, dynamic>>();
    print('🛒 [PRODUCTOS] Data recibida: ${data.length} productos');

    _cache = data
        .map((p) => Product(
              id: (p['id'] ?? '').toString(),
              name: (p['nombre'] ?? p['codigo'] ?? '').toString(),
              description: (p['nombre'] ?? '').toString(),
              price:
                  double.tryParse((p['precio_venta'] ?? '0').toString()) ?? 0.0,
              image: 'assets/images/tostada_clasica.jpg',
              category: 'Tostadas',
              isAvailable:
                  (int.tryParse((p['disponible'] ?? '0').toString()) ?? 0) > 0,
              ingredients: const [],
              availableUnits: int.tryParse((p['disponible'] ?? '0').toString()),
            ))
        .toList();

    print('🛒 [PRODUCTOS] ✅ Cache actualizado: ${_cache.length} productos');
    for (var p in _cache) {
      print(
          '🛒 [PRODUCTOS]   - ${p.name}: ${p.availableUnits} unidades, isAvailable: ${p.isAvailable}');
    }

    return _cache;
  }

  static Future<List<Product>> getAllProducts() async {
    if (_cache.isEmpty) {
      await fetchAllProducts();
    }
    return _cache;
  }

  // Obtener lotes disponibles (sin filtro por vendedor, para stock de tienda)
  static Future<List<Map<String, dynamic>>> fetchLotesDisponibles() async {
    final user = AuthService.currentUser;
    if (user == null) {
      print('🔍 [STOCK DEBUG] No hay usuario autenticado');
      return [];
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final uri = Uri.parse('$_baseUrl?action=lotes.disponibles&_t=$timestamp');
    print('🔍 [STOCK DEBUG] Llamando API: $uri');

    final headers = {
      'Cache-Control': 'no-cache, no-store, must-revalidate',
      'Pragma': 'no-cache',
      'Expires': '0',
    };
    print('🔍 [STOCK DEBUG] Headers enviados: $headers');
    
    final res = await http.get(uri, headers: headers);
    print('🔍 [STOCK DEBUG] Respuesta del API: ${res.statusCode}');
    print('🔍 [STOCK DEBUG] Body: ${res.body}');

    if (res.statusCode != 200) {
      print(
          '🔍 [STOCK DEBUG] Error en API, usando cache: ${_lotesCache.length} lotes');
      return _lotesCache;
    }

    final json = jsonDecode(res.body) as Map<String, dynamic>;
    if (json['status'] != 'success') {
      print('🔍 [STOCK DEBUG] API retornó error: ${json['message']}');
      return _lotesCache;
    }

    _lotesCache = (json['data'] as List).cast<Map<String, dynamic>>();
    print(
        '🔍 [STOCK DEBUG] Lotes cargados exitosamente: ${_lotesCache.length}');
    return _lotesCache;
  }

  // Obtener lotes del vehículo del vendedor (filtrado para cambios)
  static Future<List<Map<String, dynamic>>> fetchLotesDeVehiculo() async {
    final user = AuthService.currentUser;
    if (user == null) {
      print('🔍 [CAMBIOS DEBUG] No hay usuario autenticado');
      return [];
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final uri =
        Uri.parse('$_baseUrl?action=lotes.disponibles&vendedor_id=${user.id}&_t=$timestamp');
    print('🔍 [CAMBIOS DEBUG] Llamando API: $uri');

    final headers = {
      'Cache-Control': 'no-cache, no-store, must-revalidate',
      'Pragma': 'no-cache',
      'Expires': '0',
    };
    print('🔍 [CAMBIOS DEBUG] Headers enviados: $headers');
    
    final res = await http.get(uri, headers: headers);
    print('🔍 [CAMBIOS DEBUG] Respuesta del API: ${res.statusCode}');
    print('🔍 [CAMBIOS DEBUG] Body: ${res.body}');

    if (res.statusCode != 200) {
      print('🔍 [CAMBIOS DEBUG] Error en API');
      return [];
    }

    final json = jsonDecode(res.body) as Map<String, dynamic>;
    if (json['status'] != 'success') {
      print('🔍 [CAMBIOS DEBUG] API retornó error: ${json['message']}');
      return [];
    }

    final lotes = (json['data'] as List).cast<Map<String, dynamic>>();
    print('🔍 [CAMBIOS DEBUG] Lotes del vehículo cargados: ${lotes.length}');
    return lotes;
  }

  // Productos sin filtro por carga (para stock de cliente)
  static Future<List<Product>> fetchAllProductsUnfiltered() async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final uri = Uri.parse('$_baseUrl?action=productos.todos&_t=$timestamp');
    print('🔍 [PRODUCTOS SIN FILTRO] URL: $uri');
    
    final headers = {
      'Cache-Control': 'no-cache, no-store, must-revalidate',
      'Pragma': 'no-cache',
      'Expires': '0',
    };
    print('🔍 [PRODUCTOS SIN FILTRO] Headers enviados: $headers');
    
    final res = await http.get(uri, headers: headers);
    print('🔍 [PRODUCTOS SIN FILTRO] Status: ${res.statusCode}');
    
    if (res.statusCode != 200)
      return _unfilteredCache.isNotEmpty ? _unfilteredCache : _cache;
    final json = jsonDecode(res.body) as Map<String, dynamic>;
    if (json['status'] != 'success')
      return _unfilteredCache.isNotEmpty ? _unfilteredCache : _cache;
    final data = (json['data'] as List).cast<Map<String, dynamic>>();
    _unfilteredCache = data
        .map((p) => Product(
              id: (p['id'] ?? '').toString(),
              name: (p['nombre'] ?? '').toString(),
              description: (p['nombre'] ?? '').toString(),
              price:
                  double.tryParse((p['precio_venta'] ?? '0').toString()) ?? 0.0,
              image: 'assets/images/tostada_clasica.jpg',
              category: 'Tostadas',
              isAvailable: true,
              ingredients: const [],
              availableUnits: null,
            ))
        .toList();
    return _unfilteredCache;
  }

  static List<Map<String, dynamic>> getLotesForProduct(String productId) {
    return _lotesCache
        .where((lote) => lote['id_producto'].toString() == productId)
        .toList();
  }

  static Product? getProductById(String id) {
    try {
      return _cache.firstWhere((product) => product.id == id);
    } catch (e) {
      return null;
    }
  }

  static void updateProductAvailability(String productId, bool isAvailable) {
    final productIndex = _cache.indexWhere(
      (product) => product.id == productId,
    );
    if (productIndex != -1) {
      _cache[productIndex] = _cache[productIndex].copyWith(
        isAvailable: isAvailable,
      );
    }
  }

  static void decrementAvailableUnits(String productId, int qty) {
    if (qty <= 0) return;
    final productIndex = _cache.indexWhere((p) => p.id == productId);
    if (productIndex != -1) {
      final p = _cache[productIndex];
      final current = p.availableUnits ?? 0;
      final next = (current - qty).clamp(0, 1 << 30);
      _cache[productIndex] = p.copyWith(
        availableUnits: next,
        isAvailable: next > 0,
      );
    }
  }

  // Limpiar todos los cachés al iniciar sesión
  static void clearCache() {
    print('🧹 [PRODUCTOS] Limpiando caché...');
    _cache.clear();
    _lotesCache.clear();
    _unfilteredCache.clear();
    print('🧹 [PRODUCTOS] Caché limpiado exitosamente');
  }
}
