import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'features/home/home_page.dart';
import 'features/diary/diary_list_page.dart';
import 'features/diary/diary_provider.dart';
import 'features/report/report_page.dart';

/// 루미 앱의 메인 MaterialApp
class RoomieApp extends StatelessWidget {
  const RoomieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => DiaryProvider())],
      child: MaterialApp(
        title: 'Roomie',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system, // 시스템 설정에 따라 자동 변경
        home: const MainNavigationPage(),
      ),
    );
  }
}

/// 메인 네비게이션 페이지
class MainNavigationPage extends StatefulWidget {
  final int initialIndex;

  const MainNavigationPage({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

/// 네비게이션 컨트롤러 (외부에서 탭 변경 가능)
class NavigationController {
  static final NavigationController _instance =
      NavigationController._internal();
  factory NavigationController() => _instance;
  NavigationController._internal();

  final ValueNotifier<int> _currentTabNotifier = ValueNotifier<int>(0);

  ValueNotifier<int> get currentTabNotifier => _currentTabNotifier;

  void navigateToTab(int index) {
    _currentTabNotifier.value = index;
  }
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  final List<Widget> _pages = [
    const HomePage(),
    const DiaryListPage(),
    const ReportPage(),
  ];

  @override
  void initState() {
    super.initState();
    // 빌드가 완료된 후에 값을 설정하여 setState 오류 방지
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NavigationController().currentTabNotifier.value = widget.initialIndex;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: NavigationController().currentTabNotifier,
      builder: (context, currentIndex, child) {
        return Scaffold(
          body: IndexedStack(index: currentIndex, children: _pages),
          bottomNavigationBar: currentIndex == 0
              ? null
              : _buildCustomBottomNavigationBar(currentIndex),
        );
      },
    );
  }

  Widget _buildCustomBottomNavigationBar(int currentIndex) {
    return Container(
      height: 80,
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 20,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          // 하단 탭바 배경
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 80,
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Color(0xFFE5E5E5), width: 1.0),
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
            ),
          ),

          // 탭 아이템들
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // 보고서 탭
                _buildTabItem(
                  index: 2,
                  icon: Icons.analytics_outlined,
                  label: '보고서',
                  isActive: currentIndex == 2,
                ),

                // 일기 탭
                _buildTabItem(
                  index: 1,
                  icon: Icons.edit,
                  label: '일기',
                  isActive: currentIndex == 1,
                ),
              ],
            ),
          ),

          // 중앙 캐릭터 버튼
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              child: GestureDetector(
                onTap: () {
                  NavigationController().navigateToTab(0);
                },
                child: Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFAE22).withOpacity(1),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/images/roomie_character_small.png',
                    width: 58,
                    height: 58,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem({
    required int index,
    required IconData icon,
    required String label,
    required bool isActive,
  }) {
    return GestureDetector(
      onTap: () {
        NavigationController().navigateToTab(index);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 24,
            color: isActive ? const Color(0xFFFEAE22) : const Color(0xFFC4C4C4),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Pretendard',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isActive
                  ? const Color(0xFFFEAE22)
                  : const Color(0xFFC4C4C4),
            ),
          ),
        ],
      ),
    );
  }
}

/// 임시 플레이스홀더 페이지
class PlaceholderPage extends StatelessWidget {
  final String title;

  const PlaceholderPage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.construction, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              '$title 기능은\n곧 출시됩니다!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Pretendard',
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
