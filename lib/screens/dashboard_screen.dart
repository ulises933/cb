import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../utils/colors.dart';
import '../widgets/custom_button.dart';
import 'aperturador_screen.dart';
import 'vendedor_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  User? _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = AuthService.currentUser;
  }

  void _logout() {
    AuthService.logout();
    Navigator.of(context).pushReplacementNamed('/login');
  }

  void _navigateToRoleScreen() {
    if (_currentUser == null) return;

    if (_currentUser!.role == UserRole.aperturador) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => const AperturadorScreen()),
      );
    } else {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (context) => const VendedorScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_currentUser == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primary, AppColors.secondary],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '¡Bienvenido a Los Pericos!',
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            _currentUser!.name,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _logout,
                      icon: const Icon(
                        Icons.logout,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 40),

                // Avatar y información del usuario
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppColors.cardShadows,
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(40),
                        ),
                        child: Center(
                          child: Text(
                            _currentUser!.avatar,
                            style: const TextStyle(fontSize: 40),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      Text(
                        _currentUser!.name,
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),

                      Text(
                        _currentUser!.email,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color:
                              _currentUser!.role == UserRole.aperturador
                                  ? AppColors.warning.withOpacity(0.1)
                                  : AppColors.info.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _currentUser!.role == UserRole.aperturador
                              ? 'Aperturador'
                              : 'Vendedor',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color:
                                _currentUser!.role == UserRole.aperturador
                                    ? AppColors.warning
                                    : AppColors.info,
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate().slideY(begin: 0.3, duration: 600.ms),

                const SizedBox(height: 32),

                // Botón de acceso al sistema
                CustomButton(
                  text:
                      _currentUser!.role == UserRole.aperturador
                          ? 'Acceder como Aperturador'
                          : 'Acceder como Vendedor',
                  onPressed: _navigateToRoleScreen,
                  icon:
                      _currentUser!.role == UserRole.aperturador
                          ? Icons.restaurant
                          : Icons.point_of_sale,
                ).animate().slideY(begin: 0.3, duration: 600.ms, delay: 200.ms),

                const SizedBox(height: 24),

                // Información adicional
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        _currentUser!.role == UserRole.aperturador
                            ? Icons.restaurant_menu
                            : Icons.shopping_cart,
                        color: Colors.white,
                        size: 32,
                      ),

                      const SizedBox(height: 8),

                      Text(
                        _currentUser!.role == UserRole.aperturador
                            ? 'Gestiona el inventario y prepara las tostadas'
                            : 'Atiende clientes y procesa pedidos',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 400.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
