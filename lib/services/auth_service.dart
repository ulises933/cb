import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/user.dart';
import 'product_service.dart';
import 'route_service.dart';

class AuthService {
  static const String _baseUrl =
      'https://tostadaslospericos.com.mx/api/index.php';
  static const String _emulatorUrl =
      'https://tostadaslospericos.com.mx/api/index.php';

  static String get baseUrl {
    // En emulador Android, usar 10.0.2.2 para acceder al localhost del host
    if (Platform.isAndroid && kDebugMode) {
      return _emulatorUrl;
    }
    return _baseUrl;
  }

  static User? _currentUser;
  static User? get currentUser => _currentUser;

  static Future<bool> login(String emailOrUsuario, String password) async {
    // Usuario dummy para aperturador (solo para pruebas)
    if (emailOrUsuario == 'alanpruebas2' && password == 'admindev') {
      _currentUser = User(
        id: 'aperturador_test',
        name: 'Alan Pruebas - Aperturador',
        email: 'alanpruebas2@test.com',
        role: UserRole.aperturador,
        avatar: '🏪',
      );
      
      // Limpiar cachés también para usuario de prueba
      print('🧹 [AUTH] Limpiando cachés de la app (usuario prueba)...');
      ProductService.clearCache();
      RouteService.clearCache();
      
      return true;
    }

    try {
      final uri = Uri.parse('${baseUrl}?action=auth.login');
      final isEmail = emailOrUsuario.contains('@');
      final payload = <String, dynamic>{
        (isEmail ? 'email' : 'usuario'): emailOrUsuario.trim(),
        'password': password,
      };

      if (kDebugMode) {
        print('🔗 Intentando conectar a: $uri');
        print('📤 Enviando datos: $payload');
      }

      final client = http.Client();
      final res = await client
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'User-Agent': 'TostadasApp/1.0',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 30));

      if (kDebugMode) {
        print('📥 Respuesta recibida: ${res.statusCode}');
        print('📄 Contenido: ${res.body}');
      }

      client.close();

      if (res.statusCode != 200) {
        try {
          final err = jsonDecode(res.body);
          throw Exception(err['message'] ?? 'Error de autenticación');
        } catch (_) {
          throw Exception('Error de autenticación (${res.statusCode})');
        }
      }

      final json = jsonDecode(res.body) as Map<String, dynamic>;
      if (json['status'] != 'success') {
        throw Exception(json['message'] ?? 'Error de autenticación');
      }
      final data = (json['data'] as Map<String, dynamic>);

      final roleStr = (data['role'] as String?) ?? 'vendedor';
      final userRole =
          roleStr == 'aperturador' ? UserRole.aperturador : UserRole.vendedor;

      // Ya no bloqueamos el aperturador
      // if (userRole != UserRole.vendedor) {
      //   throw Exception('Acceso restringido. Solo perfil Vendedor por ahora.');
      // }

      _currentUser = User(
        id: (data['id'] ?? '').toString(),
        name: (data['nombre'] ?? data['usuario'] ?? 'Usuario').toString(),
        email: (data['email'] ?? '').toString(),
        role: userRole,
        avatar: userRole == UserRole.aperturador ? '🏪' : '🧑‍💼',
      );
      
      // Limpiar todos los cachés al iniciar sesión
      print('🧹 [AUTH] Limpiando cachés de la app...');
      ProductService.clearCache();
      RouteService.clearCache();
      print('🧹 [AUTH] Cachés limpiados - sesión iniciada con datos frescos');
      
      return true;
    } on SocketException {
      throw Exception(
          'Error de conexión: No se puede conectar al servidor. Verifica tu conexión a internet.');
    } on HttpException catch (e) {
      throw Exception('Error HTTP: ${e.message}');
    } on FormatException catch (e) {
      throw Exception(
          'Error de formato en la respuesta del servidor: ${e.message}');
    } on Exception catch (e) {
      throw Exception('Error inesperado: ${e.toString()}');
    }
  }

  static void logout() {
    print('🧹 [AUTH] Cerrando sesión y limpiando cachés...');
    _currentUser = null;
    ProductService.clearCache();
    RouteService.clearCache();
    print('🧹 [AUTH] Sesión cerrada - cachés limpiados');
  }

  // Método para probar conectividad
  static Future<bool> testConnection() async {
    try {
      if (kDebugMode) {
        print('🧪 Probando conectividad a: $baseUrl');
      }

      final headers = {
        'Cache-Control': 'no-cache, no-store, must-revalidate',
        'Pragma': 'no-cache',
        'Expires': '0',
      };
      
      if (kDebugMode) {
        print('🧪 Headers enviados: $headers');
      }

      final client = http.Client();
      final response = await client.get(
        Uri.parse('$baseUrl?action=test'),
        headers: headers,
      ).timeout(const Duration(seconds: 10));

      client.close();

      if (kDebugMode) {
        print('✅ Conexión exitosa: ${response.statusCode}');
      }

      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error de conexión: $e');
      }
      return false;
    }
  }
}
