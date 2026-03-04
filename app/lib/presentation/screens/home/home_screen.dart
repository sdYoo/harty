import 'package:flutter/material.dart';
import '../../widgets/feed_card.dart';
import '../../../core/constants/app_colors.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '안녕하세요, 하티님! 오늘도 함께해요.',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 5, // TODO: replace with actual feed data
        itemBuilder: (context, index) {
          return const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: FeedCard(
              communityName: '연하장애 재활 모임',
              authorName: '회복중인하티',
              content: '오늘 연하 운동 3세트 완료했어요! 물 삼킴이 조금 나아진 느낌입니다. 꾸준히 하니까 확실히 달라지는 것 같아요.',
              tags: ['재활팁', '식단공유'],
              helpfulCount: 12,
              supportCount: 8,
              sympathyCount: 5,
              commentCount: 3,
            ),
          );
        },
      ),
    );
  }
}
