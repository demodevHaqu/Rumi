import 'package:flutter/foundation.dart';
import '../../data/models/diary.dart';
import '../../data/repository/supabase_diary_repository.dart';

/// 일기 데이터를 관리하는 Provider
class DiaryProvider with ChangeNotifier {
  final SupabaseDiaryRepository _supabaseRepository = SupabaseDiaryRepository();
  List<Diary> _diaries = [];
  List<String> _selectedFilterTags = [];
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  // Getters
  List<Diary> get diaries => _getFilteredDiaries();
  List<String> get selectedFilterTags => _selectedFilterTags;
  DateTime get selectedDate => _selectedDate;
  bool get isLoading => _isLoading;

  /// 일기 목록 새로고침
  Future<void> refreshDiaries() async {
    _setLoading(true);
    try {
      _diaries = await _supabaseRepository.getAllDiaries();
      notifyListeners();
    } catch (e) {
      debugPrint('일기 목록 새로고침 실패: $e');
      // 에러 발생 시 빈 목록으로 설정
      _diaries = [];
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  /// 특정 날짜의 일기 조회
  Future<void> loadDiariesByDate(DateTime date) async {
    _setLoading(true);
    try {
      _selectedDate = date;
      // 모든 일기를 가져온 후 필터링은 _getFilteredDiaries()에서 처리
      _diaries = await _supabaseRepository.getAllDiaries();
      notifyListeners();
    } catch (e) {
      debugPrint('날짜별 일기 조회 실패: $e');
      // 에러 발생 시 빈 목록으로 설정
      _diaries = [];
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  /// 태그 필터 토글
  void toggleTagFilter(String tag) {
    if (_selectedFilterTags.contains(tag)) {
      _selectedFilterTags = _selectedFilterTags.where((t) => t != tag).toList();
    } else {
      _selectedFilterTags = [..._selectedFilterTags, tag];
    }
    notifyListeners();
  }

  /// 모든 태그 필터 초기화
  void clearTagFilters() {
    _selectedFilterTags = [];
    // 날짜 필터는 초기화하지 않음 (사용자가 선택한 날짜 유지)
    notifyListeners();
  }

  /// 날짜 필터 초기화 (모든 일기 표시)
  void clearDateFilter() {
    final today = DateTime.now();
    _selectedDate = today;
    notifyListeners();
  }

  /// 선택된 날짜 설정
  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  /// 특정 월의 일기만 필터링
  Future<void> filterByMonth(DateTime month) async {
    _setLoading(true);
    try {
      // 월의 첫째 날로 설정하여 월별 필터링 활성화
      final startDate = DateTime(month.year, month.month, 1);
      _selectedDate = startDate;

      // 모든 일기를 가져온 후 필터링은 _getFilteredDiaries()에서 처리
      _diaries = await _supabaseRepository.getAllDiaries();

      debugPrint('=== 월별 필터링 ===');
      debugPrint('선택된 월: ${month.year}년 ${month.month}월');
      debugPrint('전체 일기 수: ${_diaries.length}');
      debugPrint('==================');

      notifyListeners();
    } catch (e) {
      debugPrint('월별 필터링 실패: $e');
      // 에러 발생 시 빈 목록으로 설정
      _diaries = [];
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  /// 일기 저장
  Future<Diary> saveDiary(Diary diary) async {
    try {
      // Supabase에 직접 저장 (ID는 Supabase에서 자동 생성)
      final savedDiary = await _supabaseRepository.saveDiary(diary);

      // 로컬 목록 업데이트
      final existingIndex = _diaries.indexWhere((d) => d.id == diary.id);
      if (existingIndex >= 0) {
        _diaries[existingIndex] = savedDiary;
      } else {
        _diaries.insert(0, savedDiary);
      }

      notifyListeners();
      return savedDiary;
    } catch (e) {
      debugPrint('일기 저장 실패: $e');
      rethrow; // 에러를 다시 던져서 UI에서 처리할 수 있도록 함
    }
  }

  /// 일기 삭제
  Future<void> deleteDiary(int id) async {
    try {
      await _supabaseRepository.deleteDiary(id);
      _diaries.removeWhere((diary) => diary.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('일기 삭제 실패: $e');
      rethrow; // 에러를 다시 던져서 UI에서 처리할 수 있도록 함
    }
  }

  /// 월별 통계 조회
  Future<Map<String, int>> getMonthlyStats(DateTime month) async {
    try {
      return await _supabaseRepository.getMonthlyStats(month);
    } catch (e) {
      debugPrint('월별 통계 조회 실패: $e');
      return {'total': 0};
    }
  }

  /// 태그별 통계 조회
  Future<Map<String, int>> getTagStats() async {
    try {
      return await _supabaseRepository.getTagStats();
    } catch (e) {
      debugPrint('태그 통계 조회 실패: $e');
      return {};
    }
  }

  /// 최근 N일간 일기 조회
  Future<List<Diary>> getRecentDiaries(int days) async {
    try {
      return await _supabaseRepository.getRecentDiaries(days);
    } catch (e) {
      debugPrint('최근 일기 조회 실패: $e');
      return [];
    }
  }

  /// 일기 검색
  Future<List<Diary>> searchDiaries(String query) async {
    try {
      return await _supabaseRepository.searchDiaries(query);
    } catch (e) {
      debugPrint('일기 검색 실패: $e');
      return [];
    }
  }

  /// 필터링된 일기 목록 반환
  List<Diary> _getFilteredDiaries() {
    List<Diary> filtered = List.from(_diaries);

    // 날짜 필터 적용
    final today = DateTime.now();
    final isDateFiltered =
        _selectedDate.year != today.year ||
        _selectedDate.month != today.month ||
        _selectedDate.day != today.day;

    if (isDateFiltered) {
      // 선택된 날짜가 해당 월의 1일이면 월별 필터링
      if (_selectedDate.day == 1) {
        filtered = filtered.where((diary) {
          return diary.date.year == _selectedDate.year &&
              diary.date.month == _selectedDate.month;
        }).toList();
      } else {
        // 특정 날짜 필터링 (정확한 날짜 매칭)
        filtered = filtered.where((diary) {
          return diary.date.year == _selectedDate.year &&
              diary.date.month == _selectedDate.month &&
              diary.date.day == _selectedDate.day;
        }).toList();
      }
    }

    // 태그 필터 적용
    if (_selectedFilterTags.isNotEmpty) {
      filtered = filtered.where((diary) {
        return _selectedFilterTags.any((tag) => diary.tags.contains(tag));
      }).toList();
    }

    return filtered;
  }

  /// 로딩 상태 설정
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// 초기화
  @override
  void dispose() {
    super.dispose();
  }
}
