import 'package:flutter/material.dart';

import '../models/app_role.dart';
import '../permissions/capability.dart';
import '../permissions/permission_matrix.dart';
import 'role_badge.dart';

class CapabilityItem {
  const CapabilityItem({required this.capability, required this.note});

  final Capability capability;
  final String note;
}

class ModulePage extends StatelessWidget {
  const ModulePage({
    super.key,
    required this.title,
    required this.role,
    required this.canItems,
    this.cannotItems = const <String>[],
    this.footer,
  });

  final String title;
  final AppRole role;
  final List<CapabilityItem> canItems;
  final List<String> cannotItems;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [RoleBadge(role: role)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Возможности роли',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          for (final item in canItems)
            Card(
              child: ListTile(
                leading: Icon(
                  PermissionMatrix.can(role, item.capability)
                      ? Icons.check_circle
                      : Icons.cancel,
                  color: PermissionMatrix.can(role, item.capability)
                      ? Colors.green
                      : Colors.red,
                ),
                title: Text(item.capability.title),
                subtitle: Text(item.note),
              ),
            ),
          const SizedBox(height: 12),
          Text('Ограничения', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final text in cannotItems)
            Card(
              child: ListTile(
                leading: const Icon(Icons.block, color: Colors.redAccent),
                title: Text(text),
              ),
            ),
          if (footer != null) ...[const SizedBox(height: 16), footer!],
        ],
      ),
    );
  }
}
