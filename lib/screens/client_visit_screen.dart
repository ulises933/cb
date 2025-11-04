import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'dart:convert';
import 'dart:io';
import '../models/route.dart' as app_route;
import '../services/route_service.dart';
import '../services/product_service.dart';
import '../services/auth_service.dart';
import '../services/printer_service.dart';
import '../services/pdf_service.dart';
import '../screens/printer_screen.dart';
import '../models/product.dart';
import '../utils/colors.dart';
import '../widgets/custom_button.dart';
// import 'package:whatsapp_share2/whatsapp_share2.dart';

class ClientVisitScreen extends StatefulWidget {
  final app_route.RouteClient client;

  const ClientVisitScreen({super.key, required this.client});

  @override
  State<ClientVisitScreen> createState() => _ClientVisitScreenState();
}

class _ClientVisitScreenState extends State<ClientVisitScreen> {
  late app_route.RouteClient _client;
  Map<String, int> _productQuantities = {};
  bool _loadingProducts = true;
  List<Product> _products = [];
  String _paymentMethod = 'Efectivo';
  double _amountPaid = 0.0;
  final TextEditingController _amountPaidController = TextEditingController();
  final TextEditingController _cancelReasonController = TextEditingController();
  File? _photoEvidence;
  bool _hasSaleOrClosed = false;

  Future<void> _openMapsRoute() async {
    // Construir query destino con la dirección del cliente
    final destination = Uri.encodeComponent(_client.address);
    // Intentar abrir Google Maps con rutas desde ubicación actual
    final googleMapsUrl = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=$destination&travelmode=driving');
    if (await canLaunchUrl(googleMapsUrl)) {
      await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
    } else {
      // Fallback a URL genérica
      await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
    }
  }

  @override
  void initState() {
    super.initState();
    _client = widget.client;
    _hasSaleOrClosed = _client.sales.isNotEmpty ||
        _client.status == app_route.VisitStatus.closed;
    _initProducts();
  }

  Future<void> _initProducts() async {
    print('🔄 [INIT] Inicializando productos...');
    final items = await ProductService.getAllProducts();
    print('🔄 [INIT] Productos recibidos del servicio: ${items.length}');

    await ProductService.fetchLotesDisponibles();

    setState(() {
      _products = items;
      for (var product in _products) {
        _productQuantities[product.id] = 0;
      }
      _loadingProducts = false;
      print('🔄 [INIT] ✅ Productos cargados en el estado: ${_products.length}');
      print('🔄 [INIT] _loadingProducts = false');
    });
  }

  @override
  void dispose() {
    _amountPaidController.dispose();
    _cancelReasonController.dispose();
    super.dispose();
  }

  double get _totalAmount {
    double total = 0;
    for (var entry in _productQuantities.entries) {
      final product = ProductService.getProductById(entry.key);
      if (product != null) {
        total += product.price * entry.value;
      }
    }
    return total;
  }

  double get _change {
    return _amountPaid - _totalAmount;
  }

  void _updateQuantity(String productId, int delta) {
    setState(() {
      final currentQuantity = _productQuantities[productId] ?? 0;
      final product = ProductService.getProductById(productId);
      final maxDisp = product?.availableUnits ?? 0;
      int newQuantity = currentQuantity + delta;
      if (newQuantity < 0) newQuantity = 0;
      if (maxDisp > 0 && newQuantity > maxDisp) newQuantity = maxDisp;
      _productQuantities[productId] = newQuantity;
    });
  }

