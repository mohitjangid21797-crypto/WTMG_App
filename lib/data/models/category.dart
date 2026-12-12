import 'package:material_ui/material_ui.dart';

class Category {
  const Category({
    required this.id,
    required this.name,
    required this.iconLabel,
    required this.displayColor,
    this.description = '',
  });

  final String id;
  final String name;
  final String iconLabel;
  final Color displayColor;
  final String description;

  IconData get iconData {
    switch (iconLabel) {
      case 'sensors':
        return Icons.sensors;
      case 'modeling':
        return Icons.hub_outlined;
      case 'manuscripts':
        return Icons.menu_book_outlined;
      case 'grants':
        return Icons.account_balance_outlined;
      default:
        return Icons.folder_outlined;
    }
  }
}
