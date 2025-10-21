import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../app.dart';
import '../diary/diary_provider.dart';

/// 일기 보고서 화면 (Figma 디자인 기반)
class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DiaryProvider>().refreshDiaries();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA), // Figma 디자인 배경색
      appBar: AppBar(
        title: const Text(
          '감정 보고서',
          style: TextStyle(
            fontFamily: 'Pretendard',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1C1C1D),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Color(0xFF262626),
            size: 18,
          ),
          onPressed: () {
            // 홈으로 돌아가기
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => const MainNavigationPage(initialIndex: 0),
              ),
              (route) => false,
            );
          },
        ),
      ),
      body: Consumer<DiaryProvider>(
        builder: (context, diaryProvider, child) {
          return SingleChildScrollView(
            child: Column(
              children: [
                // 달력
                Container(
                  margin: const EdgeInsets.fromLTRB(19, 30, 19, 0),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 7,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: _buildCalendar(diaryProvider),
                ),

                const SizedBox(height: 20),

                // 감정 분포
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 19),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 7,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: _buildEmotionDistribution(diaryProvider),
                ),

                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCalendar(DiaryProvider diaryProvider) {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);
    final firstWeekday = firstDayOfMonth.weekday;

    return Column(
      children: [
        // 달력 헤더
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Icon(Icons.chevron_left, color: Color(0xFF474747), size: 18),
            Text(
              DateFormat('yyyy. M월', 'ko').format(now),
              style: const TextStyle(
                fontFamily: 'Pretendard',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF474747),
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFF474747), size: 18),
          ],
        ),
        const SizedBox(height: 30),

        // 요일 헤더
        Row(
          children: ['일', '월', '화', '수', '목', '금', '토'].map((day) {
            return Expanded(
              child: Center(
                child: Text(
                  day,
                  style: TextStyle(
                    fontFamily: 'Pretendard',
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: day == '일' || day == '토'
                        ? const Color(0xFFFFA100)
                        : const Color(0xFF474747),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),

        // 달력 그리드
        ...List.generate(6, (weekIndex) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Row(
              children: List.generate(7, (dayIndex) {
                final dayNumber = weekIndex * 7 + dayIndex - firstWeekday + 2;
                final isCurrentMonth =
                    dayNumber > 0 && dayNumber <= lastDayOfMonth.day;
                final date = isCurrentMonth
                    ? DateTime(now.year, now.month, dayNumber)
                    : null;

                final hasDiary =
                    date != null &&
                    diaryProvider.diaries.any(
                      (diary) =>
                          diary.date.year == date.year &&
                          diary.date.month == date.month &&
                          diary.date.day == date.day,
                    );

                final isSelected =
                    date != null &&
                    date.year == _selectedDate.year &&
                    date.month == _selectedDate.month &&
                    date.day == _selectedDate.day;

                return Expanded(
                  child: SizedBox(
                    height: 42,
                    child: Center(
                      child: isCurrentMonth
                          ? GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedDate = date!;
                                });
                              },
                              onDoubleTap: () {
                                // 해당 날짜의 일기 목록으로 이동
                                _navigateToDiaryList(date!);
                              },
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSelected
                                      ? const Color(0xFFFEAE22)
                                      : (hasDiary
                                            ? (dayIndex == 0 || dayIndex == 6
                                                  ? const Color(0xFFFFA100)
                                                  : const Color(0xFFFEAE22))
                                            : Colors.transparent),
                                ),
                                child: Center(
                                  child: Text(
                                    dayNumber.toString(),
                                    style: TextStyle(
                                      fontFamily: 'Pretendard',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: isSelected || hasDiary
                                          ? Colors.white
                                          : const Color(0xFF000000),
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : null,
                    ),
                  ),
                );
              }),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildEmotionDistribution(DiaryProvider diaryProvider) {
    // 실제 태그 통계 데이터 가져오기 (비동기)
    return FutureBuilder<Map<String, int>>(
      future: diaryProvider.getTagStats(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFFFEAE22)),
          );
        }

        final tagStats = snapshot.data ?? {};

        // 태그를 빈도순으로 정렬하고 최대 3개까지 선택
        final sortedTags = tagStats.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        final topTags = sortedTags.take(3).toList();

        // 총 일기 수 계산
        final totalDiaries = tagStats.values.fold(
          0,
          (sum, count) => sum + count,
        );

        // 태그별 색상 매핑
        final tagColors = {
          '기쁨': const Color(0xFFFFADF7),
          '슬픔': const Color(0xFF71A0FF),
          '설렘': const Color(0xFFFF6B6B),
          '평온': const Color(0xFF8EE18F),
          '화남': const Color(0xFFFF4757),
          '불안': const Color(0xFFA4B0BE),
          '피곤': const Color(0xFF747D8C),
          '생각 많음': const Color(0xFF9C88FF),
        };

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '감정 분포',
              style: TextStyle(
                fontFamily: 'Pretendard',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF010102),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              totalDiaries > 0
                  ? '총 $totalDiaries개의 일기에서 느낀 감정이에요'
                  : '아직 작성된 일기가 없어요',
              style: const TextStyle(
                fontFamily: 'Pretendard',
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: Color(0xFF92959B),
              ),
            ),
            const SizedBox(height: 20),

            // 감정 분포 차트 (실제 데이터 기반)
            if (topTags.isNotEmpty)
              SizedBox(
                width: double.infinity,
                height: 300,
                child: _buildEmotionChart(topTags, totalDiaries, tagColors),
              )
            else
              Container(
                width: double.infinity,
                height: 300,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F8FA),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: Text(
                    '일기를 작성하면\n감정 분포를 볼 수 있어요',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Pretendard',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF92959B),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildEmotionChart(
    List<MapEntry<String, int>> topTags,
    int totalDiaries,
    Map<String, Color> tagColors,
  ) {
    if (topTags.isEmpty) return const SizedBox.shrink();

    // 비율 계산
    final percentages = topTags.map((entry) {
      return {
        'tag': entry.key,
        'count': entry.value,
        'percentage': (entry.value / totalDiaries * 100).round(),
      };
    }).toList();

    // 크기 계산 - 비율에 따라 더 명확한 차이를 두도록 조정
    final sizes = percentages.map((data) {
      final percentage = data['percentage'] as int;
      // 제곱근을 사용하여 비율 차이를 더 극명하게 만듦
      final normalizedRatio = percentage / 100;
      final sqrtRatio = math.sqrt(normalizedRatio);
      final size = (80 + (sqrtRatio * 100)).clamp(80.0, 180.0);
      return {
        'tag': data['tag'],
        'count': data['count'],
        'percentage': percentage,
        'size': size,
      };
    }).toList();

    return Stack(
      children: [
        // 첫 번째 태그 (가장 큰 원, 상단 중앙)
        if (sizes.isNotEmpty)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: sizes[0]['size'] as double,
                height: sizes[0]['size'] as double,
                decoration: BoxDecoration(
                  color: tagColors[sizes[0]['tag']] ?? const Color(0xFFFFADF7),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '#${sizes[0]['tag']}',
                        style: TextStyle(
                          fontFamily: 'Pretendard',
                          fontSize: (sizes[0]['size'] as double) * 0.1,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${sizes[0]['percentage']}%',
                        style: TextStyle(
                          fontFamily: 'Pretendard',
                          fontSize: (sizes[0]['size'] as double) * 0.08,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

        // 두 번째 태그 (하단 좌측)
        if (sizes.length > 1)
          Positioned(
            bottom: 10,
            left: 20,
            child: Container(
              width: sizes[1]['size'] as double,
              height: sizes[1]['size'] as double,
              decoration: BoxDecoration(
                color: tagColors[sizes[1]['tag']] ?? const Color(0xFF71A0FF),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '#${sizes[1]['tag']}',
                      style: TextStyle(
                        fontFamily: 'Pretendard',
                        fontSize: (sizes[1]['size'] as double) * 0.12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${sizes[1]['percentage']}%',
                      style: TextStyle(
                        fontFamily: 'Pretendard',
                        fontSize: (sizes[1]['size'] as double) * 0.1,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

        // 세 번째 태그 (하단 우측)
        if (sizes.length > 2)
          Positioned(
            bottom: 10,
            right: 20,
            child: Container(
              width: sizes[2]['size'] as double,
              height: sizes[2]['size'] as double,
              decoration: BoxDecoration(
                color: tagColors[sizes[2]['tag']] ?? const Color(0xFF8EE18F),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '#${sizes[2]['tag']}',
                      style: TextStyle(
                        fontFamily: 'Pretendard',
                        fontSize: (sizes[2]['size'] as double) * 0.12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${sizes[2]['percentage']}%',
                      style: TextStyle(
                        fontFamily: 'Pretendard',
                        fontSize: (sizes[2]['size'] as double) * 0.1,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// 해당 날짜의 일기 목록으로 이동
  void _navigateToDiaryList(DateTime date) {
    // DiaryProvider에 선택된 날짜 설정
    final diaryProvider = context.read<DiaryProvider>();
    diaryProvider.setSelectedDate(date);

    // 일기 탭으로 이동 (index 1)
    NavigationController().navigateToTab(1);
  }
}