  Future<void> _takePhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? photo = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );

    if (photo != null) {
      setState(() {
        _photoEvidence = File(photo.path);
      });
    }
  }

  void _showSalesDialog() {
    print('💰 [VENTAS] Abriendo diálogo de ventas');
    print('💰 [VENTAS] _loadingProducts: $_loadingProducts');
    print('💰 [VENTAS] Productos disponibles: ${_products.length}');
    for (var p in _products) {
      print(
          '💰 [VENTAS]   - ${p.name} (ID: ${p.id}): ${p.availableUnits} unidades disponibles, isAvailable: ${p.isAvailable}');
    }

    if (_loadingProducts) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Cargando productos...', style: GoogleFonts.poppins()),
          backgroundColor: AppColors.info,
        ),
      );
      return;
    }
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            'Venta de Tostadas',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
          content: SizedBox(
            width: double.maxFinite,
            height: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Productos
                  ..._products.map((product) {
                    final quantity = _productQuantities[product.id] ?? 0;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.name,
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      '\$${product.price.toStringAsFixed(2)}  ·  Disp: ${product.availableUnits ?? 0}',
                                      style: GoogleFonts.poppins(
                                        color: AppColors.textSecondary,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${quantity}',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              CustomButton(
                                text: '-',
                                onPressed: () {
                                  setDialogState(() {
                                    _updateQuantity(product.id, -1);
                                  });
                                },
                                width: 50,
                                height: 40,
                                backgroundColor: AppColors.error,
                              ),
                              CustomButton(
                                text: '+',
                                onPressed: () {
                                  setDialogState(() {
                                    _updateQuantity(product.id, 1);
                                  });
                                },
                                width: 50,
                                height: 40,
                                backgroundColor: AppColors.success,
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 16),

                  // Total
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total:',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          '\$${_totalAmount.toStringAsFixed(2)}',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Método de pago
                  Text(
                    '¿Cómo paga el cliente?',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButton<String>(
                    value: _paymentMethod,
                    isExpanded: true,
                    items: ['Efectivo', 'Tarjeta', 'Transferencia', 'Crédito']
                        .map((method) {
                      return DropdownMenuItem(
                        value: method,
                        child: Text(method),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        _paymentMethod = value!;
                        if (_paymentMethod != 'Efectivo') {
                          _amountPaid = _totalAmount;
                          _amountPaidController.text =
                              _totalAmount.toStringAsFixed(2);
                          print(
                              '💰 [PAGO] Método: $_paymentMethod, Monto automático: $_amountPaid');
                        } else {
                          // Al cambiar a efectivo, limpiar el campo
                          _amountPaid = 0.0;
                          _amountPaidController.clear();
                          print('💰 [PAGO] Cambiado a efectivo, campo limpio');
                        }
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  // Cantidad pagada (solo para efectivo)
                  if (_paymentMethod == 'Efectivo') ...[
                    Text(
                      '¿Con cuánto paga el cliente?',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _amountPaidController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'Ej: 50.00',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        prefixText: '\$',
                      ),
                      onChanged: (value) {
                        setDialogState(() {
                          _amountPaid = double.tryParse(value) ?? 0.0;
                        });
                      },
                    ),
                    if (_amountPaid > 0) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _change >= 0
                              ? AppColors.success.withOpacity(0.1)
                              : AppColors.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Cambio:',
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600),
                            ),
                            Text(
                              '\$${_change.toStringAsFixed(2)}',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                color: _change >= 0
                                    ? AppColors.success
                                    : AppColors.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancelar',
                style: GoogleFonts.poppins(color: AppColors.textSecondary),
              ),
            ),
            CustomButton(
              text: 'Completar Venta',
              onPressed: _totalAmount > 0 ? _completeVisit : null,
              width: 120,
              height: 40,
            ),
          ],
        ),
      ),
    );
  }

  void _completeVisit() async {
    // Crear la venta
    final sales = <app_route.Sale>[];
    for (var entry in _productQuantities.entries) {
      if (entry.value > 0) {
        final product = ProductService.getProductById(entry.key);
        if (product != null) {
          sales.add(app_route.Sale(
            productId: product.id,
            productName: product.name,
            quantity: entry.value,
            price: product.price,
            total: product.price * entry.value,
            notes: 'Pago: $_paymentMethod',
          ));
        }
      }
    }

    if (sales.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Agrega al menos un producto para vender',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }

    // Debug de valores antes de crear venta
    print('💰 [VENTA DEBUG] Método: $_paymentMethod');
    print('💰 [VENTA DEBUG] Total: $_totalAmount');
    print('💰 [VENTA DEBUG] Monto pagado: $_amountPaid');
    print('💰 [VENTA DEBUG] Cambio calculado: $_change');

    // Crear venta real y registrar historial con detalle
    final ventaId = await RouteService.createSale(
      clientId: _client.clientId,
      sales: sales,
      metodoPago: _paymentMethod,
      montoPagado: _paymentMethod == 'Efectivo' ? _amountPaid : null,
      cambio: _paymentMethod == 'Efectivo' ? _change : null,
    );

    if (ventaId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'No se pudo guardar la venta. Revisa tu conexión o vuelve a intentar.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }

    // Guardar temporalmente efectivo y cambio ANTES de limpiar estado
    final String metodoPagoUsado = _paymentMethod;
    final double montoPagadoUsado = _amountPaid;
    final double cambioUsado = _change;

    // Debug
    print('💰 [VENTA GUARDADA] ventaId: $ventaId');
    print('💰 [VENTA GUARDADA] montoPagadoUsado: $montoPagadoUsado');
    print('💰 [VENTA GUARDADA] cambioUsado: $cambioUsado');
    print('💰 [VENTA GUARDADA] metodoPagoUsado: $metodoPagoUsado');

    // Descontar del inventario disponible
    for (var sale in sales) {
      ProductService.decrementAvailableUnits(sale.productId, sale.quantity);
      print(
          '📦 [VENTA] Descontado: ${sale.quantity} unidades de ${sale.productName}');
    }

    // Limpiar campos después de la venta y reflejar en UI
    setState(() {
      _client = _client.copyWith(sales: [..._client.sales, ...sales]);
      _hasSaleOrClosed = true;
      for (var key in _productQuantities.keys) {
        _productQuantities[key] = 0;
      }
      _amountPaid = 0.0;
      _amountPaidController.clear();
    });

    // Mostrar mensaje de éxito y opciones de impresión
    final totalSale = sales.fold<double>(0.0, (sum, s) => sum + s.total);
    if (mounted) {
      // Cerrar el diálogo de venta primero
      Navigator.of(context).pop();

      // Mostrar diálogo de opciones de impresión
      _showPrintOptions(ventaId, sales, totalSale, metodoPagoUsado,
          montoPagadoUsado, cambioUsado);
    }
  }

  void _showPrintOptions(String ventaId, List<app_route.Sale> sales,
      double total, String metodoPago, double montoPagado, double cambio) {
    // Validar ventaId y generar uno basado en fecha si es necesario
    String finalVentaId = ventaId;
    if (ventaId.isEmpty || ventaId == '0' || ventaId == 'null') {
      final now = DateTime.now();
      final fechaStr = '${now.day.toString().padLeft(2, '0')}'
          '${now.month.toString().padLeft(2, '0')}'
          '${now.year}';
      finalVentaId = fechaStr;
      print('⚠️ [VENTA ID] ventaId inválido, usando fecha: $finalVentaId');
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          '¡Venta Registrada!',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle,
              color: AppColors.success,
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              'Venta #$finalVentaId',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            ),
            Text(
              'Total: \$${total.toStringAsFixed(2)}',
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
            if (metodoPago == 'Efectivo')
              Text(
                'Pago con: \$${montoPagado.toStringAsFixed(2)}  |  Cambio: \$${cambio.toStringAsFixed(2)}',
                style: GoogleFonts.poppins(
                    fontSize: 14, color: AppColors.textSecondary),
              ),
            const SizedBox(height: 16),
            Text(
              '¿Deseas imprimir el ticket?',
              style: GoogleFonts.poppins(),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'No Imprimir',
              style: GoogleFonts.poppins(color: AppColors.textSecondary),
            ),
          ),
          CustomButton(
            text: 'WhatsApp',
            onPressed: () => _showWhatsAppDialog(
                finalVentaId, sales, total, metodoPago, montoPagado, cambio),
            width: 100,
            height: 36,
            backgroundColor: Color(0xFF25D366), // Verde de WhatsApp
            icon: Icons.chat,
          ),
          if (!PrinterService.isConnected)
            CustomButton(
              text: 'Configurar',
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const PrinterScreen(),
                  ),
                );
              },
              width: 100,
              height: 36,
              backgroundColor: AppColors.info,
              icon: Icons.settings,
            ),
          CustomButton(
            text: 'Imprimir',
            onPressed: PrinterService.isConnected
                ? () => _printTicket(
                    finalVentaId, sales, total, metodoPago, montoPagado, cambio)
                : null,
            width: 100,
            height: 36,
            backgroundColor: AppColors.success,
            icon: Icons.print,
          ),
        ],
      ),
    );
  }

  Future<void> _printTicket(
      String ventaId,
      List<app_route.Sale> sales,
      double total,
      String metodoPago,
      double montoPagado,
      double cambio) async {
    // Generar ticket
    final productos = sales
        .map((sale) => {
              'nombre': sale.productName,
              'cantidad': sale.quantity,
              'precio': sale.price,
            })
        .toList();

    bool allPrintingSuccessful = true;
    int ticketsToprint = metodoPago == 'Crédito' ? 2 : 1;

    for (int i = 0; i < ticketsToprint; i++) {
      // Generar ticket con información específica
      String observaciones = 'Venta realizada desde la app móvil';
      if (metodoPago == 'Crédito') {
        observaciones +=
            i == 0 ? '\n--- COPIA CLIENTE ---' : '\n--- COPIA VENDEDOR ---';
      }

      // Debug para ticket
      print('🎫 [TICKET DEBUG] Método: $metodoPago');
      print('🎫 [TICKET DEBUG] Total: $total');
      print('🎫 [TICKET DEBUG] Monto pagado: $montoPagado');
      print('🎫 [TICKET DEBUG] Cambio: $cambio');

      final ticketContent = PrinterService.generateSalesTicket(
        ventaId: ventaId,
        codigo: 'V-$ventaId',
        total: total,
        metodoPago: metodoPago,
        productos: productos,
        cliente: _client,
        observaciones: observaciones,
        montoPagado: metodoPago == 'Efectivo' ? montoPagado : null,
        cambio: metodoPago == 'Efectivo' ? cambio : null,
      );

      // Imprimir ticket
      final success = await PrinterService.printTicket(ticketContent);

      if (!success) {
        allPrintingSuccessful = false;
        break;
      }

      // Si es crédito y hay más tickets por imprimir, esperar un momento
      if (metodoPago == 'Crédito' && i < ticketsToprint - 1) {
        await Future.delayed(const Duration(seconds: 2));
      }
    }

    if (mounted) {
      Navigator.of(context).pop(); // Cerrar diálogo de impresión

      String message;
      if (metodoPago == 'Crédito') {
        message = allPrintingSuccessful
            ? 'Tickets impresos correctamente (Cliente y Vendedor)'
            : 'Error al imprimir tickets de crédito';
      } else {
        message = allPrintingSuccessful
            ? 'Ticket impreso correctamente'
            : 'Error al imprimir ticket';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message, style: GoogleFonts.poppins()),
          backgroundColor:
              allPrintingSuccessful ? AppColors.success : AppColors.error,
          duration: Duration(seconds: metodoPago == 'Crédito' ? 4 : 3),
        ),
      );
    }
  }

  void _showWhatsAppDialog(String ventaId, List<app_route.Sale> sales,
      double total, String metodoPago, double montoPagado, double cambio) {
    final TextEditingController phoneController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Enviar Ticket por WhatsApp',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.chat,
                color: Color(0xFF25D366),
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                'Ingresa el número de WhatsApp del cliente',
                style: GoogleFonts.poppins(fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Número de WhatsApp',
                  hintText: '8112345678',
                  prefixText: '+52 ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Icons.phone),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa un número';
                  }
                  if (value.length < 10) {
                    return 'Número inválido';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              'Cancelar',
              style: GoogleFonts.poppins(color: AppColors.textSecondary),
            ),
          ),
          CustomButton(
            text: 'Enviar',
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              Navigator.of(dialogContext).pop();
              await _sendTicketToWhatsApp(
                phoneController.text,
                ventaId,
                sales,
                total,
                metodoPago,
                montoPagado,
                cambio,
              );
            },
            width: 120,
            height: 36,
            backgroundColor: Color(0xFF25D366),
            icon: Icons.send,
          ),
        ],
      ),
    );
  }

  Future<void> _sendTicketToWhatsApp(
    String phone,
    String ventaId,
    List<app_route.Sale> sales,
    double total,
    String metodoPago,
    double montoPagado,
    double cambio,
  ) async {
    try {
      // Mostrar indicador de carga
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Generando PDF del ticket...',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: AppColors.info,
          ),
        );
      }

      // Generar el PDF del ticket
      final productos = sales
          .map((sale) => {
                'nombre': sale.productName,
                'cantidad': sale.quantity,
                'precio': sale.price,
              })
          .toList();

      final pdfFile = await PdfService.generateSalesTicketPdf(
        ventaId: ventaId,
        codigo: 'V-$ventaId',
        total: total,
        metodoPago: metodoPago,
        productos: productos,
        cliente: _client,
        observaciones: 'Venta realizada desde la app móvil',
        montoPagado: metodoPago == 'Efectivo' ? montoPagado : null,
        cambio: metodoPago == 'Efectivo' ? cambio : null,
      );

      print('📄 [PDF] Archivo generado: ${pdfFile.path}');

      // Limpiar número de teléfono y asegurar formato internacional
      String cleanPhone = phone.replaceAll(RegExp(r'[^\d]'), '');
      if (!cleanPhone.startsWith('52')) {
        cleanPhone = '52$cleanPhone';
      }

      // Debug para ver los valores que se están pasando
      print('📱 [WHATSAPP DEBUG] ventaId: $ventaId');
      print('📱 [WHATSAPP DEBUG] total: $total');
      print('📱 [WHATSAPP DEBUG] metodoPago: $metodoPago');
      print('📱 [WHATSAPP DEBUG] montoPagado: $montoPagado');
      print('📱 [WHATSAPP DEBUG] cambio: $cambio');

      // Generar el contenido del ticket usando el mismo método que la impresión
      final ticketContent = PrinterService.generateSalesTicket(
        ventaId: ventaId,
        codigo: 'V-$ventaId',
        total: total,
        metodoPago: metodoPago,
        productos: productos,
        cliente: _client,
        observaciones: 'Venta realizada desde la app móvil',
        montoPagado: metodoPago == 'Efectivo' ? montoPagado : null,
        cambio: metodoPago == 'Efectivo' ? cambio : null,
      );

      // Crear mensaje con el ticket como texto
      final message =
          'Ticket de venta #$ventaId - Tostadas Los Pericos\n\n$ticketContent';

      // Abrir WhatsApp con el número específico y el mensaje
      final whatsappUrl =
          'https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}';

      if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
        await launchUrl(Uri.parse(whatsappUrl));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Abriendo WhatsApp con el ticket...',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Color(0xFF25D366),
            ),
          );
        }
      } else {
        // Fallback: compartir PDF
        await PdfService.sharePdf(pdfFile, ventaId);
      }
    } catch (e) {
      print('❌ [PDF/WHATSAPP] Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error generando PDF: $e',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _completeVisitAndMoveToNext() async {
    // Marcar la visita como completada
    await RouteService.updateClientVisit(
      _client.clientId,
      app_route.VisitStatus.completed,
    );

    // El estado ya se guardó en updateClientVisit

    // Regresar a la ruta con estado completado
    Navigator.of(context).pop({
      'status': 'completed',
      'message': 'Visita completada - Pasando al siguiente cliente',
      'color': 'success',
    });
  }

  Future<void> _createCambio(
    String productId,
    String productName,
    int quantity,
    String lote,
    String? reason,
    String? photoPath,
  ) async {
    final user = AuthService.currentUser;
    if (user == null) return;

    // Buscar lote_id desde el lote número (solo del vehículo del vendedor)
    final lotes = await ProductService.fetchLotesDeVehiculo();
    final loteData = lotes.firstWhere(
      (l) =>
          l['numero_lote'] == lote && l['id_producto'].toString() == productId,
      orElse: () => <String, dynamic>{},
    );
    final loteId = loteData['id']?.toString();

    if (loteId == null) {
      // Si no encontramos el lote, solo registrar en historial
      final zonaId = RouteService.getZoneIdForClient(_client.clientId);
      await RouteService.sendHistorialEvent(
        accion: 'DEVOLUCION',
        descripcion: jsonEncode({
          'product_id': productId,
          'product_name': productName,
          'quantity': quantity,
          'lot': lote,
          if (reason?.isNotEmpty == true) 'reason': reason,
        }),
        clienteId: int.tryParse(_client.clientId),
        zonaId: zonaId,
        rutaId: RouteService.getRutaIdForClient(_client.clientId),
      );
      return;
    }

    // Crear CAMBIO
    final uri = Uri.parse('${RouteService.baseUrl}?action=cambios.crear');
    final res = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'vendedor_id': int.tryParse(user.id) ?? user.id,
        'lote_id': int.tryParse(loteId) ?? loteId,
        'cantidad': quantity,
        'motivo': reason ?? 'Cambio desde app móvil',
      }),
    );

    String? cambioId;
    if (res.statusCode == 200) {
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      if (json['status'] == 'success') {
        cambioId = (json['cambio_id'] ?? json['devolucion_id'])?.toString();
      }
    }

    // Subir imagen si existe
    String? imagenUrl;
    if (photoPath != null) {
      try {
        print('📸 [DEVOLUCIÓN] Subiendo imagen...');
        print('📸 [DEVOLUCIÓN] Ruta del archivo: $photoPath');
        final photoFile = File(photoPath);
        print('📸 [DEVOLUCIÓN] Archivo existe: ${await photoFile.exists()}');
        if (await photoFile.exists()) {
          print(
              '📸 [DEVOLUCIÓN] Tamaño del archivo: ${await photoFile.length()} bytes');
        }
        imagenUrl = await RouteService.uploadImage(photoFile);
        print('📸 [DEVOLUCIÓN] URL obtenida: $imagenUrl');
      } catch (e) {
        print('📸 [DEVOLUCIÓN] Error subiendo imagen: $e');
      }
    } else {
      print('📸 [DEVOLUCIÓN] No hay foto para subir (photoPath es null)');
    }

    // Registrar en historial con cambio_id e imagen
    final zonaId = RouteService.getZoneIdForClient(_client.clientId);
    await RouteService.sendHistorialEvent(
      accion: 'CAMBIO',
      descripcion: jsonEncode({
        'product_id': productId,
        'product_name': productName,
        'quantity': quantity,
        'lot': lote,
        'lote_id': loteId,
        if (reason?.isNotEmpty == true) 'reason': reason,
        if (cambioId != null) 'cambio_id': cambioId,
        if (photoPath != null) 'foto_evidencia': 'Si',
      }),
      imagenUrl: imagenUrl,
      clienteId: int.tryParse(_client.clientId),
      zonaId: zonaId,
      rutaId: RouteService.getRutaIdForClient(_client.clientId),
    );

    // Si se creó el cambio exitosamente, mostrar opciones de impresión
    if (cambioId != null && mounted) {
      _showReturnPrintOptions(cambioId, productName, quantity, lote,
          reason ?? 'Sin motivo especificado');
    }
  }

  void _showReturnPrintOptions(String devolucionId, String productName,
      int quantity, String lote, String reason) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            '✅ Cambio Registrado',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: AppColors.success,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.assignment_return,
                size: 64,
                color: AppColors.success,
              ),
              const SizedBox(height: 16),
              Text(
                'Cambio registrado exitosamente',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Producto: $productName\nCantidad: $quantity\nLote: $lote',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                SizedBox(
                  width: 100,
                  height: 40,
                  child: CustomButton(
                    text: 'Omitir',
                    onPressed: () => Navigator.of(context).pop(),
                    backgroundColor: AppColors.textSecondary,
                  ),
                ),
                SizedBox(
                  width: 100,
                  height: 40,
                  child: CustomButton(
                    text: 'WhatsApp',
                    onPressed: () => _showWhatsAppReturnDialog(
                        devolucionId, productName, quantity, lote, reason),
                    backgroundColor: Color(0xFF25D366), // Verde de WhatsApp
                    icon: Icons.chat,
                  ),
                ),
                SizedBox(
                  width: 140,
                  height: 40,
                  child: CustomButton(
                    text: 'Configuración',
                    onPressed: PrinterService.isConnected
                        ? null
                        : () {
                            Navigator.of(context).pop();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const PrinterScreen(),
                              ),
                            );
                          },
                    backgroundColor: AppColors.secondary,
                    icon: Icons.settings,
                  ),
                ),
                SizedBox(
                  width: 120,
                  height: 40,
                  child: CustomButton(
                    text: 'Imprimir',
                    onPressed: PrinterService.isConnected
                        ? () => _printBothReturnTicketsFromDialog(
                            devolucionId, productName, quantity, lote, reason)
                        : null,
                    backgroundColor: AppColors.success,
                    icon: Icons.print,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _printReturnTicket(String devolucionId, String productName,
      int quantity, String lote, String reason) async {
    final ticketContent = PrinterService.generateReturnTicket(
      devolucionId: devolucionId,
      productName: productName,
      quantity: quantity,
      lote: lote,
      reason: reason,
      cliente: _client,
      observaciones: 'Devolución registrada desde la app móvil',
    );

    final success = await PrinterService.printTicket(ticketContent);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Ticket de devolución impreso correctamente'
                : 'Error al imprimir ticket de devolución',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: success ? AppColors.success : AppColors.error,
        ),
      );
    }
  }

  Future<void> _printBothReturnTicketsFromDialog(String devolucionId,
      String productName, int quantity, String lote, String reason) async {
    Navigator.of(context).pop(); // Cerrar diálogo primero
    await _printBothReturnTickets(
        devolucionId, productName, quantity, lote, reason);
  }

  Future<void> _printBothReturnTickets(String devolucionId, String productName,
      int quantity, String lote, String reason) async {
    bool allPrintingSuccessful = true;

    // Imprimir ticket de devolución
    final returnTicketContent = PrinterService.generateReturnTicket(
      devolucionId: devolucionId,
      productName: productName,
      quantity: quantity,
      lote: lote,
      reason: reason,
      cliente: _client,
      observaciones:
          'Devolución registrada desde la app móvil\n--- TICKET DEVOLUCIÓN ---',
    );

    final returnSuccess = await PrinterService.printTicket(returnTicketContent);
    if (!returnSuccess) allPrintingSuccessful = false;

    // Esperar un momento entre impresiones
    if (returnSuccess) {
      await Future.delayed(const Duration(seconds: 3));

      // Imprimir ticket de cambio
      final exchangeTicketContent = PrinterService.generateExchangeTicket(
        devolucionId: devolucionId,
        productName: productName,
        quantity: quantity,
        lote: 'NUEVO-$lote',
        cliente: _client,
        observaciones:
            'Producto de cambio por devolución\n--- TICKET CAMBIO ---',
      );

      final exchangeSuccess =
          await PrinterService.printTicket(exchangeTicketContent);
      if (!exchangeSuccess) allPrintingSuccessful = false;
    }

    if (mounted) {
      String message = allPrintingSuccessful
          ? 'Tickets de devolución y cambio impresos correctamente'
          : 'Error al imprimir uno o ambos tickets';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message, style: GoogleFonts.poppins()),
          backgroundColor:
              allPrintingSuccessful ? AppColors.success : AppColors.error,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  Future<void> _showStockDialog() async {
    if (_loadingProducts) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Cargando productos...', style: GoogleFonts.poppins()),
          backgroundColor: AppColors.info,
        ),
      );
      return;
    }

    final rootContext = context;
    final formKey = GlobalKey<FormState>();
    String? selectedProductId;
    String? selectedProductName;
    String? selectedLoteId;
    String? selectedLoteNumero;
    int cantidad = 0;
    File? stockPhoto;
    final observacionesController = TextEditingController();

    // Cargar lista completa de productos (para stock) y lotes disponibles
    final allProducts = await ProductService.fetchAllProductsUnfiltered();
    final lotes = await ProductService.fetchLotesDisponibles();
    print('🔍 [STOCK DEBUG] Lotes cargados del API: ${lotes.length}');
    for (var lote in lotes) {
      print(
          '🔍 [STOCK DEBUG] - Lote: ${lote['numero_lote']} (ID: ${lote['id']}, Producto: ${lote['id_producto']})');
    }

    await showDialog(
      context: rootContext,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(
            'Registrar Stock del Cliente',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Producto
                    Text('Producto',
                        style:
                            GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: selectedProductId,
                      isExpanded: true,
                      items: allProducts.map<DropdownMenuItem<String>>((p) {
                        return DropdownMenuItem(
                          value: p.id,
                          child: Text(
                              '${p.name} (\$${p.price.toStringAsFixed(2)})'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          selectedProductId = value;
                          final product = value != null
                              ? ProductService.getProductById(value)
                              : null;
                          selectedProductName = product?.name;
                          selectedLoteId = null;
                          selectedLoteNumero = null;
                        });
                      },
                      validator: (value) =>
                          value == null ? 'Selecciona un producto' : null,
                    ),

                    const SizedBox(height: 16),

                    // Lote
                    if (selectedProductId != null) ...[
                      Text('Número de Lote',
                          style:
                              GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      TextFormField(
                        onChanged: (value) {
                          setDialogState(() {
                            // Para stock de cliente, permitir cualquier lote sin validación
                            selectedLoteNumero = value.trim();
                            print(
                                '📦 [STOCK] Lote ingresado: "$selectedLoteNumero"');
                          });
                        },
                        decoration: InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Ej. 004-23-25',
                          helperText: 'Escribe cualquier número de lote',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Ingresa el número de lote';
                          }
                          return null;
                        },
                      ),

                      // No mostrar información del lote para stock libre
                      if (false) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: Colors.green),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.check_circle,
                                  color: Colors.green, size: 16),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Lote: ${selectedLoteNumero}',
                                  style: GoogleFonts.poppins(
                                      fontSize: 12, color: Colors.green[700]),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),
                    ],

                    // Cantidad
                    Text('Cantidad',
                        style:
                            GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        CustomButton(
                          text: '-',
                          onPressed: () {
                            setDialogState(() {
                              if (cantidad > 0) cantidad--;
                            });
                          },
                          width: 50,
                          height: 40,
                          backgroundColor: AppColors.error,
                        ),
                        const SizedBox(width: 12),
                        Text('$cantidad',
                            style: GoogleFonts.poppins(
                                fontSize: 18, fontWeight: FontWeight.w600)),
                        const SizedBox(width: 12),
                        CustomButton(
                          text: '+',
                          onPressed: () {
                            setDialogState(() {
                              cantidad++;
                            });
                          },
                          width: 50,
                          height: 40,
                          backgroundColor: AppColors.success,
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Observaciones
                    Text('Observaciones (opcional)',
                        style:
                            GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: observacionesController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Ej. Stock inicial del día',
                      ),
                      maxLines: 2,
                    ),

                    const SizedBox(height: 16),

                    // Foto de evidencia
                    Text('Foto de evidencia (opcional)',
                        style:
                            GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    if (stockPhoto != null) ...[
                      Container(
                        height: 120,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            stockPhoto!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Center(
                                child: Text(
                                  'Error mostrando foto',
                                  style: GoogleFonts.poppins(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    CustomButton(
                      text: stockPhoto != null
                          ? 'Tomar Nueva Foto'
                          : 'Tomar Foto',
                      onPressed: () async {
                        try {
                          print('📸 [STOCK] Iniciando cámara...');
                          final ImagePicker picker = ImagePicker();
                          final XFile? photo = await picker.pickImage(
                            source: ImageSource.camera,
                            imageQuality: 70,
                            maxWidth: 1024,
                            maxHeight: 1024,
                          );

                          if (photo != null) {
                            print('📸 [STOCK] Foto capturada: ${photo.path}');
                            final savedPhoto = await _savePhotoToTemp(photo);
                            if (savedPhoto != null) {
                              setDialogState(() {
                                stockPhoto = savedPhoto;
                              });
                              print('📸 [STOCK] Foto guardada y lista');
                            }
                          } else {
                            print('📸 [STOCK] Usuario canceló la foto');
                          }
                        } catch (e) {
                          print('📸 [STOCK] Error con cámara: $e');
                          if (mounted) {
                            ScaffoldMessenger.of(rootContext).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Error al acceder a la cámara',
                                  style: GoogleFonts.poppins(),
                                ),
                                backgroundColor: AppColors.error,
                              ),
                            );
                          }
                        }
                      },
                      width: double.infinity,
                      height: 40,
                      backgroundColor: AppColors.primary,
                      icon: Icons.camera_alt,
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                stockPhoto
                    ?.delete()
                    .catchError((e) => print('Error borrando foto temp: $e'));
                Navigator.of(dialogContext).pop();
              },
              child: Text('Cancelar',
                  style: GoogleFonts.poppins(color: AppColors.textSecondary)),
            ),
            CustomButton(
              text: 'Guardar Stock',
              onPressed: () async {
                if (formKey.currentState!.validate() &&
                    cantidad > 0 &&
                    selectedProductId != null &&
                    selectedLoteNumero != null &&
                    selectedLoteNumero!.isNotEmpty) {
                  print('📦 [STOCK] Guardando stock...');
                  print('📦 [STOCK] - Lote: $selectedLoteNumero');
                  print('📦 [STOCK] - Cantidad: $cantidad');
                  print('📦 [STOCK] - Foto tomada: ${stockPhoto != null}');

                  // Cerrar el diálogo inmediatamente
                  Navigator.of(rootContext).pop();

                  // Guardar referencia a la foto antes de limpiar la variable
                  final photoToUpload = stockPhoto;

                  // Crear registro de stock en API (en background)
                  _createStockRecord(
                    selectedProductId!,
                    selectedProductName ?? '',
                    '', // No se usa loteId en stock libre
                    selectedLoteNumero!,
                    cantidad,
                    observacionesController.text.trim(),
                    photoToUpload,
                  ).then((_) {
                    // Limpiar foto temporal después de subir
                    photoToUpload?.delete().catchError(
                        (e) => print('Error borrando foto temp: $e'));
                  });

                  if (mounted) {
                    setState(() {
                      _hasSaleOrClosed = true;
                    });
                    ScaffoldMessenger.of(rootContext).showSnackBar(
                      SnackBar(
                        content: Text('Stock registrado',
                            style: GoogleFonts.poppins()),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  }
                }
              },
              width: 140,
              height: 44,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createStockRecord(
    String productId,
    String productName,
    String loteId,
    String loteNumero,
    int cantidad,
    String observaciones,
    File? photoFile,
  ) async {
    final user = AuthService.currentUser;
    if (user == null) return;

    // Crear registro de stock
    final uri = Uri.parse('${RouteService.baseUrl}?action=stock.guardar');
    final res = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'vendedor_id': int.tryParse(user.id) ?? user.id,
        'cliente_id': int.tryParse(_client.clientId) ?? _client.clientId,
        'numero_lote': loteNumero,
        'cantidad': cantidad,
        'observaciones': observaciones,
      }),
    );

    String? stockId;
    if (res.statusCode == 200) {
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      if (json['status'] == 'success') {
        stockId = json['stock_id']?.toString();
      }
    }

    // Subir imagen si existe
    String? imagenUrl;
    if (photoFile != null) {
      try {
        print('📸 [STOCK] Subiendo imagen...');
        imagenUrl = await RouteService.uploadImage(photoFile);
        print('📸 [STOCK] URL obtenida: $imagenUrl');
      } catch (e) {
        print('📸 [STOCK] Error subiendo imagen: $e');
      }
    }

    // Registrar en historial con imagen si existe
    final zonaId = RouteService.getZoneIdForClient(_client.clientId);
    await RouteService.sendHistorialEvent(
      accion: 'STOCK',
      descripcion: jsonEncode({
        'product_id': productId,
        'product_name': productName,
        'numero_lote': loteNumero,
        'cantidad': cantidad,
        if (observaciones.isNotEmpty) 'observaciones': observaciones,
        if (stockId != null) 'stock_id': stockId,
        if (photoFile != null) 'foto_evidencia': 'Si',
      }),
      imagenUrl: imagenUrl,
      clienteId: int.tryParse(_client.clientId),
      zonaId: zonaId,
      rutaId: RouteService.getRutaIdForClient(_client.clientId),
    );
  }

  Future<File?> _savePhotoToTemp(XFile photo) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final fileName = 'photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final tempPath = path.join(tempDir.path, fileName);

      // Copiar la foto al directorio temporal
      final bytes = await photo.readAsBytes();
      final tempFile = File(tempPath);
      await tempFile.writeAsBytes(bytes);

      print('📸 [FOTO] Guardada en: $tempPath');
      print('📸 [FOTO] Tamaño: ${bytes.length} bytes');

      return tempFile;
    } catch (e) {
      print('📸 [FOTO] Error guardando foto: $e');
      return null;
    }
  }

  Future<void> _markAsClosedAsync() async {
    File? tempPhoto;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(
            'Establecimiento Cerrado',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.store,
                size: 64,
                color: AppColors.warning,
              ),
              const SizedBox(height: 16),
              Text(
                '¿Confirmar que el establecimiento está cerrado?',
                style: GoogleFonts.poppins(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Puedes tomar una foto como evidencia',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              if (tempPhoto != null) ...[
                Container(
                  height: 120,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      tempPhoto!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Center(
                          child: Text(
                            'Error mostrando foto',
                            style: GoogleFonts.poppins(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              CustomButton(
                text: tempPhoto != null ? 'Tomar Nueva Foto' : 'Tomar Foto',
                onPressed: () async {
                  try {
                    print('📸 [CERRADO] Iniciando cámara...');
                    final ImagePicker picker = ImagePicker();
                    final XFile? photo = await picker.pickImage(
                      source: ImageSource.camera,
                      imageQuality: 70,
                      maxWidth: 1024,
                      maxHeight: 1024,
                    );

                    if (photo != null) {
                      print('📸 [CERRADO] Foto capturada: ${photo.path}');
                      final savedPhoto = await _savePhotoToTemp(photo);
                      if (savedPhoto != null) {
                        setDialogState(() {
                          tempPhoto = savedPhoto;
                        });
                        print('📸 [CERRADO] Foto guardada y lista');
                      }
                    } else {
                      print('📸 [CERRADO] Usuario canceló la foto');
                    }
                  } catch (e) {
                    print('📸 [CERRADO] Error con cámara: $e');
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Error al acceder a la cámara',
                            style: GoogleFonts.poppins(),
                          ),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    }
                  }
                },
                width: double.infinity,
                height: 40,
                backgroundColor: AppColors.primary,
                icon: Icons.camera_alt,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                tempPhoto
                    ?.delete()
                    .catchError((e) => print('Error borrando foto temp: $e'));
                Navigator.of(dialogContext).pop();
              },
              child: Text(
                'Cancelar',
                style: GoogleFonts.poppins(color: AppColors.textSecondary),
              ),
            ),
            CustomButton(
              text: 'Confirmar',
              onPressed: () async {
                print('🏪 [CERRADO] Confirmando establecimiento cerrado...');
                print('🏪 [CERRADO] - Foto tomada: ${tempPhoto != null}');

                Navigator.of(dialogContext).pop();

                // Actualizar estado local primero
                setState(() {
                  _photoEvidence = tempPhoto;
                });

                // updateClientVisit ahora maneja todo: historial, imagen y persistencia
                await RouteService.updateClientVisit(
                  _client.clientId,
                  app_route.VisitStatus.closed,
                  notes: tempPhoto != null
                      ? 'Establecimiento cerrado - Foto tomada como evidencia'
                      : 'Establecimiento cerrado - Sin foto',
                  photoUrl: tempPhoto?.path,
                  photoFile: tempPhoto,
                );

                if (mounted) {
                  setState(() {
                    _client =
                        _client.copyWith(status: app_route.VisitStatus.closed);
                    _hasSaleOrClosed = true;
                  });
                  // Al estar cerrado, avanzar automáticamente
                  _completeVisitAndMoveToNext();
                }
              },
              backgroundColor: AppColors.warning,
            ),
          ],
        ),
      ),
    );
  }

  void _cancelVisit() {
    File? tempPhoto;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(
            'Cancelar Visita',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.cancel,
                  size: 64,
                  color: AppColors.error,
                ),
                const SizedBox(height: 16),
                Text(
                  'Motivo de la cancelación:',
                  style: GoogleFonts.poppins(fontSize: 16),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _cancelReasonController,
                  decoration: InputDecoration(
                    hintText:
                        'Ej: Cliente no quiso el producto, horario incorrecto, etc.',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    labelText: 'Especifica el motivo',
                  ),
                  maxLines: 3,
                  onChanged: (value) {
                    setDialogState(
                        () {}); // Actualizar el diálogo cuando cambie el texto
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'Puedes tomar una foto como evidencia',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                if (tempPhoto != null) ...[
                  Container(
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        tempPhoto!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Center(
                            child: Text(
                              'Error mostrando foto',
                              style: GoogleFonts.poppins(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                CustomButton(
                  text: tempPhoto != null ? 'Tomar Nueva Foto' : 'Tomar Foto',
                  onPressed: () async {
                    try {
                      print('📸 [CANCELAR] Iniciando cámara...');
                      final ImagePicker picker = ImagePicker();
                      final XFile? photo = await picker.pickImage(
                        source: ImageSource.camera,
                        imageQuality: 70,
                        maxWidth: 1024,
                        maxHeight: 1024,
                      );

                      if (photo != null) {
                        print('📸 [CANCELAR] Foto capturada: ${photo.path}');
                        final savedPhoto = await _savePhotoToTemp(photo);
                        if (savedPhoto != null) {
                          setDialogState(() {
                            tempPhoto = savedPhoto;
                          });
                          print('📸 [CANCELAR] Foto guardada y lista');
                        }
                      } else {
                        print('📸 [CANCELAR] Usuario canceló la foto');
                      }
                    } catch (e) {
                      print('📸 [CANCELAR] Error con cámara: $e');
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Error al acceder a la cámara',
                              style: GoogleFonts.poppins(),
                            ),
                            backgroundColor: AppColors.error,
                          ),
                        );
                      }
                    }
                  },
                  width: double.infinity,
                  height: 40,
                  backgroundColor: AppColors.primary,
                  icon: Icons.camera_alt,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                tempPhoto
                    ?.delete()
                    .catchError((e) => print('Error borrando foto temp: $e'));
                Navigator.of(dialogContext).pop();
              },
              child: Text(
                'Cancelar',
                style: GoogleFonts.poppins(color: AppColors.textSecondary),
              ),
            ),
            CustomButton(
              text: 'Confirmar',
              onPressed: _cancelReasonController.text.isNotEmpty
                  ? () async {
                      print(
                          '❌ [CANCELAR] Cancelando visita: ${_cancelReasonController.text}');
                      print('❌ [CANCELAR] - Foto tomada: ${tempPhoto != null}');

                      Navigator.of(dialogContext).pop();

                      // updateClientVisit ahora maneja todo: historial, imagen y persistencia
                      await RouteService.updateClientVisit(
                        _client.clientId,
                        app_route.VisitStatus.cancelled,
                        notes: tempPhoto != null
                            ? '${_cancelReasonController.text} - Foto tomada como evidencia'
                            : _cancelReasonController.text,
                        photoUrl: tempPhoto?.path,
                        photoFile: tempPhoto,
                      );

                      if (mounted) {
                        Navigator.of(context).pop({
                          'status': 'cancelled',
                          'message':
                              'Visita cancelada: ${_cancelReasonController.text} - Pasando al siguiente cliente',
                          'color': 'error',
                        });
                      }
                    }
                  : null,
              backgroundColor: AppColors.error,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showReturnDialog() async {
    final rootContext = context;
    final formKey = GlobalKey<FormState>();
    String? selectedProductId;
    String? selectedProductName;
    String? selectedDeliveredProductId;
    String? selectedDeliveredProductName;
    int quantity = 0;
    final lotController = TextEditingController();
    final reasonController = TextEditingController();
    File? returnPhoto;

    await showDialog(
      context: rootContext,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(
            'Registrar Cambio',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Producto devuelto (recibido)
                    Text('Producto devuelto (recibido)',
                        style:
                            GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: selectedProductId,
                      isExpanded: true,
                      items: _products.map<DropdownMenuItem<String>>((p) {
                        return DropdownMenuItem(
                          value: p.id,
                          child: Text(
                              '${p.name} (\$${p.price.toStringAsFixed(2)})'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          selectedProductId = value;
                          final product = value != null
                              ? ProductService.getProductById(value)
                              : null;
                          selectedProductName = product?.name;
                        });
                      },
                      validator: (value) => value == null
                          ? 'Selecciona el producto devuelto'
                          : null,
                    ),

                    const SizedBox(height: 16),

                    // Producto entregado (del vehículo)
                    Text('Producto entregado (del vehículo)',
                        style:
                            GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: selectedDeliveredProductId,
                      isExpanded: true,
                      items: _products.map<DropdownMenuItem<String>>((p) {
                        return DropdownMenuItem(
                          value: p.id,
                          child: Text(
                              '${p.name}  ·  Disp: ${p.availableUnits ?? 0}'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          selectedDeliveredProductId = value;
                          final product = value != null
                              ? ProductService.getProductById(value)
                              : null;
                          selectedDeliveredProductName = product?.name;
                        });
                      },
                      validator: (value) => value == null
                          ? 'Selecciona el producto que entregarás'
                          : null,
                    ),

                    const SizedBox(height: 16),

                    // Cantidad
                    Text('Cantidad',
                        style:
                            GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        CustomButton(
                          text: '-',
                          onPressed: () {
                            setDialogState(() {
                              if (quantity > 0) quantity--;
                            });
                          },
                          width: 50,
                          height: 40,
                          backgroundColor: AppColors.error,
                        ),
                        const SizedBox(width: 12),
                        Text('$quantity',
                            style: GoogleFonts.poppins(
                                fontSize: 18, fontWeight: FontWeight.w600)),
                        const SizedBox(width: 12),
                        CustomButton(
                          text: '+',
                          onPressed: () {
                            setDialogState(() {
                              quantity++;
                            });
                          },
                          width: 50,
                          height: 40,
                          backgroundColor: AppColors.success,
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Lote
                    Text('Lote',
                        style:
                            GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: lotController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Ej. LOTE-1234',
                      ),
                      validator: (value) => (value == null || value.isEmpty)
                          ? 'Ingresa el lote'
                          : null,
                    ),

                    const SizedBox(height: 16),

                    // Motivo (opcional)
                    Text('Motivo (opcional)',
                        style:
                            GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: reasonController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Describe el motivo (caducado, dañado, etc.)',
                      ),
                      maxLines: 2,
                    ),

                    const SizedBox(height: 16),

                    // Foto evidencia
                    Text('Foto de evidencia',
                        style:
                            GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 120,
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: returnPhoto == null
                                ? Center(
                                    child: Text(
                                      'Sin foto',
                                      style: GoogleFonts.poppins(
                                          color: AppColors.textSecondary),
                                    ),
                                  )
                                : ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.file(returnPhoto!,
                                        fit: BoxFit.cover),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        CustomButton(
                          text: 'Tomar Foto',
                          onPressed: () async {
                            try {
                              print(
                                  '📸 [DEVOLUCIÓN] Iniciando captura de foto...');
                              final picker = ImagePicker();
                              final xfile = await picker.pickImage(
                                source: ImageSource.camera,
                                imageQuality: 70,
                                maxWidth: 1024,
                                maxHeight: 1024,
                              );
                              if (xfile != null) {
                                print(
                                    '📸 [DEVOLUCIÓN] Foto tomada: ${xfile.path}');
                                final savedPhoto =
                                    await _savePhotoToTemp(xfile);
                                if (savedPhoto != null) {
                                  setDialogState(() {
                                    returnPhoto = savedPhoto;
                                  });
                                  print(
                                      '📸 [DEVOLUCIÓN] Foto guardada en temp y lista');
                                  print(
                                      '📸 [DEVOLUCIÓN] returnPhoto.path: ${returnPhoto?.path}');
                                } else {
                                  print(
                                      '📸 [DEVOLUCIÓN] Error guardando foto en temp');
                                }
                              } else {
                                print(
                                    '📸 [DEVOLUCIÓN] No se tomó foto (xfile es null)');
                              }
                            } catch (e) {
                              print('📸 [DEVOLUCIÓN] Error tomando foto: $e');
                              if (mounted) {
                                ScaffoldMessenger.of(rootContext).showSnackBar(
                                  SnackBar(
                                    content: Text('Error al tomar foto: $e',
                                        style: GoogleFonts.poppins()),
                                    backgroundColor: AppColors.error,
                                  ),
                                );
                              }
                            }
                          },
                          width: 120,
                          height: 44,
                          backgroundColor: AppColors.primary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text('Cancelar',
                  style: GoogleFonts.poppins(color: AppColors.textSecondary)),
            ),
            CustomButton(
              text: 'Guardar',
              onPressed: () async {
                print('💾 [DEVOLUCIÓN] Intentando guardar...');
                print(
                    '💾 [DEVOLUCIÓN] - Form valid: ${formKey.currentState?.validate()}');
                print(
                    '💾 [DEVOLUCIÓN] - Quantity > 0: ${quantity > 0} (quantity: $quantity)');
                print(
                    '💾 [DEVOLUCIÓN] - Product selected: ${selectedProductId != null} (id: $selectedProductId)');
                print('💾 [DEVOLUCIÓN] - Photo taken: ${returnPhoto != null}');

                if (formKey.currentState!.validate() &&
                    quantity > 0 &&
                    selectedProductId != null &&
                    selectedDeliveredProductId != null) {
                  // La foto ahora es opcional
                  if (returnPhoto == null) {
                    print(
                        '💾 [DEVOLUCIÓN] ⚠️ Sin foto, pero continuando (opcional)');
                  }
                  print(
                      '💾 [DEVOLUCIÓN] ✅ Todas las validaciones pasaron, guardando...');
                  FocusScope.of(rootContext).unfocus();
                  // Cerrar el diálogo primero para que no quede abierto
                  Navigator.of(dialogContext).pop();
                  // Registrar CAMBIO en API
                  print('💾 [CAMBIO] Llamando _createCambio con:');
                  print('💾 [CAMBIO] - Devuelto: $selectedProductId');
                  print('💾 [CAMBIO] - Entregado: $selectedDeliveredProductId');
                  print('💾 [DEVOLUCIÓN] - Quantity: $quantity');
                  print('💾 [DEVOLUCIÓN] - Lote: ${lotController.text.trim()}');
                  print(
                      '💾 [DEVOLUCIÓN] - Reason: ${reasonController.text.trim()}');
                  print('💾 [DEVOLUCIÓN] - Photo path: ${returnPhoto?.path}');
                  await _createCambio(
                    selectedDeliveredProductId!,
                    selectedDeliveredProductName ?? '',
                    quantity,
                    lotController.text.trim(),
                    reasonController.text.trim().isEmpty
                        ? null
                        : reasonController.text.trim(),
                    returnPhoto?.path,
                  );

                  RouteService.addReturnItem(
                    _client.clientId,
                    productId: selectedDeliveredProductId!,
                    productName: selectedDeliveredProductName ?? '',
                    quantity: quantity,
                    lot: lotController.text.trim(),
                    reason: reasonController.text.trim().isEmpty
                        ? null
                        : reasonController.text.trim(),
                    photoUrl: returnPhoto?.path,
                  );
                  setState(() {
                    _client = RouteService.getTodayRoute()
                        .clients
                        .firstWhere((c) => c.clientId == _client.clientId);
                    _hasSaleOrClosed = true;
                  });
                  // Reducir disponibilidad local para ventas
                  ProductService.decrementAvailableUnits(
                      selectedDeliveredProductId!, quantity);
                  ScaffoldMessenger.of(rootContext).showSnackBar(
                    SnackBar(
                      content: Text('Cambio registrado',
                          style: GoogleFonts.poppins()),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              },
              width: 120,
              height: 44,
            ),
          ],
        ),
      ),
    );

    // No disponer controladores locales aquí para evitar uso tras rebuild inmediato del diálogo
    // Se liberarán cuando no existan más referencias.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Visita al Cliente',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Información del cliente
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: AppColors.cardShadows,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _client.clientName,
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 18,
                              ),
                            ),
                            Text(
                              _client.businessName,
                              style: GoogleFonts.poppins(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                            if (_client.estimatedTime != null) ...[
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.access_time,
                                      size: 16, color: AppColors.textSecondary),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Hora estimada: ${_client.estimatedTime}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.location_on,
                          color: AppColors.textSecondary, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _client.address,
                          style: GoogleFonts.poppins(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.phone,
                          color: AppColors.textSecondary, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        _client.phone,
                        style: GoogleFonts.poppins(fontSize: 14),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Estado de la visita
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _getStatusColor(_client.status).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _getStatusColor(_client.status)),
              ),
              child: Column(
                children: [
                  Text(
                    'Estado de la Visita',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getStatusColor(_client.status),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _getStatusText(_client.status),
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  if (_client.arrivalTime != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Llegada: ${_client.arrivalTime}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Acciones según el estado
            if (_client.status == app_route.VisitStatus.pending) ...[
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'Llegué al Cliente',
                      onPressed: () async {
                        await RouteService.updateClientVisit(
                          _client.clientId,
                          app_route.VisitStatus.inProgress,
                        );
                        setState(() {
                          _client = _client.copyWith(
                              status: app_route.VisitStatus.inProgress);
                        });
                      },
                      width: double.infinity,
                      height: 50,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      text: 'Ver ruta en el mapa',
                      onPressed: _openMapsRoute,
                      width: double.infinity,
                      height: 50,
                      backgroundColor: AppColors.info,
                      icon: Icons.map,
                    ),
                  ),
                ],
              ),
            ] else if (_client.status == app_route.VisitStatus.inProgress) ...[
              CustomButton(
                text: 'Stock',
                onPressed: _showStockDialog,
                width: double.infinity,
                height: 50,
                backgroundColor: AppColors.secondary,
                icon: Icons.inventory,
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: 'Registrar Cambio',
                onPressed: _showReturnDialog,
                width: double.infinity,
                height: 50,
                backgroundColor: AppColors.info,
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: 'Vender Tostadas',
                onPressed: _showSalesDialog,
                width: double.infinity,
                height: 50,
                backgroundColor: AppColors.success,
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: 'Establecimiento Cerrado',
                onPressed: _markAsClosedAsync,
                width: double.infinity,
                height: 50,
                backgroundColor: AppColors.warning,
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: 'Cancelar Visita',
                onPressed: _cancelVisit,
                width: double.infinity,
                height: 50,
                backgroundColor: AppColors.error,
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: 'Pasar al Siguiente Cliente',
                onPressed:
                    _hasSaleOrClosed ? _completeVisitAndMoveToNext : null,
                width: double.infinity,
                height: 50,
                backgroundColor: AppColors.primary,
                icon: Icons.arrow_forward,
              ),
            ] else if (_client.status == app_route.VisitStatus.completed) ...[
              // Visita ya completada - solo mostrar información
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.success),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 48,
                      color: AppColors.success,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Visita Completada',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        color: AppColors.success,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Esta visita ya fue procesada y no se puede modificar.',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (_client.sales.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Venta registrada: \$${_client.sales.fold(0.0, (sum, sale) => sum + sale.total).toStringAsFixed(2)}',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ] else if (_client.status == app_route.VisitStatus.cancelled) ...[
              // Visita cancelada - solo mostrar información
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.error),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.cancel,
                      size: 48,
                      color: AppColors.error,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Visita Cancelada',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        color: AppColors.error,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Esta visita fue cancelada y no se puede modificar.',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (_client.notes != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Motivo: ${_client.notes}',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ] else if (_client.status == app_route.VisitStatus.closed) ...[
              // Establecimiento cerrado - solo mostrar información
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.warning),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.store,
                      size: 48,
                      color: AppColors.warning,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Establecimiento Cerrado',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        color: AppColors.warning,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Este establecimiento fue marcado como cerrado.',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Botón de regreso
            // CustomButton(
            //   text: 'Regresar a Mi Ruta',
            //   onPressed: () {
            //     Navigator.of(context).pop();
            //   },
            //   width: double.infinity,
            //   height: 50,
            //   backgroundColor: AppColors.secondary,
            // ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(app_route.VisitStatus status) {
    switch (status) {
      case app_route.VisitStatus.pending:
        return AppColors.warning;
      case app_route.VisitStatus.inProgress:
        return AppColors.primary;
      case app_route.VisitStatus.completed:
        return AppColors.success;
      case app_route.VisitStatus.cancelled:
        return AppColors.error;
      case app_route.VisitStatus.closed:
        return AppColors.textSecondary;
    }
  }

  String _getStatusText(app_route.VisitStatus status) {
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

  void _showWhatsAppReturnDialog(String devolucionId, String productName,
      int quantity, String lote, String reason) {
    final TextEditingController phoneController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Enviar Ticket de Cambio por WhatsApp',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.chat,
                color: Color(0xFF25D366),
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                'Ingresa el número de WhatsApp del cliente',
                style: GoogleFonts.poppins(fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Número de WhatsApp',
                  hintText: '8112345678',
                  prefixText: '+52 ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Icons.phone),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa un número';
                  }
                  if (value.length < 10) {
                    return 'Número inválido';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              phoneController.dispose();
              Navigator.of(dialogContext).pop();
            },
            child: Text(
              'Cancelar',
              style: GoogleFonts.poppins(color: AppColors.textSecondary),
            ),
          ),
          CustomButton(
            text: 'Enviar',
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                Navigator.of(dialogContext).pop();
                await _sendReturnTicketToWhatsApp(
                  phoneController.text,
                  devolucionId,
                  productName,
                  quantity,
                  lote,
                  reason,
                );
                phoneController.dispose();
              }
            },
            width: 100,
            height: 36,
            backgroundColor: Color(0xFF25D366),
            icon: Icons.send,
          ),
        ],
      ),
    );
  }

  Future<void> _sendReturnTicketToWhatsApp(
    String phone,
    String devolucionId,
    String productName,
    int quantity,
    String lote,
    String reason,
  ) async {
    try {
      // Limpiar número de teléfono y asegurar formato internacional
      String cleanPhone = phone.replaceAll(RegExp(r'[^\\d]'), '');
      if (!cleanPhone.startsWith('52')) {
        cleanPhone = '52$cleanPhone';
      }

      // Generar el contenido del ticket usando el mismo método que la impresión
      final ticketContent = PrinterService.generateReturnTicket(
        devolucionId: devolucionId,
        productName: productName,
        quantity: quantity,
        lote: lote,
        reason: reason,
        cliente: _client,
      );

      // Crear mensaje con el ticket como texto
      final message =
          'Ticket de cambio #$devolucionId - Tostadas Los Pericos\n\n$ticketContent';

      // Abrir WhatsApp con el número específico y el mensaje
      final whatsappUrl =
          'https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}';

      if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
        await launchUrl(Uri.parse(whatsappUrl));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Ticket de cambio enviado a WhatsApp.',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Color(0xFF25D366),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'No se pudo abrir WhatsApp. Asegúrate de tenerlo instalado.',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ [WHATSAPP] Error al enviar ticket de cambio por WhatsApp: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error al enviar ticket de cambio por WhatsApp: ${e.toString()}',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
}
