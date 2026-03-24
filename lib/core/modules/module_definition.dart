import 'package:flutter/material.dart';

import '../models/app_role.dart';
import '../permissions/capability.dart';
import '../permissions/permission_matrix.dart';

class ModuleDefinition {
  ModuleDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.requiredAnyCapabilities,
    required this.builder,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Set<Capability> requiredAnyCapabilities;
  final WidgetBuilder builder;

  bool isVisibleFor(AppRole role) {
    if (requiredAnyCapabilities.isEmpty) return true;
    return requiredAnyCapabilities.any(
      (capability) => PermissionMatrix.can(role, capability),
    );
  }
}
