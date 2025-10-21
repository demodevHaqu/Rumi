import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/color_schemes.dart';

/// 감정 태그 버튼 위젯
/// 일기 작성과 필터링에 사용되는 재사용 가능한 컴포넌트
class TagButton extends StatelessWidget {
  final String tag;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isSmall;

  const TagButton({
    super.key,
    required this.tag,
    required this.isSelected,
    required this.onTap,
    this.isSmall = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColorSchemes.emotionColors[tag] ?? Colors.grey;
    final backgroundColor =
        AppColorSchemes.emotionBackgroundColors[tag] ??
        Colors.grey.withOpacity(0.1);
    final iconName = AppConstants.emotionIcons[tag] ?? 'help_outline';

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: isSmall ? 12 : 16,
          vertical: isSmall ? 6 : 10,
        ),
        decoration: BoxDecoration(
          color: isSelected ? color : backgroundColor,
          borderRadius: BorderRadius.circular(isSmall ? 12 : 16),
          border: isSelected
              ? Border.all(color: color, width: 2)
              : Border.all(color: color.withOpacity(0.3), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _getIconData(iconName),
              size: isSmall ? 16 : 20,
              color: isSelected ? Colors.white : color,
            ),
            const SizedBox(width: 6),
            Text(
              tag,
              style: TextStyle(
                fontFamily: 'Pretendard',
                fontSize: isSmall ? 14 : 16,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.white : color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 아이콘 이름을 IconData로 변환
  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'sentiment_very_satisfied':
        return Icons.sentiment_very_satisfied;
      case 'sentiment_very_dissatisfied':
        return Icons.sentiment_very_dissatisfied;
      case 'favorite':
        return Icons.favorite;
      case 'spa':
        return Icons.spa;
      case 'mood_bad':
        return Icons.mood_bad;
      case 'psychology':
        return Icons.psychology;
      case 'bedtime':
        return Icons.bedtime;
      case 'psychology_alt':
        return Icons.psychology_alt;
      default:
        return Icons.help_outline;
    }
  }
}

/// 태그 버튼 리스트 위젯
class TagButtonList extends StatelessWidget {
  final List<String> selectedTags;
  final Function(String) onTagToggle;
  final bool isSmall;
  final bool isScrollable;

  const TagButtonList({
    super.key,
    required this.selectedTags,
    required this.onTagToggle,
    this.isSmall = false,
    this.isScrollable = true,
  });

  @override
  Widget build(BuildContext context) {
    final tags = AppConstants.emotionTags;

    Widget tagList = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: tags.map((tag) {
        return TagButton(
          tag: tag,
          isSelected: selectedTags.contains(tag),
          onTap: () => onTagToggle(tag),
          isSmall: isSmall,
        );
      }).toList(),
    );

    if (isScrollable) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: tags.map((tag) {
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: TagButton(
                tag: tag,
                isSelected: selectedTags.contains(tag),
                onTap: () => onTagToggle(tag),
                isSmall: isSmall,
              ),
            );
          }).toList(),
        ),
      );
    }

    return tagList;
  }
}
