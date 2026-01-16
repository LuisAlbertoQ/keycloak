import 'package:flutter/material.dart';

/// Widget: Header "Mis Módulos"
class ModulesHeader extends StatelessWidget {
  final int modulesCount;

  const ModulesHeader({
    Key? key,
    required this.modulesCount,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.apps, color: Colors.blue.shade700, size: 24),
            const SizedBox(width: 8),
            const Text(
              'Mis Módulos',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '$modulesCount ${modulesCount == 1 ? 'módulo disponible' : 'módulos disponibles'}',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}