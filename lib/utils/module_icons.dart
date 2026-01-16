import 'package:flutter/material.dart';

class ModuleIcons {
  static IconData getIconForModule(String acronym) {
    switch (acronym.toUpperCase()) {
      case 'DOC':
        return Icons.folder_open;
      case 'MF':
        return Icons.attach_money;
      case 'PRE':
        return Icons.account_balance_wallet;
      case 'GTH':
        return Icons.people;
      case 'GPS':
        return Icons.assignment;
      case 'REM':
        return Icons.money;
      case 'CONF':
        return Icons.settings;
      case 'LOG':
        return Icons.local_shipping;
      case 'KPI':
        return Icons.bar_chart;
      case 'CON':
        return Icons.calculate;
      case 'ADCOM':
        return Icons.checklist;
      default:
        return Icons.apps;
    }
  }
}