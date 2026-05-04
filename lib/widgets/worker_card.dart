import 'package:flutter/material.dart';
import '../models/worker_model.dart';
import '../theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class WorkerCard extends StatelessWidget {
    final WorkerModel worker;
    final VoidCallback onTap;
    final bool isHorizontal;

    const WorkerCard({
        super.key,
        required this.worker,
        required this.onTap,
        this.isHorizontal = false,
    });

    @override
    Widget build(BuildContext context) {
        return isHorizontal ? _buildHorizontalCard() : _buildVerticalCard();
    }

    Widget _buildVerticalCard() {
        return GestureDetector(
            onTap: onTap,
            child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
        BoxShadow(
            color: Colors.black.withOpacity(0.06),
        blurRadius: 10,
        offset: const Offset(0, 2),
        ),
        ],
        ),
        child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
        children: [
        _buildAvatar(48),
        const SizedBox(width: 12),
        Expanded(
            child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
        Text(worker.fullName,
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
        fontSize: 14,
        color: AppTheme.textPrimary,
        )),
        Text('\$${worker.hourlyRate.toStringAsFixed(0)}/hr',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
        fontSize: 13,
        color: AppTheme.primary,
        )),
        ],
        ),
        Text('${worker.categoryIcon} ${worker.categoryName}',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
        const SizedBox(height: 4),
        Row(
            children: [
            const Icon(Icons.star, color: AppTheme.starColor, size: 14),
        const SizedBox(width: 2),
        Text('${worker.rating.toStringAsFixed(1)}',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        Text(' (${worker.totalReviews})',
            style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        const SizedBox(width: 6),
        if (worker.locationCity.isNotEmpty)
            Text('📍 ${worker.locationCity}',
                style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        ],
        ),
        if (worker.badges.isNotEmpty) ...[
        const SizedBox(height: 6),
        Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
        color: AppTheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        ),
        child: Text(worker.badges.first,
        style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: AppTheme.primary,
        )),
        ),
        ],
        ],
        ),
        ),
        ],
        ),
        ),
        ),
        );
    }

    Widget _buildHorizontalCard() {
        return GestureDetector(
            onTap: onTap,
            child: Container(
                    width: 180,
        margin: const EdgeInsets.only(left: 16, bottom: 4, top: 4),
        decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
        BoxShadow(
            color: Colors.black.withOpacity(0.06),
        blurRadius: 10,
        offset: const Offset(0, 2),
        ),
        ],
        ),
        child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        _buildAvatar(44),
        const SizedBox(height: 10),
        Text(worker.fullName,
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
        fontSize: 13,
        color: AppTheme.textPrimary,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        ),
        Text('${worker.categoryIcon} ${worker.categoryName}',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
        const SizedBox(height: 6),
        Row(
            children: [
            const Icon(Icons.star, color: AppTheme.starColor, size: 13),
        const SizedBox(width: 2),
        Text(worker.rating.toStringAsFixed(1),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
        ),
        const SizedBox(height: 4),
        Text('\$${worker.hourlyRate.toStringAsFixed(0)}/hr',
            style: TextStyle(
                    fontWeight: FontWeight.w700,
        fontSize: 13,
        color: AppTheme.primary,
        )),
        ],
        ),
        ),
        ),
        );
    }

    Widget _buildAvatar(double size) {
        return Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
                    color: AppTheme.primary,
        borderRadius: BorderRadius.circular(size / 4),
        ),
        child: Center(
        child: Text(
        worker.fullName.isNotEmpty ? worker.fullName[0].toUpperCase() : '?',
        style: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w800,
        fontSize: size * 0.4,
        ),
        ),
        ),
        );
    }
}