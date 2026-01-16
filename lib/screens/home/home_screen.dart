import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/adra_api_service.dart';
import '../../models/user_with_modules.dart';
import '../../models/module.dart';
import 'widgets/user_info_card.dart';
import 'widgets/modules_header.dart';
import 'widgets/modules_grid.dart';
import 'widgets/module_details_dialog.dart';

/// Pantalla principal de la aplicación
/// Muestra información del usuario y sus módulos disponibles
class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Servicios
  final AuthService _authService = AuthService();
  final AdraApiService _apiService = AdraApiService();

  // Estado
  UserWithModules? _userWithModules;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /// Cargar datos del usuario y módulos
  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _apiService.getUserWithModules();

      setState(() {
        _userWithModules = data;
        _isLoading = false;
      });

      if (data == null) {
        setState(() {
          _errorMessage = 'No se pudieron cargar los datos del usuario';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error al cargar datos: $e';
        _isLoading = false;
      });
    }
  }

  /// Cerrar sesión
  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que deseas cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _authService.logout();
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  /// Mostrar detalles del módulo
  void _showModuleDetails(Module module) {
    showDialog(
      context: context,
      builder: (context) => ModuleDetailsDialog(
        module: module,
        onOpenModule: () => _launchModule(module),
      ),
    );
  }

  /// Abrir módulo
  void _launchModule(Module module) {
    // TODO: Implementar WebView o navegador
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Abriendo ${module.name}...'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('ADRA App'),
      backgroundColor: Colors.blue.shade700,
      foregroundColor: Colors.white,
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: _loadData,
          tooltip: 'Recargar',
        ),
        IconButton(
          icon: const Icon(Icons.logout),
          onPressed: _handleLogout,
          tooltip: 'Cerrar Sesión',
        ),
      ],
    );
  }

  Widget _buildBody() {
    // Estado: Cargando
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Cargando datos...', style: TextStyle(fontSize: 16)),
          ],
        ),
      );
    }

    // Estado: Error
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _loadData,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    // Estado: Sin datos
    if (_userWithModules == null) {
      return const Center(child: Text('No hay datos disponibles'));
    }

    // Estado: Contenido normal
    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card de usuario
            UserInfoCard(
              user: _userWithModules!.user,
              company: _userWithModules!.selectedCompany,
            ),
            const SizedBox(height: 24),

            // Header de módulos
            ModulesHeader(
              modulesCount: _userWithModules!.modules.length,
            ),
            const SizedBox(height: 16),

            // Grid de módulos
            ModulesGrid(
              modules: _userWithModules!.modules,
              onModuleTap: _showModuleDetails,
            ),
          ],
        ),
      ),
    );
  }
}