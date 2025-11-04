import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/route.dart' as app_route;
import '../models/client.dart';
import '../services/route_service.dart';
import '../services/product_service.dart';
import '../utils/colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import 'aperturador_sale_screen.dart';

class AperturadorScreen extends StatefulWidget {
  const AperturadorScreen({super.key});

  @override
  State<AperturadorScreen> createState() => _AperturadorScreenState();
}

class _AperturadorScreenState extends State<AperturadorScreen> {
  List<app_route.RouteClient> _clients = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadClients();
  }

  void _loadClients() {
    setState(() {
      _clients = RouteService.getAperturadorClients();
    });
  }

  void _showRegisterClientDialog() {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final businessNameController = TextEditingController();
    final streetController = TextEditingController();
    final numberController = TextEditingController();
    final colonyController = TextEditingController();
    final municipalityController = TextEditingController();
    final stateController = TextEditingController();
    final postalCodeController = TextEditingController();
    final phoneController = TextEditingController();
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              'Registrar Nuevo Cliente',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            content: SizedBox(
              width: double.maxFinite,
              height: 500,
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    children: [
                      CustomTextField(
                        controller: nameController,
                        label: 'Nombre del Contacto',
                        icon: Icons.person,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Ingresa el nombre del contacto';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: businessNameController,
                        label: 'Nombre del Negocio',
                        icon: Icons.store,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Ingresa el nombre del negocio';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Dirección
                      Text(
                        'Dirección',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: CustomTextField(
                              controller: streetController,
                              label: 'Calle',
                              icon: Icons.location_on,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Ingresa la calle';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 1,
                            child: CustomTextField(
                              controller: numberController,
                              label: 'Número',
                              icon: Icons.home,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Ingresa el número';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      CustomTextField(
                        controller: colonyController,
                        label: 'Colonia',
                        icon: Icons.location_city,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Ingresa la colonia';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: municipalityController,
                              label: 'Municipio',
                              icon: Icons.location_city,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Ingresa el municipio';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: CustomTextField(
                              controller: stateController,
                              label: 'Estado',
                              icon: Icons.map,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Ingresa el estado';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: postalCodeController,
                              label: 'Código Postal',
                              icon: Icons.markunread_mailbox,
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Ingresa el CP';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: CustomTextField(
                              controller: phoneController,
                              label: 'Teléfono',
                              icon: Icons.phone,
                              keyboardType: TextInputType.phone,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Ingresa el teléfono';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      CustomTextField(
                        controller: notesController,
                        label: 'Notas (Opcional)',
                        icon: Icons.note,
                        maxLines: 2,
                      ),
                    ],
                  ),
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
                text: 'Registrar y Vender',
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    final newClient = Client(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      name: nameController.text,
                      businessName: businessNameController.text,
                      street: streetController.text,
                      number: numberController.text,
                      colony: colonyController.text,
                      municipality: municipalityController.text,
                      state: stateController.text,
                      postalCode: postalCodeController.text,
                      phone: phoneController.text,
                      latitude: 19.4326,
                      longitude: -99.1332,
                      notes:
                          notesController.text.isNotEmpty
                              ? notesController.text
                              : '',
                      isActive: true,
                    );

                    RouteService.registerNewClient(newClient);
                    Navigator.of(context).pop();
                    _loadClients();

                    // Ir inmediatamente a la venta con el nuevo cliente
                    final newRouteClient = _clients.last;
                    _visitClient(newRouteClient);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Cliente registrado - Iniciando venta',
                          style: GoogleFonts.poppins(),
                        ),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  }
                },
                width: 120,
                height: 40,
              ),
            ],
          ),
    );
  }

  void _visitClient(app_route.RouteClient client) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (context) => AperturadorSaleScreen(client: client),
          ),
        )
        .then((_) {
          // Actualizar la lista cuando regrese
          _loadClients();
        });
  }

  @override
  Widget build(BuildContext context) {
    final stats = RouteService.getAperturadorStats();
    final totalClients = stats['totalClients'] as int;
    final completedSales = stats['completedSales'] as int;
    final totalRevenue = stats['totalRevenue'] as double;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Los Pericos - Panel de Aperturador',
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
            // Estadísticas
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: AppColors.cardShadows,
              ),
              child: Column(
                children: [
                  Text(
                    'Mis Ventas de Hoy',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Clientes Visitados',
                          totalClients.toString(),
                          AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          'Ventas Completadas',
                          completedSales.toString(),
                          AppColors.success,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.success),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Ingresos Totales',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          '\$${totalRevenue.toStringAsFixed(2)}',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 20,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Botón principal para registrar y vender
            CustomButton(
              text: 'Registrar Cliente y Vender',
              onPressed: _showRegisterClientDialog,
              width: double.infinity,
              height: 50,
              backgroundColor: AppColors.success,
              icon: Icons.person_add,
            ),

            const SizedBox(height: 24),

            // Lista de clientes visitados hoy
            if (_clients.isNotEmpty) ...[
              Text(
                'Clientes Visitados Hoy',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 12),
              ..._clients.map((client) => _buildClientCard(client)),
            ] else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: AppColors.cardShadows,
                ),
                child: Column(
                  children: [
                    Icon(Icons.store, size: 64, color: AppColors.textSecondary),
                    const SizedBox(height: 16),
                    Text(
                      'No hay clientes visitados hoy',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Registra tu primer cliente para comenzar a vender',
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
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 20,
              color: color,
            ),
          ),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClientCard(app_route.RouteClient client) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _getStatusColor(client.status), width: 2),
        boxShadow: AppColors.cardShadows,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Center(
            child: Text(
              '${client.order}',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
        title: Text(
          client.businessName,
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              client.clientName,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              client.address,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (client.sales.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Venta: \$${client.sales.fold(0.0, (sum, sale) => sum + sale.total).toStringAsFixed(2)}',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.success,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: _getStatusColor(client.status).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                RouteService.getStatusText(client.status),
                style: GoogleFonts.poppins(
                  fontSize: 8,
                  fontWeight: FontWeight.w600,
                  color: _getStatusColor(client.status),
                ),
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              icon: Icon(
                client.status == app_route.VisitStatus.completed
                    ? Icons.check_circle
                    : Icons.shopping_cart,
                color:
                    client.status == app_route.VisitStatus.completed
                        ? AppColors.success
                        : AppColors.primary,
                size: 20,
              ),
              onPressed: () => _visitClient(client),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
          ],
        ),
        onTap: () => _visitClient(client),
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
}
