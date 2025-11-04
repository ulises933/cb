import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:intl/intl.dart';
import '../models/route.dart';
import '../models/user.dart';
import 'auth_service.dart';

class PrinterService {
  static BluetoothDevice? _connectedDevice;
  static BluetoothCharacteristic? _characteristic;
  static bool _isConnected = false;

  static bool get isConnected => _isConnected;
  static BluetoothDevice? get connectedDevice => _connectedDevice;

  /// Obtener lista de dispositivos Bluetooth emparejados y conectados
  static Future<List<BluetoothDevice>> getBondedDevices() async {
    try {
      List<BluetoothDevice> allDevices = [];

      // Obtener dispositivos ya conectados
      List<BluetoothDevice> connectedDevices = FlutterBluePlus.connectedDevices;
      allDevices.addAll(connectedDevices);

      // Obtener dispositivos emparejados del sistema (bonded devices)
      List<BluetoothDevice> bondedDevices = await FlutterBluePlus.bondedDevices;

      // Agregar dispositivos emparejados que no estén ya en la lista
      for (var device in bondedDevices) {
        if (!allDevices.any((d) => d.remoteId == device.remoteId)) {
          allDevices.add(device);
        }
      }

      print('🔍 [PRINTER] Dispositivos encontrados: ${allDevices.length}');
      print('🔍 [PRINTER] - Conectados: ${connectedDevices.length}');
      print('🔍 [PRINTER] - Emparejados: ${bondedDevices.length}');

      for (var device in allDevices) {
        final isConnected =
            connectedDevices.any((d) => d.remoteId == device.remoteId);
        final status = isConnected ? "CONECTADO" : "EMPAREJADO";
        print(
            '🔍 [PRINTER] - ${device.platformName.isNotEmpty ? device.platformName : "Dispositivo sin nombre"} ($status)');
      }

      return allDevices;
    } catch (e) {
      print('❌ [PRINTER] Error obteniendo dispositivos: $e');
      return [];
    }
  }

  /// Escanear dispositivos Bluetooth con detección inteligente de impresoras
  static Future<List<BluetoothDevice>> scanForDevices() async {
    try {
      List<BluetoothDevice> devices = [];
      List<BluetoothDevice> printerCandidates = [];

      print('🔍 [PRINTER] Iniciando escaneo inteligente de dispositivos...');

      // Verificar permisos
      if (!await FlutterBluePlus.isOn) {
        print('❌ [PRINTER] Bluetooth no está activado');
        return [];
      }

      // Iniciar escaneo
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 15));

      // Escuchar resultados con análisis inteligente
      FlutterBluePlus.scanResults.listen((results) {
        for (ScanResult result in results) {
          final device = result.device;
          final name = device.platformName.toLowerCase();

          print(
              '🔍 [PRINTER] Dispositivo: ${device.platformName.isNotEmpty ? device.platformName : "Sin nombre"} (${device.remoteId})');

          // Detectar posibles impresoras por nombre
          bool isPrinterCandidate = _isPrinterCandidate(name);

          if (!devices.any((d) => d.remoteId == device.remoteId)) {
            devices.add(device);

            if (isPrinterCandidate) {
              printerCandidates.add(device);
              print(
                  '🖨️ [PRINTER] Posible impresora detectada: ${device.platformName}');
            }
          }
        }
      });

      // Esperar a que termine el escaneo
      await Future.delayed(const Duration(seconds: 15));
      await FlutterBluePlus.stopScan();

      print('🔍 [PRINTER] Escaneo completado:');
      print('🔍 [PRINTER] - Total dispositivos: ${devices.length}');
      print('🔍 [PRINTER] - Posibles impresoras: ${printerCandidates.length}');

      // Priorizar impresoras candidatas al principio de la lista
      List<BluetoothDevice> sortedDevices = [];
      sortedDevices.addAll(printerCandidates);
      sortedDevices
          .addAll(devices.where((d) => !printerCandidates.contains(d)));

