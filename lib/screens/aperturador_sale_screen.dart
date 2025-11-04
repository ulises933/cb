import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/route.dart' as app_route;
import '../services/route_service.dart';
import '../services/product_service.dart';
import '../models/product.dart';
import '../utils/colors.dart';
import '../widgets/custom_button.dart';

class AperturadorSaleScreen extends StatefulWidget {
  final app_route.RouteClient client;

  const AperturadorSaleScreen({super.key, required this.client});

  @override
  State<AperturadorSaleScreen> createState() => _AperturadorSaleScreenState();
}

class _AperturadorSaleScreenState extends State<AperturadorSaleScreen> {
  Map<String, int> _productQuantities = {};
  String _paymentMethod = 'Efectivo';
  double _amountPaid = 0.0;
  final TextEditingController _amountPaidController = TextEditingController();
  bool _loadingProducts = true;
  List<Product> _products = [];

  @override
  void initState() {
    super.initState();
    _initProducts();
  }

  Future<void> _initProducts() async {
    final items = await ProductService.getAllProducts();
    setState(() {
      _products = items;
      for (var product in _products) {
        _productQuantities[product.id] = 0;
      }
      _loadingProducts = false;
    });
  }

  @override
  void dispose() {
    _amountPaidController.dispose();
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

  void _showSalesDialog() {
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
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(
                                    12,
                                  ),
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
                    items: ['Efectivo', 'Tarjeta', 'Transferencia'].map((
                      method,
                    ) {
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
                                fontWeight: FontWeight.w600,
                              ),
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
                style: GoogleFonts.poppins(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            CustomButton(
              text: 'Completar Venta',
              onPressed: _totalAmount > 0 ? _completeSale : null,
              width: 120,
              height: 40,
            ),
          ],
        ),
      ),
    );
  }

  void _completeSale() {
    // Crear la venta
    final sales = <app_route.Sale>[];
    for (var entry in _productQuantities.entries) {
      if (entry.value > 0) {
        final product = ProductService.getProductById(entry.key);
        if (product != null) {
          sales.add(
            app_route.Sale(
              productId: product.id,
              productName: product.name,
              quantity: entry.value,
              price: product.price,
              total: product.price * entry.value,
              notes: 'Pago: $_paymentMethod',
            ),
          );
        }
      }
    }

    // Descontar del inventario disponible
    for (var sale in sales) {
      ProductService.decrementAvailableUnits(sale.productId, sale.quantity);
      print(
          '📦 [VENTA APERTURADOR] Descontado: ${sale.quantity} unidades de ${sale.productName}');
    }

    // Completar la venta del aperturador
    RouteService.completeAperturadorSale(widget.client.clientId, sales);

    Navigator.of(context).pop(); // Cerrar diálogo
    Navigator.of(context).pop(); // Volver a la pantalla anterior

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Venta completada: \$${_totalAmount.toStringAsFixed(2)} - Cliente marcado como completado',
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Venta - ${widget.client.businessName}',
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
                        child: Icon(Icons.store, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.client.businessName,
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 18,
                              ),
                            ),
                            Text(
                              widget.client.clientName,
                              style: GoogleFonts.poppins(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        color: AppColors.textSecondary,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.client.address,
                          style: GoogleFonts.poppins(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.phone,
                        color: AppColors.textSecondary,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.client.phone,
                        style: GoogleFonts.poppins(fontSize: 14),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Estado de la venta
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary),
              ),
              child: Column(
                children: [
                  Text(
                    'Estado de la Venta',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Pendiente',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Botón para vender
            CustomButton(
              text: 'Iniciar Venta',
              onPressed: _showSalesDialog,
              width: double.infinity,
              height: 50,
              backgroundColor: AppColors.success,
              icon: Icons.shopping_cart,
            ),
          ],
        ),
      ),
    );
  }
}
