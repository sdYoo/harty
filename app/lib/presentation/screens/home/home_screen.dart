import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../widgets/feed_card.dart';
import '../../widgets/welfare_benefit_card.dart';
import '../../../core/constants/app_colors.dart';
import '../../providers/welfare_benefit_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _benefitScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(welfareBenefitProvider.notifier).fetchByRegion('도화동');
    });
  }

  @override
  void dispose() {
    _benefitScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final benefitState = ref.watch(welfareBenefitProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // 상단 인사 헤더
          SliverToBoxAdapter(child: _buildHeader()),

          // 복지 혜택 섹션
          SliverToBoxAdapter(child: _buildBenefitSection(benefitState)),

          // 섹션 구분 — 두꺼운 배경색 띠
          const SliverToBoxAdapter(
            child: SizedBox(height: 10),
          ),

          // 커뮤니티 피드 섹션
          SliverToBoxAdapter(child: _buildFeedHeader()),

          // 피드 리스트
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
            sliver: SliverList.separated(
              itemCount: 5,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return const FeedCard(
                  communityName: '연하장애 재활 모임',
                  authorName: '회복중인하티',
                  content:
                      '오늘 연하 운동 3세트 완료했어요! 물 삼킴이 조금 나아진 느낌입니다. 꾸준히 하니까 확실히 달라지는 것 같아요.',
                  tags: ['재활팁', '식단공유'],
                  helpfulCount: 12,
                  supportCount: 8,
                  sympathyCount: 5,
                  commentCount: 3,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: AppColors.surface,
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).padding.top + 16,
        20,
        20,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '안녕하세요, 하티님',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        fontSize: 22,
                      ),
                ),
                const SizedBox(height: 4),
                const Text(
                  '오늘도 함께 걸어요',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.favorite_rounded,
              color: AppColors.primary,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitSection(WelfareBenefitState state) {
    return Container(
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(indent: 20, endIndent: 20),

          // 섹션 헤더
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  '도화동 복지 혜택',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        fontSize: 15,
                      ),
                ),
                const Spacer(),
                Text(
                  '더보기',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 혜택 카드
          if (state.isLoading)
            const SizedBox(
              height: 148,
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
            )
          else if (state.error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _ErrorBanner(message: state.error!),
            )
          else if (state.benefits.isEmpty)
            const SizedBox(
              height: 80,
              child: Center(
                child: Text(
                  '등록된 혜택 정보가 없습니다.',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
              ),
            )
          else
            SizedBox(
              height: 165,
              child: ListView.separated(
                controller: _benefitScrollController,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: state.benefits.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  return SizedBox(
                    width: 200,
                    child: WelfareBenefitCard(
                        benefit: state.benefits[index]),
                  );
                },
              ),
            ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildFeedHeader() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
      child: Row(
        children: [
          const Icon(
            Icons.forum_rounded,
            size: 16,
            color: AppColors.primary,
          ),
          const SizedBox(width: 6),
          Text(
            '커뮤니티 피드',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  fontSize: 15,
                ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(
              Icons.info_outline_rounded, size: 15, color: AppColors.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppColors.error, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
