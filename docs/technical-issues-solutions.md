# 기술 이슈 및 해결 방안

## 📋 개요
이 문서는 루미 일기 앱 개발 과정에서 발생한 기술적 이슈들과 그 해결 방안을 정리합니다.

## 🚨 주요 이슈 및 해결

### 1. Figma 디자인과 실제 구현 간 차이

#### 문제 상황
- Figma 디자인에서 텍스트가 왼쪽 정렬되어 있음
- 실제 구현에서는 중앙 정렬로 되어 있음
- 캐릭터 이미지 위치가 디자인과 다름

#### 해결 방안
```dart
// Before: 중앙 정렬
Column(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [...]
)

// After: 왼쪽 정렬
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [...]
)
```

#### 적용 결과
- ✅ 텍스트가 Figma 디자인과 일치하게 왼쪽 정렬
- ✅ 캐릭터 이미지 위치를 Figma 좌표에 맞게 조정
- ✅ 전체적인 레이아웃이 디자인과 일치

---

### 2. Pacifico 폰트 적용 실패

#### 문제 상황
```dart
// 폰트가 제대로 표시되지 않음
Text(
  'Roomie',
  style: TextStyle(
    fontFamily: 'Pacifico', // 폰트가 로드되지 않음
    fontSize: 42,
  ),
)
```

#### 해결 방안

**1단계: pubspec.yaml에 패키지 추가**
```yaml
dependencies:
  google_fonts: ^6.2.1
```

**2단계: import 추가**
```dart
import 'package:google_fonts/google_fonts.dart';
```

**3단계: Google Fonts 사용**
```dart
Text(
  'Roomie',
  style: GoogleFonts.pacifico(
    fontSize: 42,
    fontWeight: FontWeight.w400,
    color: AppColorSchemes.lightText,
  ),
)
```

**4단계: 패키지 설치**
```bash
flutter pub get
```

#### 적용 결과
- ✅ Pacifico 폰트가 정상적으로 표시
- ✅ Google Fonts를 통한 안정적인 폰트 로딩
- ✅ 자동 캐싱으로 성능 최적화

---

### 3. intl 로케일 데이터 초기화 에러

#### 문제 상황
```
LocaleDataException: Locale data has not been initialized, 
call initializeDateFormatting(<locale>).
```

#### 해결 방안

**1단계: import 추가**
```dart
import 'package:intl/date_symbol_data_local.dart';
```

**2단계: main.dart에서 초기화**
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Hive 데이터베이스 초기화
  await DiaryDB.init();
  
  // intl 로케일 데이터 초기화 (한국어)
  await initializeDateFormatting('ko_KR', null);
  
  runApp(const RoomieApp());
}
```

**3단계: 날짜 포맷팅 사용**
```dart
final dateFormatter = DateFormat('yyyy.MM.dd(E)', 'ko_KR');
final currentDate = dateFormatter.format(now);
```

#### 적용 결과
- ✅ 한국어 날짜 형식이 정상적으로 표시
- ✅ "2025.06.15(일)" 형식으로 출력
- ✅ 로케일 에러 완전 해결

---

### 4. 네비게이션 히스토리 에러

#### 문제 상황
```
Failed assertion: line 5845 pos 12: '_history.isNotEmpty': is not true.
```

#### 문제 원인
- `pushAndRemoveUntil`을 사용할 때 네비게이션 히스토리가 비어있음
- 일기 작성 페이지에서 하단 탭바 네비게이션 시 발생

#### 해결 방안

**Before: 위험한 네비게이션**
```dart
Navigator.of(context).pushAndRemoveUntil(
  MaterialPageRoute(builder: (context) => const HomePage()),
  (route) => false,
);
```

**After: 안전한 네비게이션**
```dart
Navigator.of(context).pushReplacement(
  MaterialPageRoute(builder: (context) => const HomePage()),
);
```

#### 적용 결과
- ✅ 네비게이션 에러 완전 해결
- ✅ 안전한 페이지 전환
- ✅ 사용자 경험 개선

---

### 5. 하단 탭바 관리 복잡성

#### 문제 상황
- 홈페이지에서는 하단 탭바 숨김
- 일기/보고서 페이지에서는 하단 탭바 표시
- 일기 작성 페이지는 독립 페이지

#### 해결 방안

**1단계: 조건부 하단 탭바 표시**
```dart
@override
Widget build(BuildContext context) {
  return Scaffold(
    body: IndexedStack(index: _currentIndex, children: _pages),
    bottomNavigationBar: _currentIndex == 0 ? null : _buildCustomBottomNavigationBar(),
  );
}
```

**2단계: 일기 작성 페이지에서 하단 탭바 제거**
```dart
// 일기 작성 페이지는 독립 페이지로 분리
// 하단 탭바 관련 코드 모두 제거
```

**3단계: 일기 저장 후 자동 이동**
```dart
// 일기 저장 완료 후 일기 목록 페이지로 이동
Navigator.of(context).pushAndRemoveUntil(
  MaterialPageRoute(
    builder: (context) => const MainNavigationPage(initialIndex: 1),
  ),
  (route) => false,
);
```

#### 적용 결과
- ✅ 각 페이지별 적절한 하단 탭바 표시
- ✅ 자연스러운 사용자 플로우
- ✅ 코드 복잡성 감소

---

### 6. 캐릭터 이미지 컨테이너 높이 제한

#### 문제 상황
- 작은 캐릭터가 위쪽으로 이동하면서 잘림
- 고정된 컨테이너 높이로 인한 제약

#### 해결 방안

**Before: 고정 높이**
```dart
Container(
  height: 200, // 고정 높이
  child: Stack(...)
)
```

**After: 유연한 높이**
```dart
Expanded(
  child: Container(
    width: double.infinity,
    child: Stack(...)
  ),
)
```

#### 적용 결과
- ✅ 캐릭터 이미지가 완전히 표시
- ✅ 반응형 레이아웃 구현
- ✅ 다양한 화면 크기 대응

---

## 🔧 개발 환경 설정

### 필수 패키지 설치
```bash
# 프로젝트 의존성 설치
flutter pub get

