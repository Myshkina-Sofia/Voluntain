import 'package:flutter/material.dart';

import '../models/app_role.dart';

class RoleBadge extends StatelessWidget {
  const RoleBadge({super.key, required this.role});

  final AppRole role;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Chip(
        label: Text(role.title),
        avatar: Icon(switch (role) {
          AppRole.volunteer => Icons.volunteer_activism,
          AppRole.organizer => Icons.business_center,
          AppRole.admin => Icons.admin_panel_settings,
        }, size: 18),
      ),
    );
  }
}
