import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/route.dart' as app_route;
import '../services/route_service.dart';
import '../utils/colors.dart';
import '../widgets/custom_button.dart';
import 'route_detail_screen.dart';
import 'client_visit_screen.dart';
import 'printer_screen.dart';
import '../services/printer_service.dart';

class VendedorScreen extends StatefulWidget {
  const VendedorScreen({super.key});

  @override
  State<VendedorScreen> createState() => _VendedorScreenState();
}

class _VendedorScreenState extends State<VendedorScreen> {
  app_route.Route? _currentRoute;
  int _currentClientIndex = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadRoute();
  }

  void _loadRoute() async {
    setState(() {
      _isLoading = true;
    });
    await RouteService.loadTodayRouteFromApi();
    setState(() {
      _currentRoute = RouteService.getTodayRoute();
      _currentClientIndex = _getNextPendingClientIndex();
      _isLoading = false;
    });
    // Iniciar refresco periódico (cada 5 minutos) usando un Timer único
    _startAutoRefresh();
  }

  Timer? _refreshTimer;
  void _startAutoRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(minutes: 1), (_) async {
      await RouteService.loadTodayRouteFromApi();
      if (!mounted) return;
      setState(() {
        _currentRoute = RouteService.getTodayRoute();
        _currentClientIndex = _getNextPendingClientIndex();
      });
      // ignore: avoid_print
      print(
          '[Auto-refresh] Ruta actualizada - ${_currentRoute!.clients.length} clientes');
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  int _getNextPendingClientIndex() {
    if (_currentRoute == null) return 0;
    // 1) Si hay alguno EN_CURSO, ese es el actual
    for (int i = 0; i < _currentRoute!.clients.length; i++) {
      if (_currentRoute!.clients[i].status ==
          app_route.VisitStatus.inProgress) {
        return i;
      }
    }
    // 2) Si no, buscar el primero PENDIENTE en orden
    for (int i = 0; i < _currentRoute!.clients.length; i++) {
      if (_currentRoute!.clients[i].status == app_route.VisitStatus.pending) {
        return i;
      }
    }
    // 3) Si no hay pendientes ni en curso, no hay siguiente
    return -1;
  }

  void _startRoute() {
    setState(() {
      _isLoading = true;
    });

    RouteService.startRoute();

    setState(() {
      _isLoading = false;
      _currentRoute = RouteService.getTodayRoute();
      _currentClientIndex = _getNextPendingClientIndex();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '¡Ruta iniciada! Comenzando con el cliente ${_currentClientIndex + 1}',
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _onClientVisitCompleted() {
    // Pasar al siguiente cliente pendiente en orden secuencial
    setState(() {
      _currentRoute = RouteService.getTodayRoute();
      _currentClientIndex = _getNextPendingClientIndex();
    });

    // Si no hay más clientes pendientes, mostrar mensaje de ruta completada
    if (_currentClientIndex == -1) {
      _showRouteCompletedDialog();
    }
  }

  void _showRouteCompletedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(
          '¡Ruta Completada!',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, size: 64, color: AppColors.success),
            const SizedBox(height: 16),
            Text(
              'Has visitado todos los clientes de hoy en el orden correcto.',
              style: GoogleFonts.poppins(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Puedes revisar los detalles de la ruta.',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          CustomButton(
            text: 'Ver Detalles',
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) =>
                      RouteDetailScreen(route: _currentRoute!),
                ),
              );
            },
            backgroundColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_currentRoute == null || _isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            'Los Pericos - Mi Ruta',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final completedClients = _currentRoute!.clients
        .where((client) => client.status == app_route.VisitStatus.completed)
        .length;
    final totalClients = _currentRoute!.clients.length;
    final pendingClients = totalClients - completedClients;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Los Pericos - Mi Ruta',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(
              Icons.print,
              color: PrinterService.isConnected ? Colors.green : Colors.white,
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const PrinterScreen(),
                ),
              );
            },
            tooltip: PrinterService.isConnected 
                ? 'Impresora conectada'
                : 'Configurar impresora',
          ),
          IconButton(
            icon: const Icon(Icons.list),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) =>
                      RouteDetailScreen(route: _currentRoute!),
                ),
              );
            },
            tooltip: 'Ver todos los clientes (Solo lectura)',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Estado de la ruta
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Progreso de la Ruta',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _currentRoute!.status ==
                                  app_route.RouteStatus.inProgress
                              ? AppColors.success
                              : AppColors.warning,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          RouteService.getRouteStatusText(
                              _currentRoute!.status),
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Completados',
                          completedClients.toString(),
                          AppColors.success,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          'Pendientes',
                          pendingClients.toString(),
                          AppColors.warning,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          'Total',
                          totalClients.toString(),
                          AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Acciones principales
            if (_currentRoute!.status == app_route.RouteStatus.pending) ...[
              CustomButton(
                text: 'Iniciar Ruta',
                onPressed: _isLoading ? null : _startRoute,
                width: double.infinity,
                height: 50,
                backgroundColor: AppColors.success,
              ),
            ] else if (_currentRoute!.status ==
                app_route.RouteStatus.inProgress) ...[
              // Cliente actual
              if (_currentClientIndex >= 0 &&
                  _currentClientIndex < _currentRoute!.clients.length) ...[
                Text(
                  'Cliente Actual (${_currentClientIndex + 1} de ${_currentRoute!.clients.length})',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 12),
                _buildClientCard(_currentRoute!.clients[_currentClientIndex]),
                const SizedBox(height: 16),
                CustomButton(
                  text: 'Visitar Cliente',
                  onPressed: () {
                    Navigator.of(context)
                        .push(
                      MaterialPageRoute(
                        builder: (context) => ClientVisitScreen(
                          client: _currentRoute!.clients[_currentClientIndex],
                        ),
                      ),
                    )
                        .then((result) {
                      // Refrescar ruta
                      setState(() {
                        _currentRoute = RouteService.getTodayRoute();
                      });
                      // Avanzar solo si la visita terminó
                      if (result is Map && result['status'] != null) {
                        final status =
                            (result['status'] as String).toLowerCase();
                        if (status == 'completed' ||
                            status == 'cancelled' ||
                            status == 'closed') {
                          _onClientVisitCompleted();
                        }
                      }
                      // Mensaje si viene
                      if (result is Map && result['message'] != null) {
                        final colorKey = result['color'] as String?;
                        Color bg = AppColors.info;
                        if (colorKey == 'success') bg = AppColors.success;
                        if (colorKey == 'warning') bg = AppColors.warning;
                        if (colorKey == 'error') bg = AppColors.error;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              result['message'] as String,
                              style: GoogleFonts.poppins(),
                            ),
                            backgroundColor: bg,
                          ),
                        );
                      }
                    });
                  },
                  width: double.infinity,
                  height: 50,
                  backgroundColor: AppColors.primary,
                ),

                // Información sobre el orden
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.info),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info, color: AppColors.info, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Debes visitar los clientes en orden secuencial. No puedes saltarte clientes.',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // No hay más clientes pendientes
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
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
                        '¡Ruta Completada!',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                          color: AppColors.success,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Has visitado todos los clientes de hoy en el orden correcto.',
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

            const SizedBox(height: 24),

            // Botón para ver detalles (solo lectura)
            CustomButton(
              text: 'Ver Detalles de la Ruta (Solo Lectura)',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) =>
                        RouteDetailScreen(route: _currentRoute!),
                  ),
                );
              },
              width: double.infinity,
              height: 50,
              backgroundColor: AppColors.secondary,
            ),

            const SizedBox(height: 24),

            // Lista de todos los clientes con estado visual
            if (_currentRoute!.status == app_route.RouteStatus.inProgress) ...[
              Text(
                'Estado de Todos los Clientes',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 12),
              ..._currentRoute!.clients.asMap().entries.map((entry) {
                final index = entry.key;
                final client = entry.value;
                final isCurrentClient = index == _currentClientIndex;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isCurrentClient
                          ? AppColors.primary
                          : _getStatusColor(client.status),
                      width: isCurrentClient ? 2 : 1,
                    ),
                    boxShadow: AppColors.cardShadows,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isCurrentClient
                              ? AppColors.primary.withOpacity(0.1)
                              : _getStatusColor(client.status).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Center(
                          child: Text(
                            '${client.order}',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: isCurrentClient
                                  ? AppColors.primary
                                  : _getStatusColor(client.status),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              client.businessName,
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              RouteService.getStatusText(client.status),
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isCurrentClient) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'ACTUAL',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ] else if (client.status ==
                          app_route.VisitStatus.completed) ...[
                        Icon(
                          Icons.check_circle,
                          color: AppColors.success,
                          size: 20,
                        ),
                      ] else if (client.status ==
                          app_route.VisitStatus.pending) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'ESPERANDO',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.warning,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(),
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
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _getStatusColor(client.status), width: 2),
        boxShadow: AppColors.cardShadows,
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Center(
              child: Text(
                '${client.order}',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  client.businessName,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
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
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getStatusColor(client.status).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              RouteService.getStatusText(client.status),
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: _getStatusColor(client.status),
              ),
            ),
          ),
        ],
      ),
    ).animate().slideX(begin: 0.3, duration: 400.ms);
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
