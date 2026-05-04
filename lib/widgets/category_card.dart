import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CategoryCard extends StatelessWidget {
    final String icon;
    final String name;
    final String categoryId;
    final VoidCallback onTap;

    const CategoryCard({
        super.key,
        required this.icon,
        required this.name,
        required this.categoryId,
        required this.onTap,
    });

    @override
    Widget build(BuildContext context) {
        return GestureDetector(
            onTap: onTap,
            child: Container(
                    width: 80,
        margin: const EdgeInsets.only(left: 12, bottom: 4, top: 4),
        decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
        BoxShadow(
            color: Colors.black.withOpacity(0.05),
        blurRadius: 8,
        offset: const Offset(0, 2),
        ),
        ],
        ),
        child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
        Text(icon, style: const TextStyle(fontSize: 26)),
        const SizedBox(height: 6),
        Text(name,
            textAlign: TextAlign.center,
        style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppTheme.textPrimary,
        )),
        ],
        ),
        ),
        );
    }
}