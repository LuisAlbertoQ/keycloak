import 'package:flutter/material.dart';
import '../../../models/module.dart';
import 'module_card.dart';

/// Widget: Grid de módulos
class ModulesGrid extends StatelessWidget {
  final List<Module> modules;
  final Function(Module) onModuleTap;

  const ModulesGrid({
    Key? key,
    required this.modules,
    required this.onModuleTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (modules.isEmpty) {
      return _buildEmptyState();
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.95,
      ),
      itemCount: modules.length,
      itemBuilder: (context, index) {
        return ModuleCard(
          module: modules[index],
          onTap: () => onModuleTap(modules[index]),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(Icons.apps_outlined, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              'No tienes módulos asignados',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}