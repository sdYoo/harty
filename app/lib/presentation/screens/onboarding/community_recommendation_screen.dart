import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../providers/onboarding_provider.dart';
import '../../widgets/harty_button.dart';

// Topic ID → 추천 커뮤니티 매핑 (MVP 하드코딩)
const _communityMap = {
  'topic_1': [
    ('연하장애 재활 모임', '연하 운동, 식이 요법 등 경험을 공유해요', 128),
    ('연하장애 가족 모임', '가족 간병인을 위한 정보 공유', 45),
  ],
  'topic_2': [
    ('뇌졸중 회복 커뮤니티', '뇌졸중 재활 경험과 정보를 나눠요', 256),
  ],
  'topic_3': [
    ('관절 재활 모임', '관절 수술 후 재활 과정을 함께해요', 89),
  ],
  'topic_4': [
    ('심장 건강 모임', '심장 질환 관리와 생활 습관을 공유해요', 167),
  ],
  'topic_5': [
    ('호흡 재활 모임', '호흡 훈련과 폐 건강 정보를 나눠요', 45),
  ],
  'topic_6': [
    ('통증 관리 모임', '만성 통증 관리 방법을 공유해요', 203),
  ],
  'topic_7': [
    ('척추 재활 모임', '척추 질환 재활 경험을 나눠요', 92),
  ],
  'topic_8': [
    ('소아 재활 부모 모임', '소아 재활 치료 경험과 정보 공유', 67),
  ],
  'topic_9': [
    ('마음 회복 모임', '정신건강 회복 여정을 함께해요', 134),
  ],
  'topic_10': [
    ('암 회복 모임', '암 치료 이후 회복 과정을 공유해요', 178),
  ],
};

class CommunityRecommendationScreen extends ConsumerStatefulWidget {
  const CommunityRecommendationScreen({super.key});

  @override
  ConsumerState<CommunityRecommendationScreen> createState() =>
      _CommunityRecommendationScreenState();
}

class _CommunityRecommendationScreenState
    extends ConsumerState<CommunityRecommendationScreen> {
  bool _isLoading = false;

  List<(String, String, int)> _getRecommendedCommunities() {
    final topicIds = ref.read(onboardingProvider).topicIds;
    final communities = <(String, String, int)>[];
    for (final id in topicIds) {
      final list = _communityMap[id];
      if (list != null) {
        communities.addAll(list);
      }
    }
    return communities;
  }

  Future<void> _handleStart() async {
    setState(() => _isLoading = true);
    final onboarding = ref.read(onboardingProvider);
    await ref.read(authProvider.notifier).signup(
          email: onboarding.email,
          password: onboarding.password,
          nickname: onboarding.nickname,
          topicIds: onboarding.topicIds,
        );
    if (mounted) {
      ref.read(onboardingProvider.notifier).reset();
      // AuthProvider 상태 변화가 redirect를 트리거하여 /main/home으로 이동
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final communities = _getRecommendedCommunities();
    final isLoading = _isLoading || authState.isLoading;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/onboarding/topics'),
        ),
        title: const Text(AppStrings.onboardingStep3),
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
                AppStrings.communityTitle,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.communitySubtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
              ),
              const SizedBox(height: 20),

              // 에러 메시지
              if (authState.error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    authState.error!,
                    style: const TextStyle(
                      color: AppColors.warmCoral,
                      fontSize: 13,
                    ),
                  ),
                ),

              // 커뮤니티 카드 리스트
              Expanded(
                child: ListView.separated(
                  itemCount: communities.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final (name, description, memberCount) =
                        communities[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.hartyBlue
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.people,
                                    color: AppColors.hartyBlue,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '$memberCount${AppStrings.members}',
                                        style: const TextStyle(
                                          color: AppColors.textHint,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              description,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              HartyButton(
                text: AppStrings.startHarty,
                onPressed: _handleStart,
                isLoading: isLoading,
                backgroundColor: AppColors.healingGreen,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
