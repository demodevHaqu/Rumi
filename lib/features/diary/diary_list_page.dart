import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/color_schemes.dart';
import '../../data/models/diary.dart';
import '../../app.dart';
import 'diary_provider.dart';
import 'diary_form_page.dart';

/// 일기 목록 화면 (Figma 디자인 기반)
class DiaryListPage extends StatefulWidget {
  const DiaryListPage({super.key});

  @override
  State<DiaryListPage> createState() => _DiaryListPageState();
}

class _DiaryListPageState extends State<DiaryListPage> {
  final TextEditingController _searchController = TextEditingController();
  final List<Diary> _searchResults = [];
  final bool _isSearching = false;
  DateTime _currentMonth = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DiaryProvider>().refreshDiaries();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showDeleteDialog(Diary diary) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            '일기 삭제',
            style: TextStyle(
              fontFamily: 'Pretendard',
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: const Text(
            '이 일기를 삭제하시겠습니까?\n삭제된 일기는 복구할 수 없습니다.',
            style: TextStyle(fontFamily: 'Pretendard', fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text(
                '취소',
                style: TextStyle(
                  fontFamily: 'Pretendard',
                  color: Color(0xFF666666),
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                try {
                  await context.read<DiaryProvider>().deleteDiary(diary.id);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('일기가 삭제되었습니다.'),
                        backgroundColor: Colors.green,
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('일기 삭제 중 오류가 발생했습니다.'),
                        backgroundColor: Colors.red,
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                }
              },
              child: const Text(
                '삭제',
                style: TextStyle(
                  fontFamily: 'Pretendard',
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showMonthPicker(DiaryProvider diaryProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            '월 선택',
            style: TextStyle(
              fontFamily: 'Pretendard',
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: 12,
              itemBuilder: (context, index) {
                final month = index + 1;
                final isSelectedMonth = month == _currentMonth.month;
                final isCurrentMonth = month == DateTime.now().month;

                return ListTile(
                  title: Text(
                    '${_currentMonth.year}년 $month월',
                    style: TextStyle(
                      fontFamily: 'Pretendard',
                      fontSize: 16,
                      fontWeight: isSelectedMonth
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: isSelectedMonth
                          ? const Color(0xFFFEAE22)
                          : isCurrentMonth
                          ? const Color(0xFF666666)
                          : const Color(0xFF333333),
                    ),
                  ),
                  onTap: () {
                    Navigator.of(context).pop();
                    setState(() {
                      _currentMonth = DateTime(_currentMonth.year, month, 1);
                    });
                    // 해당 월의 데이터로 필터링
                    diaryProvider.filterByMonth(_currentMonth);
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text(
                '닫기',
                style: TextStyle(
                  fontFamily: 'Pretendard',
                  color: Color(0xFF666666),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA), // Figma 디자인 배경색
      appBar: AppBar(
        title: const Text(
          '일기',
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
          return Column(
            children: [
              // 월 표시 및 캘린더
              Container(
                color: Colors.white,
                child: Column(
                  children: [
                    // 월 표시
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            DateFormat('yyyy.MM', 'ko').format(_currentMonth),
                            style: const TextStyle(
                              fontFamily: 'Pretendard',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF343434),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              _showMonthPicker(diaryProvider);
                            },
                            child: const Icon(
                              Icons.keyboard_arrow_down,
                              color: Color(0xFF343434),
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // 가로 스크롤 캘린더
                    Container(
                      height: 130,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _buildHorizontalCalendar(diaryProvider),
                    ),
                  ],
                ),
              ),

              // 태그 필터
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 20,
                ),
                child: _buildTagFilter(diaryProvider),
              ),

              const SizedBox(height: 10),

              // 일기 목록
              Expanded(child: _buildDiaryList(diaryProvider)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHorizontalCalendar(DiaryProvider diaryProvider) {
    final startDate = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final endDate = DateTime(_currentMonth.year, _currentMonth.month + 1, 0);

    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: endDate.day,
      itemBuilder: (context, index) {
        final date = DateTime(startDate.year, startDate.month, index + 1);
        final dayOfWeek = DateFormat('E', 'ko').format(date);
        final dayNumber = (index + 1).toString();
        final hasDiary = diaryProvider.diaries.any(
          (diary) =>
              diary.date.year == date.year &&
              diary.date.month == date.month &&
              diary.date.day == date.day,
        );

        // 선택된 날짜인지 확인
        final isSelected =
            diaryProvider.selectedDate.year == date.year &&
            diaryProvider.selectedDate.month == date.month &&
            diaryProvider.selectedDate.day == date.day;

        return Container(
          width: 52,
          margin: const EdgeInsets.only(right: 8),
          child: Column(
            children: [
              // 요일
              Text(
                dayOfWeek,
                style: TextStyle(
                  fontFamily: 'Pretendard',
                  fontSize: 11.67,
                  fontWeight: FontWeight.w400,
                  color: dayOfWeek == '일' || dayOfWeek == '토'
                      ? const Color(0xFF5C5C5C)
                      : const Color(0xFF5C5C5C),
                ),
              ),
              const SizedBox(height: 8),
              // 날짜 원형 컨테이너
              GestureDetector(
                onTap: () {
                  // 해당 날짜의 일기 필터링
                  diaryProvider.loadDiariesByDate(date);
                },
                child: Container(
                  width: 37.51,
                  height: 37.51,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected
                        ? const Color(0xFFFEAE22) // 선택된 날짜는 주황색
                        : hasDiary
                        ? const Color(0xFFFED94B) // 일기가 있는 날짜는 연한 주황색
                        : Colors.transparent,
                    border: isSelected
                        ? Border.all(color: const Color(0xFFFEAE22), width: 2)
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      dayNumber,
                      style: TextStyle(
                        fontFamily: 'Pretendard',
                        fontSize: 14.17,
                        fontWeight: FontWeight.w400,
                        color: isSelected || hasDiary
                            ? Colors.white
                            : const Color(0xFF5C5C5C),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTagFilter(DiaryProvider diaryProvider) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          // 전체 태그
          GestureDetector(
            onTap: () {
              diaryProvider.clearTagFilters();
              diaryProvider.clearDateFilter();
            },
            child: Container(
              margin: const EdgeInsets.only(right: 7),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: diaryProvider.selectedFilterTags.isEmpty
                    ? const Color(0xFFFEAE22)
                    : Colors.transparent,
                border: Border.all(
                  color: diaryProvider.selectedFilterTags.isEmpty
                      ? const Color(0xFFFEAE22)
                      : const Color(0xFFEDEDED),
                ),
                borderRadius: BorderRadius.circular(100),
              ),
              child: Text(
                '#전체',
                style: TextStyle(
                  fontFamily: 'Pretendard',
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: diaryProvider.selectedFilterTags.isEmpty
                      ? Colors.white
                      : const Color(0xFFB0B0B0),
                ),
              ),
            ),
          ),
          // 다른 태그들
          ...AppConstants.emotionTags.map((tag) {
            final isSelected = diaryProvider.selectedFilterTags.contains(tag);
            return GestureDetector(
              onTap: () {
                diaryProvider.toggleTagFilter(tag);
              },
              child: Container(
                margin: const EdgeInsets.only(right: 7),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFFEAE22)
                      : Colors.transparent,
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFFFEAE22)
                        : const Color(0xFFEDEDED),
                  ),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  '#$tag',
                  style: TextStyle(
                    fontFamily: 'Pretendard',
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    color: isSelected ? Colors.white : const Color(0xFFB0B0B0),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDiaryList(DiaryProvider diaryProvider) {
    final diaries = _isSearching ? _searchResults : diaryProvider.diaries;

    if (diaryProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (diaries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.book_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              _isSearching ? '검색 결과가 없습니다' : '아직 작성된 일기가 없습니다',
              style: TextStyle(
                fontFamily: 'Pretendard',
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            if (!_isSearching)
              Text(
                '첫 번째 일기를 작성해보세요!',
                style: TextStyle(
                  fontFamily: 'Pretendard',
                  fontSize: 14,
                  color: Colors.grey[500],
                ),
              ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0.09),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        itemCount: diaries.length,
        itemBuilder: (context, index) {
          final diary = diaries[index];
          return _buildDiaryCard(diary);
        },
      ),
    );
  }

  Widget _buildDiaryCard(Diary diary) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 일기 카드 헤더 (제목 + 삭제 버튼)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            DiaryFormPage(existingDiary: diary),
                      ),
                    );
                  },
                  child: Text(
                    diary.content.split('\n').first,
                    style: const TextStyle(
                      fontFamily: 'Pretendard',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF343434),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              // 삭제 버튼
              GestureDetector(
                onTap: () {
                  _showDeleteDialog(diary);
                },
                child: Container(
                  padding: const EdgeInsets.all(4),
                  child: const Icon(
                    Icons.delete_outline,
                    size: 18,
                    color: Color(0xFF999999),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // 일기 내용 미리보기
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => DiaryFormPage(existingDiary: diary),
                ),
              );
            },
            child: Text(
              diary.content,
              style: const TextStyle(
                fontFamily: 'Pretendard',
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF92959B),
                height: 1.25,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 8),

          // 날짜와 태그들
          Row(
            children: [
              Text(
                DateFormat('yyyy.M.d (E)', 'ko').format(diary.date),
                style: const TextStyle(
                  fontFamily: 'Pretendard',
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF92959B),
                ),
              ),
              const SizedBox(width: 16),
              // 태그들
              ...diary.tags.take(3).map((tag) {
                return Container(
                  margin: const EdgeInsets.only(right: 8),
                  child: Text(
                    '#$tag',
                    style: TextStyle(
                      fontFamily: 'Pretendard',
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color:
                          AppColorSchemes.emotionColors[tag] ??
                          const Color(0xFF92959B),
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 20),

          // 구분선
          Container(height: 1, color: const Color(0xFFF7F7F7)),
        ],
      ),
    );
  }
}
