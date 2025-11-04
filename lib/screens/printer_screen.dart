import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../services/printer_service.dart';
import '../utils/colors.dart';
import '../widgets/custom_button.dart';

class PrinterScreen extends StatefulWidget {
  const PrinterScreen({super.key});

  @override
  State<PrinterScreen> createState() => _PrinterScreenState();
}

class _PrinterScreenState extends State<PrinterScreen> {
  List<BluetoothDevice> _devices = [];
  bool _isScanning = false;
  bool _isConnecting = false;

  @override
  void initState() {
    super.initState();
    _loadBondedDevices();
  }

  Future<void> _loadBondedDevices() async {
    setState(() {
      _isScanning = true;
    });

    try {
      // Verificar si Bluetooth está habilitado
      final isEnabled = await PrinterService.isBluetoothEnabled();
      if (!isEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Por favor activa el Bluetooth manualmente',
                  style: GoogleFonts.poppins()),
              backgroundColor: AppColors.warning,
            ),
          );
        }
        return;
      }

      // Primero intentar obtener dispositivos conectados
      List<BluetoothDevice> devices = await PrinterService.getBondedDevices();

      // Si no hay dispositivos conectados, escanear
      if (devices.isEmpty) {
        devices = await PrinterService.scanForDevices();
      }

      setState(() {
        _devices = devices;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error buscando dispositivos: $e',
                style: GoogleFonts.poppins()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      setState(() {
        _isScanning = false;
      });
    }
  }

  Future<void> _connectToDevice(BluetoothDevice device) async {
    setState(() {
      _isConnecting = true;
    });

    try {
      final success = await PrinterService.connectToPrinter(device);

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ Impresora conectada: ${device.platformName}',
                  style: GoogleFonts.poppins()),
              backgroundColor: AppColors.success,
              duration: const Duration(seconds: 3),
            ),
          );
          setState(() {});
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  '❌ No se pudo conectar a ${device.platformName}.\nVerifica que sea una impresora compatible.',
                  style: GoogleFonts.poppins()),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    } finally {
      setState(() {
        _isConnecting = false;
      });
    }
  }

  Future<void> _disconnect() async {
    await PrinterService.disconnect();
    setState(() {});

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Impresora desconectada', style: GoogleFonts.poppins()),
          backgroundColor: AppColors.info,
        ),
      );
    }
  }

  Future<void> _disconnectDevice() async {
    try {
      await PrinterService.disconnect();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('🔌 Impresora desconectada', style: GoogleFonts.poppins()),
            backgroundColor: AppColors.textSecondary,
            duration: const Duration(seconds: 2),
          ),
        );
        setState(() {});
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error desconectando impresora: $e',
                style: GoogleFonts.poppins()),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _pairDevice(BluetoothDevice device) async {
    setState(() {
      _isConnecting = true;
    });

    try {
      final success = await PrinterService.pairDevice(device);

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ Dispositivo emparejado: ${device.platformName}',
                  style: GoogleFonts.poppins()),
              backgroundColor: AppColors.success,
              duration: const Duration(seconds: 3),
            ),
          );
          // Recargar la lista de dispositivos
          await _loadBondedDevices();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  '❌ No se pudo emparejar ${device.platformName}.\nIntenta desde la configuración de Bluetooth del sistema.',
                  style: GoogleFonts.poppins()),
              backgroundColor: AppColors.warning,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      }
    } finally {
      setState(() {
        _isConnecting = false;
      });
    }
  }

  bool _isPrinterCandidate(String name) {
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

    return hasKeyword || hasNumericPattern;
  }

  Future<void> _printTest() async {
    final success = await PrinterService.printTestTicket();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success ? 'Ticket de prueba impreso' : 'Error imprimiendo ticket',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: success ? AppColors.success : AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Configurar Impresora',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Estado de conexión
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: PrinterService.isConnected
                    ? AppColors.success.withOpacity(0.1)
                    : AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: PrinterService.isConnected
                      ? AppColors.success
                      : AppColors.error,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    PrinterService.isConnected
                        ? Icons.bluetooth_connected
                        : Icons.bluetooth_disabled,
                    color: PrinterService.isConnected
                        ? AppColors.success
                        : AppColors.error,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          PrinterService.isConnected
                              ? 'Impresora Conectada'
                              : 'Sin Conexión',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: PrinterService.isConnected
                                ? AppColors.success
                                : AppColors.error,
                          ),
                        ),
                        if (PrinterService.connectedDevice != null)
                          Text(
                            PrinterService
                                    .connectedDevice!.platformName.isNotEmpty
                                ? PrinterService.connectedDevice!.platformName
                                : 'Desconocido',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Botones de acción
            if (PrinterService.isConnected) ...[
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'Imprimir Prueba',
                      onPressed: _printTest,
                      backgroundColor: AppColors.info,
                      icon: Icons.print,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      text: 'Desconectar',
                      onPressed: _disconnect,
                      backgroundColor: AppColors.error,
                      icon: Icons.bluetooth_disabled,
                    ),
                  ),
                ],
              ),
            ] else ...[
              CustomButton(
                text: _isScanning ? 'Buscando...' : 'Buscar Impresoras',
                onPressed: _isScanning ? null : _loadBondedDevices,
                width: double.infinity,
                backgroundColor: AppColors.primary,
                icon: Icons.refresh,
              ),
            ],

            const SizedBox(height: 24),

            // Lista de dispositivos
            Text(
              'Impresoras Disponibles',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: _isScanning
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : _devices.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.bluetooth_searching,
                                size: 64,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No se encontraron impresoras',
                                style: GoogleFonts.poppins(
                                  color: AppColors.textSecondary,
                                  fontSize: 16,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Asegúrate de que la impresora esté:\n• Encendida\n• Emparejada con este dispositivo\n• Compatible con impresión térmica',
                                style: GoogleFonts.poppins(
                                  color: AppColors.textSecondary,
                                  fontSize: 14,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _devices.length,
                          itemBuilder: (context, index) {
                            final device = _devices[index];
                            final isConnected =
                                PrinterService.connectedDevice?.remoteId ==
                                    device.remoteId;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          isConnected
                                              ? Icons.bluetooth_connected
                                              : _isPrinterCandidate(device
                                                      .platformName
                                                      .toLowerCase())
                                                  ? Icons.print
                                                  : Icons.bluetooth,
                                          color: isConnected
                                              ? AppColors.success
                                              : _isPrinterCandidate(device
                                                      .platformName
                                                      .toLowerCase())
                                                  ? AppColors.primary
                                                  : AppColors.textSecondary,
                                          size: 28,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                device.platformName.isNotEmpty
                                                    ? device.platformName
                                                    : 'Dispositivo Bluetooth',
                                                style: GoogleFonts.poppins(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 16,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                device.remoteId.toString(),
                                                style: GoogleFonts.poppins(
                                                  fontSize: 11,
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              if (isConnected)
                                                Text(
                                                  '🖨️ Impresora conectada y lista',
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 12,
                                                    color: AppColors.success,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                )
                                              else if (_isPrinterCandidate(
                                                  device.platformName
                                                      .toLowerCase()))
                                                Text(
                                                  '🖨️ Impresora térmica detectada',
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 12,
                                                    color: AppColors.primary,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                )
                                              else
                                                Text(
                                                  'Dispositivo Bluetooth genérico',
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 12,
                                                    color:
                                                        AppColors.textSecondary,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                        if (isConnected)
                                          Icon(
                                            Icons.check_circle,
                                            color: AppColors.success,
                                            size: 24,
                                          )
                                        else if (_isConnecting)
                                          const SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: CustomButton(
                                            text: isConnected
                                                ? 'Desconectar'
                                                : 'Conectar',
                                            onPressed: _isConnecting
                                                ? null
                                                : isConnected
                                                    ? () => _disconnectDevice()
                                                    : () => _connectToDevice(
                                                        device),
                                            backgroundColor: isConnected
                                                ? AppColors.warning
                                                : AppColors.primary,
                                            height: 36,
                                          ),
                                        ),
                                        if (!isConnected) ...[
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: CustomButton(
                                              text: 'Emparejar',
                                              onPressed: _isConnecting
                                                  ? null
                                                  : () => _pairDevice(device),
                                              backgroundColor:
                                                  AppColors.secondary,
                                              height: 36,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
