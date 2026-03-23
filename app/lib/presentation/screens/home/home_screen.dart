import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../widgets/welfare_benefit_card.dart';
import '../../widgets/rehab_center_card.dart';
import '../../widgets/location_search_sheet.dart';
import '../../../core/constants/app_colors.dart';
import '../../providers/welfare_benefit_provider.dart';
import '../../providers/rehab_center_provider.dart';
import '../../providers/location_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _benefitScrollController = ScrollController();
  String? _lastFetchedCity;
  String? _lastFetchedDong;

  @override
  void dispose() {
    _benefitScrollController.dispose();
    super.dispose();
  }

  void _fetchDataIfNeeded(LocationState loc) {
    // 복지 정책: 시 단위로 조회
    if (_lastFetchedCity != loc.city) {
      _lastFetchedCity = loc.city;
      Future.microtask(() {
        ref.read(welfareBenefitProvider.notifier).fetchByRegion(loc.city);
      });
    }
    // 재활센터/병원: 동 단위로 조회
    if (_lastFetchedDong != loc.dong) {
      _lastFetchedDong = loc.dong;
      Future.microtask(() {
        ref.read(rehabCenterProvider.notifier).fetchByRegion(loc.dong);
      });
    }
  }

  void _openLocationSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        builder: (_, scrollController) => const LocationSearchSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final benefitState = ref.watch(welfareBenefitProvider);
    final rehabState = ref.watch(rehabCenterProvider);
    final loc = ref.watch(locationProvider);

    _fetchDataIfNeeded(loc);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // 상단 헤더
          SliverToBoxAdapter(child: _buildHeader(loc)),

          // 1) 복지 정책 섹션 (시 단위)
          SliverToBoxAdapter(
            child: _buildBenefitSection(benefitState, loc),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 10)),

          // 2) 재활센터/병원 섹션 헤더 (동 단위)
          SliverToBoxAdapter(
            child: _buildRehabSectionHeader(loc),
          ),

          // 2-1) 재활센터/병원 세로 리스트
          _buildRehabVerticalList(rehabState, loc),

          // 하단 여백
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  // ── 헤더 ──
  Widget _buildHeader(LocationState loc) {
    return Container(
      color: AppColors.surface,
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).padding.top + 12,
        20,
        16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: _openLocationSheet,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      loc.dong,
                      style:
                          Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                                fontSize: 20,
                              ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textPrimary,
                      size: 24,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.primary,
                  size: 19,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '안녕하세요, 하티님',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  fontSize: 16,
                ),
          ),
          const SizedBox(height: 2),
          const Text(
            '오늘도 함께 걸어요',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  // ── 복지 정책 섹션 (시 단위) ──
  Widget _buildBenefitSection(WelfareBenefitState state, LocationState loc) {
    return Container(
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(indent: 20, endIndent: 20),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                _SectionIcon(
                  icon: Icons.account_balance_rounded,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${loc.city} 장애인 복지 정책',
                        style:
                            Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                  fontSize: 15,
                                ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${loc.city}에서 제공하는 복지 혜택이에요',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {},
                  child: const Text(
                    '더보기',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _buildHorizontalList(
            isLoading: state.isLoading,
            error: state.error,
            isEmpty: state.benefits.isEmpty,
            emptyLabel: '${loc.city}의 등록된 복지 정책이 아직 없습니다.',
            scrollController: _benefitScrollController,
            itemCount: state.benefits.length,
            itemBuilder: (index) => SizedBox(
              width: 200,
              child: WelfareBenefitCard(benefit: state.benefits[index]),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ── 재활센터/병원 섹션 헤더 ──
  Widget _buildRehabSectionHeader(LocationState loc) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Row(
        children: [
          _SectionIcon(
            icon: Icons.local_hospital_rounded,
            color: AppColors.success,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${loc.dong} 재활·병원 정보',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        fontSize: 15,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  '우리 동네 가까운 재활센터와 병원이에요',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {},
            child: const Text(
              '더보기',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.success,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── 재활센터/병원 세로 리스트 ──
  Widget _buildRehabVerticalList(RehabCenterState state, LocationState loc) {
    if (state.isLoading) {
      return const SliverToBoxAdapter(
        child: SizedBox(
          height: 120,
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.success,
            ),
          ),
        ),
      );
    }

    if (state.error != null) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _ErrorBanner(message: state.error!),
        ),
      );
    }

    if (state.centers.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _EmptyBanner(
            label: '${loc.dong} 주변의 등록된 재활·병원 정보가 아직 없습니다.',
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList.separated(
        itemCount: state.centers.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) => RehabCenterCard(
          center: state.centers[index],
        ),
      ),
    );
  }

  // ── 공통 가로 스크롤 리스트 ──
  Widget _buildHorizontalList({
    required bool isLoading,
    required String? error,
    required bool isEmpty,
    required String emptyLabel,
    required ScrollController scrollController,
    required int itemCount,
    required Widget Function(int) itemBuilder,
  }) {
    if (isLoading) {
      return const SizedBox(
        height: 148,
        child: Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.primary,
          ),
        ),
      );
    }

    if (error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: _ErrorBanner(message: error),
      );
    }

    if (isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: _EmptyBanner(label: emptyLabel),
      );
    }

    return SizedBox(
      height: 165,
      child: ListView.separated(
        controller: scrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: itemCount,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) => itemBuilder(index),
      ),
    );
  }

}

// ── 섹션 아이콘 ──
class _SectionIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _SectionIcon({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(icon, size: 15, color: color),
    );
  }
}

// ── 에러 배너 ──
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

// ── 빈 상태 배너 ──
class _EmptyBanner extends StatelessWidget {
  final String label;
  const _EmptyBanner({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 28,
            color: AppColors.textHint.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          const Text(
            '다른 동네를 선택하거나 나중에 다시 확인해보세요.',
            style: TextStyle(color: AppColors.textHint, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
