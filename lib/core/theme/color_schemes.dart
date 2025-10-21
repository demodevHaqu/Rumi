import 'package:flutter/material.dart';

/// 루미 앱의 색상 스키마 정의
/// Figma 디자인에서 추출한 색상들을 기반으로 구성
class AppColorSchemes {
  // Figma에서 추출한 주요 색상들
  static const Color primaryYellow = Color(0xFFFCD843); // 메인 버튼 색상
  static const Color darkBackground = Color(0xFF282828); // 다크 배경
  static const Color lightText = Color(0xFFF7F7F7); // 라이트 텍스트
  static const Color darkText = Color(0xFF474747); // 다크 텍스트
  static const Color brownAccent = Color(0xFF6E6654); // 갈색 액센트

  // 라이트 테마 색상 스키마
  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: primaryYellow,
    onPrimary: darkText,
    secondary: brownAccent,
    onSecondary: Colors.white,
    error: Color(0xFFE53E3E),
    onError: Colors.white,
    surface: Colors.white,
    onSurface: Colors.black,
    outline: Color(0xFFE2E8F0),
    shadow: Color(0x1A000000),
  );

  // 다크 테마 색상 스키마
  static const ColorScheme darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: primaryYellow,
    onPrimary: darkText,
    secondary: brownAccent,
    onSecondary: Colors.white,
    error: Color(0xFFE53E3E),
    onError: Colors.white,
    surface: Color(0xFF1A1A1A),
    onSurface: Colors.white,
    outline: Color(0xFF374151),
    shadow: Color(0x1AFFFFFF),
  );

  // 감정 태그별 색상 (투명도 포함)
  static const Map<String, Color> emotionColors = {
    '기쁨': Color(0xFFFCD843), // 노란색
    '슬픔': Color(0xFF6B73FF), // 파란색
    '설렘': Color(0xFFFF6B9D), // 핑크색
    '평온': Color(0xFF4ECDC4), // 청록색
    '화남': Color(0xFFFF6B6B), // 빨간색
    '불안': Color(0xFF9B59B6), // 보라색
    '피곤': Color(0xFF95A5A6), // 회색
    '생각 많음': Color(0xFF6E6654), // 갈색
  };

  // 감정 태그별 배경 색상 (투명도 적용)
  static const Map<String, Color> emotionBackgroundColors = {
    '기쁨': Color(0x1AFCD843), // 노란색 10%
    '슬픔': Color(0x1A6B73FF), // 파란색 10%
    '설렘': Color(0x1AFF6B9D), // 핑크색 10%
    '평온': Color(0x1A4ECDC4), // 청록색 10%
    '화남': Color(0x1AFF6B6B), // 빨간색 10%
    '불안': Color(0x1A9B59B6), // 보라색 10%
    '피곤': Color(0x1A95A5A6), // 회색 10%
    '생각 많음': Color(0x1A6E6654), // 갈색 10%
  };
}
