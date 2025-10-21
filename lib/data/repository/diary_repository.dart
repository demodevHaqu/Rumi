import '../models/diary.dart';
import '../db/diary_db.dart';

/// 일기 데이터 저장소 추상화 레이어
class DiaryRepository {
  /// 일기 저장
  Future<Diary> saveDiary(Diary diary) async {
    await DiaryDB.saveDiary(diary);
    return diary;
  }

  /// 일기 조회 (ID로)
  Diary? getDiary(int id) {
    return DiaryDB.getDiary(id);
  }

  /// 모든 일기 조회
  List<Diary> getAllDiaries() {
    return DiaryDB.getAllDiaries();
  }

  /// 특정 날짜의 일기 조회
  List<Diary> getDiariesByDate(DateTime date) {
    return DiaryDB.getDiariesByDate(date);
  }

  /// 특정 태그가 포함된 일기 조회
  List<Diary> getDiariesByTag(String tag) {
    return DiaryDB.getDiariesByTag(tag);
  }

  /// 특정 기간의 일기 조회
  List<Diary> getDiariesByDateRange(DateTime startDate, DateTime endDate) {
    return DiaryDB.getDiariesByDateRange(startDate, endDate);
  }

  /// 일기 수정
  Future<void> updateDiary(Diary diary) async {
    await DiaryDB.updateDiary(diary);
  }

  /// 일기 삭제
  Future<void> deleteDiary(int id) async {
    await DiaryDB.deleteDiary(id);
  }

  /// 다음 ID 생성
  int getNextId() {
    return DiaryDB.getNextId();
  }

  /// 오늘 일기 존재 여부 확인
  bool hasTodayDiary() {
    return DiaryDB.hasTodayDiary();
  }

  /// 오늘 일기 조회
  Diary? getTodayDiary() {
    return DiaryDB.getTodayDiary();
  }

  /// 월별 일기 통계
  Map<String, int> getMonthlyStats(DateTime month) {
    return DiaryDB.getMonthlyStats(month);
  }

  /// 일기 검색 (내용 기반)
  List<Diary> searchDiaries(String query) {
    if (query.isEmpty) return getAllDiaries();

    return getAllDiaries()
        .where(
          (diary) =>
              diary.content.toLowerCase().contains(query.toLowerCase()) ||
              diary.tags.any(
                (tag) => tag.toLowerCase().contains(query.toLowerCase()),
              ),
        )
        .toList();
  }

  /// 태그별 일기 개수 통계
  Map<String, int> getTagStats() {
    final Map<String, int> stats = {};
    for (final diary in getAllDiaries()) {
      for (final tag in diary.tags) {
        stats[tag] = (stats[tag] ?? 0) + 1;
      }
    }
    return stats;
  }

  /// 최근 N일간의 일기 조회
  List<Diary> getRecentDiaries(int days) {
    final endDate = DateTime.now();
    final startDate = endDate.subtract(Duration(days: days));
    return getDiariesByDateRange(startDate, endDate);
  }
}