# iOS 시뮬레이터 실행
flutter run -d ios

# Android 에뮬레이터 실행
flutter run -d android
```

### 개발 도구 설정
```yaml
# pubspec.yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0
  build_runner: ^2.4.13
  json_serializable: ^6.8.0
  hive_generator: ^2.0.1
```

## 🐛 디버깅 팁

### 1. Flutter Inspector 사용
- 위젯 트리 구조 확인
- 레이아웃 문제 진단
- 성능 프로파일링

### 2. 로그 활용
```dart
// 디버그 로그
print('Debug: Current state - $_currentIndex');

// 에러 로그
debugPrint('Error: $e');
```

### 3. Hot Reload 최적화
- 상태 유지하면서 UI 변경
- 빠른 개발 사이클
- 실시간 디버깅

## 📊 성능 최적화

### 1. 이미지 최적화
```dart
// 이미지 크기 최적화
Image.asset(
  'assets/images/roomie_character.png',
  width: 76,
  height: 76,
  fit: BoxFit.contain, // 비율 유지
)
```

### 2. 메모리 관리
```dart
@override
void dispose() {
  _contentController.dispose();
  super.dispose();
}
```

### 3. 상태 관리 최적화
```dart
// Provider를 통한 효율적인 상태 관리
context.read<DiaryProvider>().refreshDiaries();
```

## 🔒 보안 고려사항

### 1. 로컬 데이터 보호
- Hive 데이터베이스 암호화
- 민감한 정보 암호화 저장

### 2. 입력 검증
```dart
// 일기 내용 검증
if (_contentController.text.trim().isEmpty) {
  _showSnackBar('일기 내용을 입력해주세요.');
  return;
}
```

### 3. 에러 처리
```dart
try {
  await repository.saveDiary(diary);
} catch (e) {
  _showSnackBar('일기 저장 중 오류가 발생했습니다.');
}
```

## 📱 플랫폼별 고려사항

### iOS
- Safe Area 처리
- 네비게이션 바 스타일
- 제스처 인식

### Android
- 상태 바 처리
- 뒤로가기 버튼
- 머티리얼 디자인

## 🚀 배포 준비

### 1. 빌드 최적화
```bash
# 릴리즈 빌드
flutter build apk --release
flutter build ios --release
```

### 2. 앱 아이콘 설정
- iOS: `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
- Android: `android/app/src/main/res/`

### 3. 스플래시 스크린
- 앱 시작 화면 설정
- 로딩 애니메이션

---

**문서 작성일**: 2025년 1월 25일  
**마지막 업데이트**: 2025년 1월 25일  
**작성자**: AI Assistant
