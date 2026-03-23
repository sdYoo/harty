import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/rehab_center_model.dart';

class RehabCenterCard extends StatelessWidget {
  final RehabCenterModel center;
  final VoidCallback? onTap;

  const RehabCenterCard({
    super.key,
    required this.center,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final (badgeColor, badgeBg, badgeIcon) = _badgeStyle(center.type);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 좌측 아이콘
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(badgeIcon, size: 22, color: badgeColor),
            ),
            const SizedBox(width: 14),

            // 중앙 정보
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 이름 + 유형 뱃지
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          center.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                            height: 1.3,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _TypeBadge(
                        label: center.typeLabel,
                        color: badgeColor,
                        bgColor: badgeBg,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // 주소
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          center.address,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.3,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  // 전화번호
                  if (center.phone != null && center.phone!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.phone_outlined,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          center.phone!,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],

                  // 전문분야 태그
                  if (center.specialties.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: center.specialties
                          .take(4)
                          .map((s) => _SpecialtyChip(label: s))
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),

            // 우측 화살표
            Padding(
              padding: const EdgeInsets.only(top: 10, left: 4),
              child: Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textHint.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  (Color, Color, IconData) _badgeStyle(String type) {
    return switch (type) {
      'HOSPITAL' => (
          AppColors.primary,
          AppColors.primaryLight,
          Icons.local_hospital_rounded,
        ),
      'REHAB_CENTER' => (
          AppColors.success,
          const Color(0xFFE8FAF0),
          Icons.accessibility_new_rounded,
        ),
      'WELFARE_CENTER' => (
          const Color(0xFFE08A3C),
          const Color(0xFFFFF4E8),
          Icons.volunteer_activism_rounded,
        ),
      _ => (
          AppColors.textSecondary,
          AppColors.divider,
          Icons.business_rounded,
        ),
    };
  }
}

class _TypeBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color bgColor;
  const _TypeBadge({
    required this.label,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _SpecialtyChip extends StatelessWidget {
  final String label;
  const _SpecialtyChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: AppColors.border,
          width: 0.5,
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
