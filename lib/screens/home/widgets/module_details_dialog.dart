import 'package:flutter/material.dart';
import '../../../models/module.dart';
import '../../../utils/module_icons.dart';

/// Widget: Diálogo con detalles del módulo
class ModuleDetailsDialog extends StatelessWidget {
  final Module module;
  final VoidCallback onOpenModule;

  const ModuleDetailsDialog({
    Key? key,
    required this.module,
    required this.onOpenModule,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(
            ModuleIcons.getIconForModule(module.acronym),
            color: Colors.blue.shade700,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              module.acronym,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Nombre
            Text(
              module.name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 16),

            // URL
            _buildInfoRow('URL', module.url),
            const SizedBox(height: 8),

            // Perfiles
            _buildInfoRow(
              'Perfiles',
              module.profiles.map((p) => p.name).join(', '),
            ),
            const SizedBox(height: 8),

            // Cantidad de menús
            _buildInfoRow(
              'Menús disponibles',
              '${module.menus.length}',
            ),

            // Lista de menús
            if (module.menus.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Menús principales:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              ...module.menus
                  .where((m) => m.isMainMenu)
                  .take(5)
                  .map((menu) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• '),
                    Expanded(child: Text(menu.name)),
                  ],
                ),
              )),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cerrar'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            onOpenModule();
          },
          child: const Text('Abrir Módulo'),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 60,
          child: Text(
            '$label:',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }
}