      return sortedDevices;
    } catch (e) {
      print('❌ [PRINTER] Error escaneando dispositivos: $e');
      return [];
    }
  }

  /// Determinar si un dispositivo puede ser una impresora térmica
  static bool _isPrinterCandidate(String name) {
    if (name.isEmpty) return false;

    // Nombres y patrones comunes de impresoras térmicas
    final printerKeywords = [
      // Palabras generales
      'printer', 'print', 'pos', 'thermal', 'receipt', 'ticket',

      // Modelos específicos MPT (Mobile Printer Thermal)
      'mpt-', 'mpt', 'mpt2', 'mpt-2', 'mpt-ii', 'mpt-3', 'mpt-iii',
      'mpt1', 'mpt-1', 'mpt-i', 'mpt4', 'mpt-4', 'mpt-iv',

      // Otros códigos de modelo comunes
      'pt-', 'rp-', 'tm-', 'tsp-', 'ftp-', 'cmp-', 'bt-', 'tp-',
      'prp-', 'ptp-', 'mtp-', 'btp-', 'spp-', 'upp-',

      // Marcas conocidas
      'bisofice', 'rongta', 'xprinter', 'sunmi', 'epson', 'citizen',
      'star', 'bixolon', 'sewoo', 'custom', 'partner', 'goojprt',
      'zjiang', 'hoin', 'milestone', 'munbyn', 'polono',

      // Especificaciones técnicas
      '58mm', '80mm', '57mm', '76mm', 'bluetooth', 'bt', 'mobile', 'portable',
      'thermal', 'pos', 'receipt', 'bill', 'label', 'barcode'
    ];

    // También buscar patrones numéricos como MPT-2, PT-210, etc.
    final numericPatterns = [
      RegExp(r'mpt[-_]?\d+', caseSensitive: false),
      RegExp(r'pt[-_]?\d+', caseSensitive: false),
      RegExp(r'rp[-_]?\d+', caseSensitive: false),
      RegExp(r'tm[-_]?\d+', caseSensitive: false),
      RegExp(r'bt[-_]?\d+', caseSensitive: false),
      RegExp(r'tp[-_]?\d+', caseSensitive: false),
    ];

    // Verificar palabras clave
    bool hasKeyword = printerKeywords.any((keyword) => name.contains(keyword));

    // Verificar patrones numéricos
    bool hasNumericPattern =
        numericPatterns.any((pattern) => pattern.hasMatch(name));

    if (hasKeyword || hasNumericPattern) {
      print('🖨️ [PRINTER] Impresora detectada: $name');
    }

    return hasKeyword || hasNumericPattern;
  }

  /// Identificar si un UUID de servicio corresponde a una impresora térmica
  static bool _isPrinterService(String serviceUuid) {
    // UUIDs comunes para impresoras térmicas y servicios serie
    final printerServiceUuids = [
      '18f0', // Serial Port Profile (SPP)
      '1101', // Serial Port Profile UUID
      '00001101', // SPP completo
      '49535343', // Microchip Technology Inc.
      'fff0', // Nordic UART Service
      '6e400001', // Nordic UART Service
      'e7810a71', // Impresoras térmicas genéricas
      'fee0', // Continua Health Alliance
      'ffe0', // Servicios personalizados comunes
    ];

    return printerServiceUuids.any((uuid) => serviceUuid.contains(uuid));
  }

  /// Intentar emparejar dispositivo automáticamente
  static Future<bool> pairDevice(BluetoothDevice device) async {
    try {
      print('🔗 [PRINTER] Intentando emparejar: ${device.platformName}');

      // Verificar si ya está emparejado
      List<BluetoothDevice> bondedDevices = await FlutterBluePlus.bondedDevices;
      bool isAlreadyBonded =
          bondedDevices.any((d) => d.remoteId == device.remoteId);

      if (isAlreadyBonded) {
        print('✅ [PRINTER] Dispositivo ya está emparejado');
        return true;
      }

      // Intentar conectar (esto puede activar el diálogo de emparejamiento)
      try {
        await device.connect(timeout: const Duration(seconds: 10));
        print('✅ [PRINTER] Emparejamiento exitoso');
        await device.disconnect(); // Desconectar después del emparejamiento
        return true;
      } catch (e) {
        print('⚠️ [PRINTER] Error en emparejamiento automático: $e');
        return false;
      }
    } catch (e) {
      print('❌ [PRINTER] Error en proceso de emparejamiento: $e');
      return false;
    }
  }

  /// Conectar a impresora Bluetooth (como RawBT)
  static Future<bool> connectToPrinter(BluetoothDevice device) async {
    try {
      if (_isConnected) {
        await disconnect();
      }

      print('🔗 [PRINTER] Conectando a: ${device.platformName}');

      // Conectar al dispositivo con timeout específico para impresoras térmicas
      await device.connect(timeout: const Duration(seconds: 15));

      // Verificar estado de conexión
      if (!device.isConnected) {
        print('❌ [PRINTER] No se pudo establecer la conexión');
        return false;
      }

      // Descubrir servicios con configuración específica para impresoras térmicas
      List<BluetoothService> services = await device.discoverServices();
      print('🔗 [PRINTER] Servicios encontrados: ${services.length}');

      // Buscar servicios específicos de impresoras térmicas
      bool foundPrinterService = false;
      for (var service in services) {
        final serviceUuid = service.uuid.toString().toLowerCase();
        print('🔗 [PRINTER] Servicio UUID: $serviceUuid');

        // UUIDs comunes para impresoras térmicas y servicios serie
        if (_isPrinterService(serviceUuid)) {
          foundPrinterService = true;
          print('🖨️ [PRINTER] Servicio de impresora detectado: $serviceUuid');
        }
      }

      // Buscar característica de escritura (más flexible)
      for (BluetoothService service in services) {
        print('🔗 [PRINTER] Servicio: ${service.uuid}');
        for (BluetoothCharacteristic characteristic
            in service.characteristics) {
          print(
              '🔗 [PRINTER] Característica: ${characteristic.uuid} - Write: ${characteristic.properties.write}, WriteWithoutResponse: ${characteristic.properties.writeWithoutResponse}');

          if (characteristic.properties.write ||
              characteristic.properties.writeWithoutResponse) {
            _characteristic = characteristic;
            print(
                '✅ [PRINTER] Característica de escritura encontrada: ${characteristic.uuid}');
            break;
          }
        }
        if (_characteristic != null) break;
      }

      if (_characteristic == null) {
        print('❌ [PRINTER] No se encontró característica de escritura');
        print('❌ [PRINTER] Intentando con el primer servicio disponible...');

        // Fallback: usar el primer servicio con cualquier característica
        if (services.isNotEmpty) {
          final firstService = services.first;
          if (firstService.characteristics.isNotEmpty) {
            _characteristic = firstService.characteristics.first;
            print(
                '⚠️ [PRINTER] Usando característica de fallback: ${_characteristic!.uuid}');
          }
        }

        if (_characteristic == null) {
          await device.disconnect();
          return false;
        }
      }

      _connectedDevice = device;
      _isConnected = true;

      print('✅ Conectado a impresora: ${device.platformName}');
      return true;
    } catch (e) {
      print('❌ Error conectando a impresora: $e');
      _isConnected = false;
      _connectedDevice = null;
      _characteristic = null;
      return false;
    }
  }

  /// Desconectar impresora
  static Future<void> disconnect() async {
    try {
      if (_connectedDevice != null) {
        await _connectedDevice!.disconnect();
      }
      _connectedDevice = null;
      _characteristic = null;
      _isConnected = false;
      print('🔌 Impresora desconectada');
    } catch (e) {
      print('Error desconectando: $e');
    }
  }

  /// Generar ticket de venta
  static String generateSalesTicket({
    required String ventaId,
    required String codigo,
    required double total,
    required String metodoPago,
    required List<Map<String, dynamic>> productos,
    required RouteClient cliente,
    String? observaciones,
    double? montoPagado,
    double? cambio,
  }) {
    final user = AuthService.currentUser;
    final now = DateTime.now();
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm:ss');

    StringBuffer ticket = StringBuffer();

    // Encabezado
    ticket.writeln('================================');
    ticket.writeln('       TOSTADAS LOS PERICOS     ');
    ticket.writeln('================================');
    ticket.writeln('');

    // Información de la venta
    ticket.writeln('TICKET DE VENTA');
    ticket.writeln('Código: $codigo');
    ticket.writeln('Fecha: ${dateFormat.format(now)}');
    ticket.writeln('Venta ID: $ventaId');
    ticket.writeln('');

    // Información del vendedor
    if (user != null) {
      ticket.writeln('Vendedor: ${user.name}');
      ticket.writeln('Email: ${user.email}');
      ticket.writeln('');
    }

    // Información del cliente
    ticket.writeln('CLIENTE:');
    ticket.writeln('${cliente.clientName}');
    ticket.writeln('${cliente.address}');
    if (cliente.phone.isNotEmpty) {
      ticket.writeln('Tel: ${cliente.phone}');
    }
    ticket.writeln('');

    // Productos
    ticket.writeln('PRODUCTOS:');
    ticket.writeln('--------------------------------');

    for (var producto in productos) {
      final nombre = producto['nombre'] ?? 'Producto';
      final cantidad = producto['cantidad'] ?? 0;
      final precio = double.tryParse(producto['precio'].toString()) ?? 0.0;
      final subtotal = cantidad * precio;

      ticket.writeln('$nombre');
      ticket.writeln(
          '  ${cantidad} x \$${precio.toStringAsFixed(2)} = \$${subtotal.toStringAsFixed(2)}');
    }

    ticket.writeln('--------------------------------');
    ticket.writeln('TOTAL: \$${total.toStringAsFixed(2)}');
    ticket.writeln('Método de pago: $metodoPago');

    // Información de efectivo
    print('🎫 [GENERATE TICKET] Método: $metodoPago');
    print('🎫 [GENERATE TICKET] MontoPagado recibido: $montoPagado');
    print('🎫 [GENERATE TICKET] Cambio recibido: $cambio');

    if (metodoPago == 'Efectivo' && montoPagado != null) {
      ticket.writeln('Pago con: \$${montoPagado.toStringAsFixed(2)}');
      if (cambio != null && cambio >= 0) {
        ticket.writeln('Cambio: \$${cambio.toStringAsFixed(2)}');
      }
    }
    ticket.writeln('');

    // Observaciones
    if (observaciones != null && observaciones.isNotEmpty) {
      ticket.writeln('OBSERVACIONES:');
      ticket.writeln(observaciones);
      ticket.writeln('');
    }

    // Información especial para crédito
    if (metodoPago == 'Crédito') {
      ticket.writeln('================================');
      ticket.writeln('      VENTA A CRÉDITO           ');
      ticket.writeln('================================');
      ticket.writeln('');
    }

    // Pie de página
    ticket.writeln('================================');
    ticket.writeln('    Generado desde el sistema   ');
    ticket.writeln('       ¡Gracias por su compra!  ');
    ticket.writeln('================================');
    ticket.writeln('');
    ticket.writeln('Atención a clientes:');
    ticket.writeln('811-412-7936');
    ticket.writeln('');
    ticket.writeln('');

    return ticket.toString();
  }

  /// Generar ticket de devolución
  static String generateReturnTicket({
    required String devolucionId,
    required String productName,
    required int quantity,
    required String lote,
    required String reason,
    required RouteClient cliente,
    String? observaciones,
  }) {
    final user = AuthService.currentUser;
    final now = DateTime.now();
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm:ss');

    StringBuffer ticket = StringBuffer();

    // Encabezado
    ticket.writeln('================================');
    ticket.writeln('       TOSTADAS LOS PERICOS     ');
    ticket.writeln('================================');
    ticket.writeln('');

    // Información de la devolución
    ticket.writeln('TICKET DE DEVOLUCIÓN');
    ticket.writeln('Código: DEV-$devolucionId');
    ticket.writeln('Fecha: ${dateFormat.format(now)}');
    ticket.writeln('');

    // Información del vendedor
    if (user != null) {
      ticket.writeln('Vendedor: ${user.name}');
      ticket.writeln('Email: ${user.email}');
      ticket.writeln('');
    }

    // Información del cliente
    ticket.writeln('CLIENTE:');
    ticket.writeln('${cliente.clientName}');
    ticket.writeln('${cliente.address}');
    if (cliente.phone.isNotEmpty) {
      ticket.writeln('Tel: ${cliente.phone}');
    }
    ticket.writeln('');

    // Producto devuelto
    ticket.writeln('PRODUCTO DEVUELTO:');
    ticket.writeln('--------------------------------');
    ticket.writeln('$productName');
    ticket.writeln('Cantidad: $quantity');
    ticket.writeln('Lote: $lote');
    ticket.writeln('Motivo: $reason');
    ticket.writeln('--------------------------------');
    ticket.writeln('');

    // Observaciones
    if (observaciones != null && observaciones.isNotEmpty) {
      ticket.writeln('OBSERVACIONES:');
      ticket.writeln(observaciones);
      ticket.writeln('');
    }

    // Información especial
    ticket.writeln('================================');
    ticket.writeln('      PRODUCTO DEVUELTO         ');
    ticket.writeln('   Se realizará cambio por      ');
    ticket.writeln('     producto en buen estado    ');
    ticket.writeln('================================');
    ticket.writeln('');

    // Pie de página
    ticket.writeln('================================');
    ticket.writeln('    Generado desde el sistema   ');
    ticket.writeln('      Devolución registrada     ');
    ticket.writeln('================================');
    ticket.writeln('');
    ticket.writeln('Atención a clientes:');
    ticket.writeln('811-412-7936');
    ticket.writeln('');
    ticket.writeln('');

    return ticket.toString();
  }

  /// Generar ticket de cambio por devolución
  static String generateExchangeTicket({
    required String devolucionId,
    required String productName,
    required int quantity,
    required String lote,
    required RouteClient cliente,
    String? observaciones,
  }) {
    final user = AuthService.currentUser;
    final now = DateTime.now();
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm:ss');

    StringBuffer ticket = StringBuffer();

    // Encabezado
    ticket.writeln('================================');
    ticket.writeln('       TOSTADAS LOS PERICOS     ');
    ticket.writeln('================================');
    ticket.writeln('');

    // Información del cambio
    ticket.writeln('TICKET DE CAMBIO');
    ticket.writeln('Código: CAMBIO-$devolucionId');
    ticket.writeln('Fecha: ${dateFormat.format(now)}');
    ticket.writeln('Referencia Dev: DEV-$devolucionId');
    ticket.writeln('');

    // Información del vendedor
    if (user != null) {
      ticket.writeln('Vendedor: ${user.name}');
      ticket.writeln('Email: ${user.email}');
      ticket.writeln('');
    }

    // Información del cliente
    ticket.writeln('CLIENTE:');
    ticket.writeln('${cliente.clientName}');
    ticket.writeln('${cliente.address}');
    if (cliente.phone.isNotEmpty) {
      ticket.writeln('Tel: ${cliente.phone}');
    }
    ticket.writeln('');

    // Producto de cambio
    ticket.writeln('PRODUCTO DE CAMBIO:');
    ticket.writeln('--------------------------------');
    ticket.writeln('$productName');
    ticket.writeln('Cantidad: $quantity');
    ticket.writeln('Nuevo lote: $lote');
    ticket.writeln('Estado: NUEVO/BUEN ESTADO');
    ticket.writeln('--------------------------------');
    ticket.writeln('');

    // Observaciones
    if (observaciones != null && observaciones.isNotEmpty) {
      ticket.writeln('OBSERVACIONES:');
      ticket.writeln(observaciones);
      ticket.writeln('');
    }

    // Información especial
    ticket.writeln('================================');
    ticket.writeln('      CAMBIO POR DEVOLUCIÓN     ');
    ticket.writeln('   Producto entregado en        ');
    ticket.writeln('     perfecto estado            ');
    ticket.writeln('================================');
    ticket.writeln('');

    // Pie de página
    ticket.writeln('================================');
    ticket.writeln('    Generado desde el sistema   ');
    ticket.writeln('       ¡Gracias por su          ');
    ticket.writeln('        comprensión!            ');
    ticket.writeln('================================');
    ticket.writeln('');
    ticket.writeln('Atención a clientes:');
    ticket.writeln('811-412-7936');
    ticket.writeln('');
    ticket.writeln('');

    return ticket.toString();
  }

  /// Imprimir ticket usando comandos ESC/POS (como RawBT)
  static Future<bool> printTicket(String ticketContent) async {
    if (!_isConnected || _characteristic == null) {
      print('❌ [PRINTER] No hay conexión con la impresora');
      return false;
    }

    try {
      print('🖨️ [PRINTER] Iniciando impresión...');

      List<int> bytes = [];

      // Comandos ESC/POS básicos
      const ESC = 0x1B;
      const GS = 0x1D;

      // Inicializar impresora
      bytes.addAll([ESC, 0x40]); // ESC @ - Inicializar

      // Dividir el contenido en líneas y procesar
      final lines = ticketContent.split('\n');

      for (String line in lines) {
        if (line.trim().isEmpty) {
          bytes.addAll([0x0A]); // Nueva línea
        } else if (line.contains('TOSTADAS LOS PERICOS')) {
          // Texto centrado y en negrita
          bytes.addAll([ESC, 0x61, 0x01]); // Centrar
          bytes.addAll([ESC, 0x45, 0x01]); // Negrita ON
          bytes.addAll([GS, 0x21, 0x11]); // Doble altura y ancho
          bytes.addAll(utf8.encode(line));
          bytes.addAll([0x0A]); // Nueva línea
          bytes.addAll([GS, 0x21, 0x00]); // Tamaño normal
          bytes.addAll([ESC, 0x45, 0x00]); // Negrita OFF
        } else if (line.contains('TICKET DE VENTA') ||
            line.contains('CLIENTE:') ||
            line.contains('PRODUCTOS:')) {
          // Texto en negrita, alineado a la izquierda
          bytes.addAll([ESC, 0x61, 0x00]); // Alinear izquierda
          bytes.addAll([ESC, 0x45, 0x01]); // Negrita ON
          bytes.addAll(utf8.encode(line));
          bytes.addAll([0x0A]); // Nueva línea
          bytes.addAll([ESC, 0x45, 0x00]); // Negrita OFF
        } else if (line.contains('TOTAL:')) {
          // Texto en negrita, alineado a la derecha
          bytes.addAll([ESC, 0x61, 0x02]); // Alinear derecha
          bytes.addAll([ESC, 0x45, 0x01]); // Negrita ON
          bytes.addAll([GS, 0x21, 0x11]); // Doble altura y ancho
          bytes.addAll(utf8.encode(line));
          bytes.addAll([0x0A]); // Nueva línea
          bytes.addAll([GS, 0x21, 0x00]); // Tamaño normal
          bytes.addAll([ESC, 0x45, 0x00]); // Negrita OFF
        } else if (line.contains('=')) {
          // Líneas centradas
          bytes.addAll([ESC, 0x61, 0x01]); // Centrar
          bytes.addAll(utf8.encode(line));
          bytes.addAll([0x0A]); // Nueva línea
        } else {
          // Texto normal, alineado a la izquierda
          bytes.addAll([ESC, 0x61, 0x00]); // Alinear izquierda
          bytes.addAll(utf8.encode(line));
          bytes.addAll([0x0A]); // Nueva línea
        }
      }

      // Cortar papel
      bytes.addAll([GS, 0x56, 0x00]); // Corte completo

      print('🖨️ [PRINTER] Enviando ${bytes.length} bytes a la impresora...');

      // Enviar a impresora en chunks más pequeños (como RawBT)
      const chunkSize = 10; // Chunks más pequeños para mayor compatibilidad
      for (int i = 0; i < bytes.length; i += chunkSize) {
        final end =
            (i + chunkSize < bytes.length) ? i + chunkSize : bytes.length;
        final chunk = bytes.sublist(i, end);

        print(
            '🖨️ [PRINTER] Enviando chunk ${i ~/ chunkSize + 1}: ${chunk.length} bytes');

        try {
          await _characteristic!.write(chunk, withoutResponse: true);
          await Future.delayed(
              const Duration(milliseconds: 100)); // Más tiempo entre chunks
        } catch (e) {
          print('⚠️ [PRINTER] Error en chunk ${i ~/ chunkSize + 1}: $e');
          // Continuar con el siguiente chunk
        }
      }

      print('✅ [PRINTER] Ticket enviado correctamente');
      return true;
    } catch (e) {
      print('❌ [PRINTER] Error imprimiendo ticket: $e');
      return false;
    }
  }

  /// Enviar datos RAW directamente (como RawBT)
  static Future<bool> sendRawData(List<int> data) async {
    if (!_isConnected || _characteristic == null) {
      print('❌ [PRINTER] No hay conexión con la impresora');
      return false;
    }

    try {
      print('📤 [PRINTER] Enviando datos RAW: ${data.length} bytes');

      // Enviar en chunks pequeños
      const chunkSize = 10;
      for (int i = 0; i < data.length; i += chunkSize) {
        final end = (i + chunkSize < data.length) ? i + chunkSize : data.length;
        final chunk = data.sublist(i, end);

        await _characteristic!.write(chunk, withoutResponse: true);
        await Future.delayed(const Duration(milliseconds: 50));
      }

      print('✅ [PRINTER] Datos RAW enviados correctamente');
      return true;
    } catch (e) {
      print('❌ [PRINTER] Error enviando datos RAW: $e');
      return false;
    }
  }

  /// Imprimir ticket de prueba
  static Future<bool> printTestTicket() async {
    final testContent = '''
================================
       TOSTADAS LOS PERICOS     
================================

TICKET DE PRUEBA
Fecha: ${DateFormat('dd/MM/yyyy HH:mm:ss').format(DateTime.now())}

Este es un ticket de prueba
para verificar la conexión
con la impresora Bluetooth.

================================
    Prueba de impresión OK     
================================


''';

    return await printTicket(testContent);
  }

  /// Verificar estado de Bluetooth
  static Future<bool> isBluetoothEnabled() async {
    try {
      return await FlutterBluePlus.isOn;
    } catch (e) {
      return false;
    }
  }

  /// Solicitar activar Bluetooth
  static Future<bool> requestEnableBluetooth() async {
    try {
      if (await FlutterBluePlus.isOn) {
        return true;
      }

      // FlutterBluePlus no tiene método directo para activar Bluetooth
      // El usuario debe activarlo manualmente
      return false;
    } catch (e) {
      return false;
    }
  }
}
