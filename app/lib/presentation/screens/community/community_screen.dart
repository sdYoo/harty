import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../widgets/feed_card.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // 앱바
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.surface,
            surfaceTintColor: Colors.transparent,
            title: Text(
              '커뮤니티',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    fontSize: 20,
                  ),
            ),
          ),

          // 검색바
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.surface,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: TextField(
                decoration: InputDecoration(
                  hintText: '어떤 도움이 필요하신가요?',
                  hintStyle: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.textHint,
                    size: 20,
                  ),
                  filled: true,
                  fillColor: AppColors.background,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),

          // 커뮤니티 그리드
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.surface,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: _CommunityGrid(),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 10)),

          // 피드 헤더
          SliverToBoxAdapter(
            child: Container(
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
            ),
          ),

          // 피드 리스트
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
            sliver: SliverList.separated(
              itemCount: 5,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final feeds = [
                  (
                    '연하장애 재활 모임',
                    '회복중인하티',
                    '오늘 연하 운동 3세트 완료했어요! 물 삼킴이 조금 나아진 느낌입니다. 꾸준히 하니까 확실히 달라지는 것 같아요.',
                    ['재활팁', '식단공유'],
                    12, 8, 5, 3,
                  ),
                  (
                    '뇌졸중 회복 모임',
                    '다시걷는사람',
                    '재활 3개월차입니다. 처음에는 손가락 하나 움직이기 힘들었는데 이제 젓가락질이 가능해졌어요. 포기하지 마세요!',
                    ['뇌졸중', '회복기록'],
                    24, 15, 11, 7,
                  ),
                  (
                    '관절 재활 모임',
                    '무릎지킴이',
                    '인공관절 수술 후 재활 운동 루틴 공유합니다. 아침 스트레칭 10분 + 물속 걷기 30분이 정말 도움이 됐어요.',
                    ['관절재활', '운동루틴'],
                    18, 6, 9, 5,
                  ),
                  (
                    '심장 건강 모임',
                    '건강한심장',
                    '심장재활 프로그램 2주차 후기입니다. 트레드밀 걷기부터 시작했는데 체력이 조금씩 붙는 느낌이에요.',
                    ['심장재활', '후기'],
                    9, 12, 4, 2,
                  ),
                  (
                    '연하장애 가족 모임',
                    '함께하는가족',
                    '어머니 연하장애 간병하면서 알게 된 팁들 공유해요. 식사 자세가 정말 중요하더라고요. 상체를 60도 이상 세워주세요.',
                    ['간병팁', '가족'],
                    31, 20, 14, 8,
                  ),
                ];
                final (name, author, content, tags, h, s, sy, c) =
                    feeds[index];
                return FeedCard(
                  communityName: name,
                  authorName: author,
                  content: content,
                  tags: tags,
                  helpfulCount: h,
                  supportCount: s,
                  sympathyCount: sy,
                  commentCount: c,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CommunityGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final communities = [
      ('연하장애 재활', Icons.medical_services, 128),
      ('뇌졸중 회복', Icons.psychology, 256),
      ('관절 재활', Icons.accessibility_new, 89),
      ('심장 건강', Icons.favorite, 167),
      ('호흡 재활', Icons.air, 45),
      ('통증 관리', Icons.healing, 203),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.95,
      ),
      itemCount: communities.length,
      itemBuilder: (context, index) {
        final (name, icon, members) = communities[index];
        return GestureDetector(
          onTap: () {},
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 20, color: AppColors.primary),
                ),
                const SizedBox(height: 8),
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 2),
                Text(
                  '$members명',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
