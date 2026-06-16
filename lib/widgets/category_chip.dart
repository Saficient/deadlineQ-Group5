import 'package:flutter/material.dart';
import '../utils/constants.dart';

class CategoryChip extends StatelessWidget {
  final String category;
  final bool small;

  const CategoryChip({super.key, required this.category, this.small = false});

  IconData get _icon {
    switch (category) {
      case 'Academic':
        return Icons.school_rounded;
      case 'Work':
        return Icons.work_rounded;
      case 'Personal':
        return Icons.person_rounded;
      case 'Islamic / Ibadah':
        return Icons.mosque_rounded;
      case 'Health':
        return Icons.favorite_rounded;
      case 'Finance':
        return Icons.account_balance_wallet_rounded;
      default:
        return Icons.label_rounded;
    }
  }

  Color get _color {
    switch (category) {
      case 'Academic':
        return const Color(0xFF1565C0);
      case 'Work':
        return const Color(0xFF6A1B9A);
      case 'Personal':
        return const Color(0xFF00695C);
      case 'Islamic / Ibadah':
        return const Color(0xFF2E7D32);
      case 'Health':
        return const Color(0xFFC62828);
      case 'Finance':
        return const Color(0xFFE65100);
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 6 : 8,
        vertical: small ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: small ? 10 : 12, color: _color),
          const SizedBox(width: 4),
          Text(
            category,
            style: TextStyle(
              fontSize: small ? 10 : 11,
              color: _color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
