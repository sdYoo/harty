import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../providers/onboarding_provider.dart';
import '../../widgets/harty_button.dart';

// MVP 하드코딩 Topic 목록 (서버 seed 데이터와 일치)
const _topics = [
  ('topic_1', '연하장애'),
  ('topic_2', '뇌졸중 재활'),
  ('topic_3', '관절 재활'),
  ('topic_4', '심장 건강'),
  ('topic_5', '호흡 재활'),
  ('topic_6', '통증 관리'),
  ('topic_7', '척추 재활'),
  ('topic_8', '소아 재활'),
  ('topic_9', '정신건강'),
  ('topic_10', '암 회복'),
];

class TopicSelectionScreen extends ConsumerWidget {
  const TopicSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboarding = ref.watch(onboardingProvider);
    final selectedIds = onboarding.topicIds;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/onboarding/nickname'),
        ),
        title: const Text(AppStrings.onboardingStep2),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text(
                AppStrings.topicTitle,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.topicSubtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _topics.map((topic) {
                    final (id, name) = topic;
                    final isSelected = selectedIds.contains(id);
                    return FilterChip(
                      label: Text(name),
                      selected: isSelected,
                      onSelected: (_) {
                        ref.read(onboardingProvider.notifier).toggleTopic(id);
                      },
                      selectedColor:
                          AppColors.hartyBlue.withValues(alpha: 0.15),
                      checkmarkColor: AppColors.hartyBlue,
                      labelStyle: TextStyle(
                        color: isSelected
                            ? AppColors.hartyBlue
                            : AppColors.textPrimary,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                        fontSize: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.hartyBlue
                              : AppColors.border,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    );
                  }).toList(),
                ),
              ),
              if (selectedIds.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    AppStrings.selectAtLeastOne,
                    style: TextStyle(
                      color: AppColors.textHint,
                      fontSize: 13,
                    ),
                  ),
                ),
              HartyButton(
                text: AppStrings.nextButton,
                onPressed: selectedIds.isNotEmpty
                    ? () => context.go('/onboarding/communities')
                    : null,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
