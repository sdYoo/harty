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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Community & Author
            Row(
              children: [
                Text(
                  communityName,
                  style: const TextStyle(
                    color: AppColors.hartyBlue,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  authorName,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Tags
            Wrap(
              spacing: 6,
              children: tags.map((tag) {
                return Chip(
                  label: Text('#$tag'),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                );
              }).toList(),
            ),
            const SizedBox(height: 8),

            // Content (max 3 lines)
            Text(
              content,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),

            // Medical disclaimer
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                '이 정보는 전문적인 의료 조언을 대체할 수 없습니다',
                style: TextStyle(
                  color: AppColors.textHint,
                  fontSize: 10,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Reactions & Comments
            Row(
              children: [
                _ReactionButton(
                  icon: Icons.lightbulb_outline,
                  label: '도움돼요',
                  count: helpfulCount,
                  color: AppColors.helpful,
                ),
                const SizedBox(width: 12),
                _ReactionButton(
                  icon: Icons.favorite_border,
                  label: '응원해요',
                  count: supportCount,
                  color: AppColors.support,
                ),
                const SizedBox(width: 12),
                _ReactionButton(
                  icon: Icons.handshake_outlined,
                  label: '공감해요',
                  count: sympathyCount,
                  color: AppColors.sympathy,
                ),
                const Spacer(),
                Icon(
                  Icons.chat_bubble_outline,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  '$commentCount',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReactionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final Color color;

  const _ReactionButton({
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {}, // TODO: toggle reaction
      borderRadius: BorderRadius.circular(8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            '$count',
            style: TextStyle(color: color, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
