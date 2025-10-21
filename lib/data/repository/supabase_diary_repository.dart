import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/diary.dart';
import '../../core/supabase_client.dart';

/// Supabase를 사용한 일기 리포지토리
class SupabaseDiaryRepository {
  SupabaseClient get _supabase {
    if (!SupabaseService.instance.isInitialized) {
      throw Exception('Supabase가 초기화되지 않았습니다.');
    }
    return SupabaseService.instance.client;
  }

  /// 모든 일기 조회
  Future<List<Diary>> getAllDiaries() async {
    try {
      final response = await _supabase
          .from('diaries')
          .select()
          .order('date', ascending: false);

      return (response as List)
          .map((json) => Diary.fromSupabaseJson(json))
          .toList();
    } catch (e) {
      throw Exception('일기 목록 조회 실패: $e');
    }
  }

  /// 특정 날짜의 일기 조회
  Future<Diary?> getDiaryByDate(DateTime date) async {
    try {
      final dateString = _formatDate(date);
      final response = await _supabase
          .from('diaries')
          .select()
          .eq('date', dateString)
          .maybeSingle();

      if (response == null) return null;
      return Diary.fromSupabaseJson(response);
    } catch (e) {
      throw Exception('일기 조회 실패: $e');
    }
  }

  /// 일기 저장
  Future<Diary> saveDiary(Diary diary) async {
    try {
      final data = diary.toSupabaseJson();

      if (diary.id == 0) {
        // 새 일기 생성 - ID를 제거하여 Supabase에서 자동 생성
        data.remove('id');
        final response = await _supabase
            .from('diaries')
            .insert(data)
            .select()
            .single();
        return Diary.fromSupabaseJson(response);
      } else {
        // 기존 일기 수정
        final response = await _supabase
            .from('diaries')
            .update(data)
            .eq('id', diary.id)
            .select()
            .single();
        return Diary.fromSupabaseJson(response);
      }
    } catch (e) {
      throw Exception('일기 저장 실패: $e');
    }
  }

  /// 일기 삭제
  Future<void> deleteDiary(int id) async {
    try {
      await _supabase.from('diaries').delete().eq('id', id);
    } catch (e) {
      throw Exception('일기 삭제 실패: $e');
    }
  }

  /// 특정 월의 일기들 조회
  Future<List<Diary>> getDiariesByMonth(DateTime month) async {
    try {
      final startDate = DateTime(month.year, month.month, 1);
      final endDate = DateTime(month.year, month.month + 1, 0);

      final response = await _supabase
          .from('diaries')
          .select()
          .gte('date', _formatDate(startDate))
          .lte('date', _formatDate(endDate))
          .order('date', ascending: false);

      return (response as List)
          .map((json) => Diary.fromSupabaseJson(json))
          .toList();
    } catch (e) {
      throw Exception('월별 일기 조회 실패: $e');
    }
  }

  /// 태그별 통계 조회
  Future<Map<String, int>> getTagStats() async {
    try {
      final response = await _supabase.from('diaries').select('tags');

      final Map<String, int> tagCounts = {};

      for (final row in response as List) {
        final tags = List<String>.from(row['tags'] ?? []);
        for (final tag in tags) {
          tagCounts[tag] = (tagCounts[tag] ?? 0) + 1;
        }
      }

      return tagCounts;
    } catch (e) {
      throw Exception('태그 통계 조회 실패: $e');
    }
  }

  /// 월별 통계 조회
  Future<Map<String, int>> getMonthlyStats(DateTime month) async {
    try {
      final startDate = DateTime(month.year, month.month, 1);
      final endDate = DateTime(month.year, month.month + 1, 0);

      final response = await _supabase
          .from('diaries')
          .select('date')
          .gte('date', _formatDate(startDate))
          .lte('date', _formatDate(endDate));

      return {'total': (response as List).length};
    } catch (e) {
      throw Exception('월별 통계 조회 실패: $e');
    }
  }

  /// 최근 N일간 일기 조회
  Future<List<Diary>> getRecentDiaries(int days) async {
    try {
      final endDate = DateTime.now();
      final startDate = endDate.subtract(Duration(days: days));

      final response = await _supabase
          .from('diaries')
          .select()
          .gte('date', _formatDate(startDate))
          .lte('date', _formatDate(endDate))
          .order('date', ascending: false);

      return (response as List)
          .map((json) => Diary.fromSupabaseJson(json))
          .toList();
    } catch (e) {
      throw Exception('최근 일기 조회 실패: $e');
    }
  }

  /// 일기 검색
  Future<List<Diary>> searchDiaries(String query) async {
    try {
      final response = await _supabase
          .from('diaries')
          .select()
          .ilike('content', '%$query%')
          .order('date', ascending: false);

      return (response as List)
          .map((json) => Diary.fromSupabaseJson(json))
          .toList();
    } catch (e) {
      throw Exception('일기 검색 실패: $e');
    }
  }

  /// 날짜를 YYYY-MM-DD 형식으로 변환
  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
