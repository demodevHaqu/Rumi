import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'diary.g.dart';

/// 일기 데이터 모델
@HiveType(typeId: 0)
@JsonSerializable()
class Diary extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  final String content;

  @HiveField(3)
  final List<String> tags;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  final DateTime updatedAt;

  Diary({
    required this.id,
    required this.date,
    required this.content,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
  });

  /// JSON에서 Diary 객체 생성
  factory Diary.fromJson(Map<String, dynamic> json) => _$DiaryFromJson(json);

  /// Diary 객체를 JSON으로 변환
  Map<String, dynamic> toJson() => _$DiaryToJson(this);

  /// Supabase JSON에서 Diary 객체 생성
  factory Diary.fromSupabaseJson(Map<String, dynamic> json) {
    return Diary(
      id: json['id'] as int,
      date: DateTime.parse(json['date'] as String),
      content: json['content'] as String,
      tags: List<String>.from(json['tags'] ?? []),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  /// Diary 객체를 Supabase JSON으로 변환
  Map<String, dynamic> toSupabaseJson() {
    final data = {
      'date': dateString,
      'content': content,
      'tags': tags,
      'updated_at': DateTime.now().toIso8601String(),
    };

    // 새 일기가 아닌 경우에만 ID 포함
    if (id != 0) {
      data['id'] = id;
    }

    return data;
  }

  /// Diary 객체 복사 (일부 필드 수정)
  Diary copyWith({
    int? id,
    DateTime? date,
    String? content,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Diary(
      id: id ?? this.id,
      date: date ?? this.date,
      content: content ?? this.content,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// 날짜 문자열 반환 (YYYY-MM-DD 형식)
  String get dateString {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// 오늘 날짜인지 확인
  bool get isToday {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  @override
  String toString() {
    return 'Diary(id: $id, date: $dateString, content: ${content.length > 20 ? '${content.substring(0, 20)}...' : content}, tags: $tags)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Diary && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
