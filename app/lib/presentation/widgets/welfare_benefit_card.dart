import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/welfare_benefit_model.dart';

class WelfareBenefitCard extends StatelessWidget {
  final WelfareBenefitModel benefit;
  final VoidCallback? onTap;

  const WelfareBenefitCard({
    super.key,
    required this.benefit,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => _showDetail(context),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 지원유형 뱃지
            _SupportTypeBadge(type: benefit.supportType),
            const SizedBox(height: 10),

            // 서비스명
            Text(
              benefit.serviceName,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),

            // 서비스 목적
            Text(
              benefit.servicePurpose,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),

            // 하단 기관명
            Text(
              benefit.departmentName,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textHint,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _BenefitDetailSheet(benefit: benefit),
    );
  }
}

class _SupportTypeBadge extends StatelessWidget {
  final String type;
  const _SupportTypeBadge({required this.type});

  @override
  Widget build(BuildContext context) {
    final (color, bgColor) = switch (type) {
      '바우처' => (AppColors.primary, AppColors.primaryLight),
      '현금' => (AppColors.success, const Color(0xFFE8FAF0)),
      '현물' => (const Color(0xFFE08A3C), const Color(0xFFFFF4E8)),
      _ => (AppColors.textSecondary, AppColors.divider),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        type,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _BenefitDetailSheet extends StatelessWidget {
  final WelfareBenefitModel benefit;
  const _BenefitDetailSheet({required this.benefit});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _SupportTypeBadge(type: benefit.supportType),
              const SizedBox(height: 12),
              Text(
                benefit.serviceName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                benefit.servicePurpose,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              _DetailItem(label: '지원 대상', value: benefit.targetGroup),
              _DetailItem(label: '지원 내용', value: benefit.supportContent),
              _DetailItem(label: '신청 방법', value: benefit.applyMethod),
              if (benefit.applyDeadline != null)
                _DetailItem(label: '신청 기한', value: benefit.applyDeadline!),
              _DetailItem(label: '문의처', value: benefit.contactInfo),
              _DetailItem(
                label: '소관기관',
                value: '${benefit.governingOrg} / ${benefit.departmentName}',
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline_rounded,
                        size: 14, color: AppColors.textHint),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '실제 지원 조건은 개인 상황에 따라 다를 수 있습니다. 정확한 정보는 해당 기관에 문의해주세요.',
                        style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textHint,
                            height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailItem extends StatelessWidget {
  final String label;
  final String value;
  const _DetailItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textPrimary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
