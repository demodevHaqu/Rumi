/// 루미 앱의 공통 상수 정의
class AppConstants {
  // 앱 정보
  static const String appName = 'Roomie';
  static const String appTagline = '당신의 감정 메이트';

  // 감정 태그 리스트
  static const List<String> emotionTags = [
    '기쁨',
    '슬픔',
    '설렘',
    '평온',
    '화남',
    '불안',
    '피곤',
    '생각 많음',
  ];

  // 감정 태그별 색상 매핑
  static const Map<String, int> emotionColors = {
    '기쁨': 0xFFFCD843, // 노란색
    '슬픔': 0xFF6B73FF, // 파란색
    '설렘': 0xFFFF6B9D, // 핑크색
    '평온': 0xFF4ECDC4, // 청록색
    '화남': 0xFFFF6B6B, // 빨간색
    '불안': 0xFF9B59B6, // 보라색
    '피곤': 0xFF95A5A6, // 회색
    '생각 많음': 0xFF6E6654, // 갈색
  };

  // 감정 태그별 아이콘 매핑 (Material Icons)
  static const Map<String, String> emotionIcons = {
    '기쁨': 'sentiment_very_satisfied',
    '슬픔': 'sentiment_very_dissatisfied',
    '설렘': 'favorite',
    '평온': 'spa',
    '화남': 'mood_bad',
    '불안': 'psychology',
    '피곤': 'bedtime',
    '생각 많음': 'psychology_alt',
  };

  // 데이터베이스 상수
  static const String diaryBoxName = 'diary_box';
  static const String settingsBoxName = 'settings_box';

  // UI 상수
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double borderRadius = 16.0;
  static const double smallBorderRadius = 8.0;
}
