import 'package:hive_flutter/hive_flutter.dart';
import '../models/diary.dart';
import '../../core/constants/app_constants.dart';

/// Hive 데이터베이스 관리 클래스
class DiaryDB {
  static late Box<Diary> _diaryBox;
  static late Box<Map> _settingsBox;

  /// 데이터베이스 초기화
  static Future<void> init() async {
    await Hive.initFlutter();

    // Diary 모델 어댑터 등록
    Hive.registerAdapter(DiaryAdapter());

    // 박스 열기
    _diaryBox = await Hive.openBox<Diary>(AppConstants.diaryBoxName);
    _settingsBox = await Hive.openBox<Map>(AppConstants.settingsBoxName);
  }

  /// 일기 저장
  static Future<void> saveDiary(Diary diary) async {
    await _diaryBox.put(diary.id, diary);
  }

  /// 일기 조회 (ID로)
  static Diary? getDiary(int id) {
    return _diaryBox.get(id);
  }

  /// 모든 일기 조회
  static List<Diary> getAllDiaries() {
    return _diaryBox.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date)); // 최신순 정렬
  }

  /// 특정 날짜의 일기 조회
  static List<Diary> getDiariesByDate(DateTime date) {
    final allDiaries = _diaryBox.values.toList();
    print('=== DiaryDB.getDiariesByDate ===');
    print('검색 대상 날짜: ${date.year}-${date.month}-${date.day}');
    print('전체 일기 수: ${allDiaries.length}');

    for (final diary in allDiaries) {
      print('일기 ID ${diary.id}: ${diary.date.year}-${diary.date.month}-${diary.date.day}');
    }

    final filteredDiaries = allDiaries
        .where(
          (diary) =>
              diary.date.year == date.year &&
              diary.date.month == date.month &&
              diary.date.day == date.day,
        )
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    print('필터링된 일기 수: ${filteredDiaries.length}');
    print('===============================');

    return filteredDiaries;
  }

  /// 특정 태그가 포함된 일기 조회
  static List<Diary> getDiariesByTag(String tag) {
    return _diaryBox.values.where((diary) => diary.tags.contains(tag)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// 특정 기간의 일기 조회
  static List<Diary> getDiariesByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) {
    return _diaryBox.values
        .where(
          (diary) =>
              diary.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
              diary.date.isBefore(endDate.add(const Duration(days: 1))),
        )
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// 일기 수정
  static Future<void> updateDiary(Diary diary) async {
    final updatedDiary = diary.copyWith(updatedAt: DateTime.now());
    await _diaryBox.put(diary.id, updatedDiary);
  }

  /// 일기 삭제
  static Future<void> deleteDiary(int id) async {
    await _diaryBox.delete(id);
  }

  /// 다음 ID 생성
  static int getNextId() {
    if (_diaryBox.isEmpty) return 1;
    return _diaryBox.values
            .map((diary) => diary.id)
            .reduce((a, b) => a > b ? a : b) +
        1;
  }

  /// 오늘 일기 존재 여부 확인
  static bool hasTodayDiary() {
    return _diaryBox.values.any((diary) => diary.isToday);
  }

  /// 오늘 일기 조회
  static Diary? getTodayDiary() {
    return _diaryBox.values.cast<Diary?>().firstWhere(
      (diary) => diary?.isToday ?? false,
      orElse: () => null,
    );
  }

  /// 월별 일기 통계
  static Map<String, int> getMonthlyStats(DateTime month) {
    final diaries = getDiariesByDateRange(
      DateTime(month.year, month.month, 1),
      DateTime(month.year, month.month + 1, 0),
    );

    final Map<String, int> stats = {};
    for (final diary in diaries) {
      for (final tag in diary.tags) {
        stats[tag] = (stats[tag] ?? 0) + 1;
      }
    }

    return stats;
  }

  /// 설정 저장
  static Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBox.put(key, {
      'value': value,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  /// 설정 조회
  static T? getSetting<T>(String key) {
    final setting = _settingsBox.get(key);
    if (setting != null && setting['value'] is T) {
      return setting['value'] as T;
    }
    return null;
  }

  /// 데이터베이스 닫기
  static Future<void> close() async {
    await _diaryBox.close();
    await _settingsBox.close();
  }

  /// 모든 데이터 삭제 (개발/테스트용)
  static Future<void> clearAll() async {
    await _diaryBox.clear();
    await _settingsBox.clear();
  }
}
