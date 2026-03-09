import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class FeedCard extends StatelessWidget {
  final String communityName;
  final String authorName;
  final String content;
  final List<String> tags;
  final int helpfulCount;
  final int supportCount;
  final int sympathyCount;
  final int commentCount;

  const FeedCard({
    super.key,
    required this.communityName,
    required this.authorName,
    required this.content,
    required this.tags,
    required this.helpfulCount,
    required this.supportCount,
    required this.sympathyCount,
    required this.commentCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 상단: 커뮤니티 + 작성자
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.people_rounded,
                  size: 14,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      communityName,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      authorName,
                      style: const TextStyle(
                        color: AppColors.textHint,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 본문
          Text(
            content,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 10),

          // 태그
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: tags.map((tag) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '#$tag',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),

          // 의료 고지
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              '이 정보는 전문적인 의료 조언을 대체할 수 없습니다',
              style: TextStyle(color: AppColors.textHint, fontSize: 10),
            ),
          ),
          const SizedBox(height: 12),

          // 리액션
          Row(
            children: [
              _Reaction(
                  icon: Icons.lightbulb_outline,
                  count: helpfulCount,
                  color: AppColors.primary),
              const SizedBox(width: 16),
              _Reaction(
                  icon: Icons.favorite_border,
                  count: supportCount,
                  color: AppColors.support),
              const SizedBox(width: 16),
              _Reaction(
                  icon: Icons.handshake_outlined,
                  count: sympathyCount,
                  color: AppColors.success),
              const Spacer(),
              Icon(Icons.chat_bubble_outline,
                  size: 15, color: AppColors.textHint),
              const SizedBox(width: 4),
              Text(
                '$commentCount',
                style: const TextStyle(
                    color: AppColors.textHint, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Reaction extends StatelessWidget {
  final IconData icon;
  final int count;
  final Color color;
  const _Reaction(
      {required this.icon, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 4),
          Text(
            '$count',
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
