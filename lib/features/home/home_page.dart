import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/color_schemes.dart';
import '../../widgets/roomie_button.dart';
import '../../admob.dart';
import '../diary/diary_form_page.dart';

/// 홈 화면 (온보딩 화면)
/// Figma 디자인을 기반으로 구현
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorSchemes.darkBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 19.0),
          child: Column(
            children: [
              // Status Bar 영역 (상단 여백)
              const SizedBox(height: 21),

              // 메인 콘텐츠
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 60),

                    // Roomie 로고 (왼쪽 정렬)
                    Text(
                      AppConstants.appName,
                      style: GoogleFonts.pacifico(
                        fontSize: 42,
                        fontWeight: FontWeight.w400,
                        color: AppColorSchemes.lightText,
                      ),
                    ),

                    const SizedBox(height: 17),

                    // 태그라인 (왼쪽 정렬)
                    const Text(
                      AppConstants.appTagline,
                      style: TextStyle(
                        fontFamily: 'Pretendard',
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 50),

                    // 캐릭터 이미지들 - 더 큰 컨테이너로 확장
                    Expanded(
                      child: SizedBox(
                        width: double.infinity,
                        child: Stack(
                          children: [
                            // 메인 캐릭터 - 중앙에서 약간 오른쪽으로 이동
                            Positioned(
                              left: 180 - 19, // 더 오른쪽으로 이동
                              top: 50, // 텍스트와 겹치지 않도록 아래로 이동
                              child: Image.asset(
                                'assets/images/roomie_main_character.png',
                                width: 144,
                                height: 151,
                                fit: BoxFit.contain,
                              ),
                            ),

                            // 작은 캐릭터 - 메인 캐릭터 오른쪽 위에 배치
                            Positioned(
                              left: 300 - 19, // 더 오른쪽으로 이동
                              top: 30, // 텍스트와 겹치지 않도록 조정
                              child: Image.asset(
                                'assets/images/roomie_character.png',
                                width: 76,
                                height: 76,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // AdMob 배너 광고
              Container(
                width: double.infinity,
                height: 50,
                margin: const EdgeInsets.only(bottom: 20),
                child: AdmobHandler().getBannerAd(),
              ),

              // 하단 버튼
              Padding(
                padding: const EdgeInsets.only(bottom: 40.0),
                child: RoomieButton(
                  text: '루미 시작하기',
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const DiaryFormPage(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
