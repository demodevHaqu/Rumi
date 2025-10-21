import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/color_schemes.dart';
import '../../data/models/diary.dart';
import '../../widgets/roomie_button.dart';
import '../../widgets/tag_button.dart';
import '../../app.dart';
import 'diary_provider.dart';

/// 일기 작성 화면
class DiaryFormPage extends StatefulWidget {
  final Diary? existingDiary;

  const DiaryFormPage({super.key, this.existingDiary});

  @override
  State<DiaryFormPage> createState() => _DiaryFormPageState();
}

class _DiaryFormPageState extends State<DiaryFormPage> {
  late TextEditingController _contentController;
  late List<String> _selectedTags;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _contentController = TextEditingController(
      text: widget.existingDiary?.content ?? '',
    );
    _selectedTags = List.from(widget.existingDiary?.tags ?? []);
  }

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  void _toggleTag(String tag) {
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
      } else {
        _selectedTags.add(tag);
      }
    });
  }

  Future<void> _saveDiary() async {
    if (_contentController.text.trim().isEmpty) {
      _showSnackBar('일기 내용을 입력해주세요.');
      return;
    }

    if (_selectedTags.isEmpty) {
      _showSnackBar('감정 태그를 하나 이상 선택해주세요.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final diaryProvider = context.read<DiaryProvider>();
      final now = DateTime.now();

      final diary = Diary(
        id: widget.existingDiary?.id ?? 0, // 새 일기는 0으로 설정 (Supabase에서 자동 생성)
        date: widget.existingDiary?.date ?? now,
        content: _contentController.text.trim(),
        tags: _selectedTags,
        createdAt: widget.existingDiary?.createdAt ?? now,
        updatedAt: now,
      );

      // DiaryProvider를 통해 저장 (Supabase + 로컬 DB)
      await diaryProvider.saveDiary(diary);

      if (mounted) {
        HapticFeedback.mediumImpact();
        _showSnackBar(
          widget.existingDiary != null ? '일기가 수정되었습니다.' : '일기가 저장되었습니다.',
          isSuccess: true,
        );

        // 잠시 후 일기 목록 페이지로 이동
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            // 홈페이지로 돌아가서 일기 탭이 활성화되도록 함
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => const MainNavigationPage(initialIndex: 1),
              ),
              (route) => false,
            );
          }
        });
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('일기 저장 중 오류가 발생했습니다.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showSnackBar(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isSuccess ? Colors.green : Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingDiary != null;
    final dateFormatter = DateFormat('yyyy.MM.dd(E)', 'ko_KR');
    final displayDate = isEditing
        ? dateFormatter.format(widget.existingDiary!.date)
        : dateFormatter.format(DateTime.now());

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA), // Figma 배경색
      body: SafeArea(
        child: Column(
          children: [
            // 커스텀 헤더
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // 뒤로가기 버튼
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: const Icon(
                        Icons.arrow_back_ios,
                        size: 18,
                        color: Color(0xFF262626),
                      ),
                    ),
                  ),

                  // 제목
                  const Text(
                    '일기',
                    style: TextStyle(
                      fontFamily: 'Pretendard',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1C1C1D),
                    ),
                  ),

                  // 빈 공간 (연필 아이콘 제거)
                  SizedBox(width: 24, height: 24),
                ],
              ),
            ),

            // 날짜 표시
            Center(
              child: Text(
                displayDate,
                style: const TextStyle(
                  fontFamily: 'Pretendard',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF8A8A8A),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // 메인 콘텐츠
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 일기 내용 입력
                    Expanded(
                      child: TextField(
                        controller: _contentController,
                        maxLines: null,
                        expands: true,
                        textAlignVertical: TextAlignVertical.top,
                        autofocus: true,
                        keyboardType: TextInputType.multiline,
                        textInputAction: TextInputAction.newline,
                        enableInteractiveSelection: true,
                        enableSuggestions: true,
                        autocorrect: true,
                        smartDashesType: SmartDashesType.enabled,
                        smartQuotesType: SmartQuotesType.enabled,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(1000),
                        ],
                        decoration: InputDecoration(
                          hintText: isEditing
                              ? '일기 내용을 수정해보세요...'
                              : '오늘의 기억을 자유롭게 적어보세요...',
                          hintStyle: const TextStyle(
                            color: Color(0xFF787878),
                            fontFamily: 'Pretendard',
                            fontSize: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: const BorderSide(
                              color: AppColorSchemes.primaryYellow,
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.all(22),
                        ),
                        style: const TextStyle(
                          fontFamily: 'Pretendard',
                          fontSize: 14,
                          height: 1.5,
                          color: Color(0xFF1C1C1D),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // 감정 태그 선택
                    Text(
                      isEditing ? '감정 태그를 수정해주세요' : '오늘의 감정을 선택해주세요',
                      style: const TextStyle(
                        fontFamily: 'Pretendard',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E1E1E),
                      ),
                    ),
                    const SizedBox(height: 16),

                    TagButtonList(
                      selectedTags: _selectedTags,
                      onTagToggle: _toggleTag,
                      isSmall: false,
                      isScrollable: false,
                    ),

                    const SizedBox(height: 32),

                    // 저장 버튼
                    Center(
                      child: RoomieButton(
                        text: isEditing ? '수정하기' : '저장하기',
                        onPressed: _isLoading ? null : _saveDiary,
                        isLoading: _isLoading,
                      ),
                    ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
