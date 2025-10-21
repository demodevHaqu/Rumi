# 루미 일기 앱 개발 로그

## 📋 프로젝트 개요
- **프로젝트명**: 루미 (Roomie) - 감정 일기 앱
- **플랫폼**: Flutter (iOS/Android)
- **개발 기간**: 2025년 1월
- **디자인**: Figma 기반

## 🎯 앱 핵심 컨셉
- 로그인 없는 초간단 일기 앱
- "오늘 하루를 간단히 기록"하는 것에 초점
- 저장된 일기는 **날짜 + 감정 태그** 단위로 조회 가능
- 한 달 단위 감정 보고서 자동 생성
- **라이트 모드 / 다크 모드 지원**

## 🏗️ 프로젝트 구조
```
lib/
├── main.dart               # 앱 진입점 (ThemeMode 적용)
├── app.dart                # MaterialApp 정의
│
├── core/                   # 공통 자원
│   ├── theme/              # 라이트/다크 테마 정의
│   │   ├── app_theme.dart
│   │   └── color_schemes.dart
│   ├── constants/          # 앱 공통 상수 (태그 리스트 등)
│   │   └── app_constants.dart
│   └── utils.dart          # 공통 유틸
│
├── data/                   # 데이터 계층
│   ├── models/
│   │   └── diary.dart      # Diary 모델 정의
│   ├── db/
│   │   └── diary_db.dart   # Hive DB 관리
│   └── repository/
│       └── diary_repo.dart # 저장/조회 추상화 레이어
│
├── features/               # 기능별 모듈
│   ├── diary/              # 일기 관련
│   │   ├── diary_page.dart
│   │   ├── diary_detail.dart
│   │   ├── diary_form_page.dart
│   │   ├── diary_list_page.dart
│   │   └── diary_provider.dart
│   ├── report/             # 보고서
│   │   └── report_page.dart
│   └── home/
│       └── home_page.dart
│
└── widgets/                # 재사용 위젯
    ├── tag_button.dart
    ├── roomie_button.dart
    └── emotion_chart.dart
```

## 📱 주요 화면 및 플로우

### 1. 홈 화면 (HomePage)
- **위치**: `lib/features/home/home_page.dart`
- **기능**: 온보딩 화면, "루미 시작하기" 버튼
- **특징**: 
  - Pacifico 폰트 적용된 "Roomie" 로고
  - 왼쪽 정렬된 텍스트
  - 캐릭터 이미지 배치 (메인 캐릭터 + 작은 캐릭터)
  - 하단 탭바 숨김

### 2. 일기 작성 화면 (DiaryFormPage)
- **위치**: `lib/features/diary/diary_form_page.dart`
- **기능**: 새 일기 작성 및 기존 일기 수정
- **특징**:
  - 커스텀 헤더 (뒤로가기 + 제목 + 수정 버튼)
  - 현재 날짜 표시 (한국어 형식)
  - 감정 태그 선택 (다중 선택 가능)
  - 저장 완료 후 자동으로 일기 목록 페이지로 이동

### 3. 일기 목록 화면 (DiaryListPage)
- **위치**: `lib/features/diary/diary_list_page.dart`
- **기능**: 저장된 일기들 목록 표시 및 수정
- **특징**:
  - 캘린더 뷰
  - 태그 필터링
  - 일기 카드 형태로 표시
  - 일기 클릭 시 수정 모드로 이동

### 4. 보고서 화면 (ReportPage)
- **위치**: `lib/features/report/report_page.dart`
- **기능**: 월별 감정 통계 및 차트
- **특징**: 감정 태그 분포 시각화

## 🎨 디자인 시스템

### 색상 팔레트
- **배경색**: `#F7F8FA` (연한 회색)
- **텍스트**: `#1E1E1E`, `#787878`, `#8A8A8A`
- **브랜드 컬러**: `#FEAE22` (노란색)
- **감정 태그별 색상**:
  - 기쁨: `#FCD843` (노란색)
  - 슬픔: `#6B73FF` (파란색)
  - 설렘: `#FF6B9D` (핑크색)
  - 평온: `#4ECDC4` (청록색)
  - 화남: `#FF6B6B` (빨간색)
  - 불안: `#9B59B6` (보라색)
  - 피곤: `#95A5A6` (회색)
  - 생각 많음: `#6E6654` (갈색)

### 타이포그래피
- **로고**: Pacifico 폰트 (Google Fonts)
- **본문**: Pretendard 폰트
- **크기**: 12px ~ 42px

## 🔧 기술 스택

### 핵심 기술
- **Flutter**: 3.9.2+
- **Dart**: 최신 버전
- **Hive**: 로컬 데이터베이스
- **Provider**: 상태 관리

### 주요 패키지
```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.2
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  intl: ^0.19.0
  google_fonts: ^6.2.1
  fl_chart: ^0.69.0
```

## 🚀 주요 개발 이슈 및 해결

### 1. Figma 디자인 구현
**문제**: Figma 디자인과 실제 구현 간 차이
**해결**:
- Figma MCP를 통한 정확한 디자인 분석
- 텍스트 정렬을 중앙에서 왼쪽으로 변경
- 캐릭터 이미지 위치 조정
- 색상 및 폰트 정확히 매칭

### 2. Pacifico 폰트 적용
**문제**: 커스텀 폰트가 표시되지 않음
**해결**:
- `google_fonts` 패키지 추가
- `GoogleFonts.pacifico()` 사용
- `pubspec.yaml`에 패키지 의존성 추가

### 3. intl 로케일 에러
**문제**: `LocaleDataException` 발생
**해결**:
- `main.dart`에서 `initializeDateFormatting('ko_KR', null)` 초기화
- 한국어 날짜 형식 지원

### 4. 네비게이션 히스토리 에러
**문제**: `_history.isNotEmpty` assertion 실패
**해결**:
- `pushAndRemoveUntil` → `pushReplacement` 변경
- 안전한 네비게이션 로직 구현

### 5. 하단 탭바 관리
**문제**: 일기 작성 페이지에서 하단 탭바 표시 여부
**해결**:
- 홈페이지: 하단 탭바 숨김
- 일기/보고서 페이지: 하단 탭바 표시
- 일기 작성 페이지: 독립 페이지로 분리

## 📊 데이터 모델

### Diary 모델
```dart
class Diary {
  final int id;
  final DateTime date;
  final String content;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;
}
```

### 감정 태그
```dart
static const List<String> emotionTags = [
  '기쁨', '슬픔', '설렘', '평온', 
  '화남', '불안', '피곤', '생각 많음'
];
```

## 🔄 사용자 플로우

### 일기 작성 플로우
1. **홈페이지** → "루미 시작하기" 버튼 클릭
2. **일기 작성 페이지** → 내용 작성 + 감정 태그 선택
3. **저장하기** → 자동으로 일기 목록 페이지로 이동
4. **일기 목록** → 저장된 일기 확인

### 일기 수정 플로우
1. **일기 목록** → 수정할 일기 클릭
2. **일기 작성 페이지** → 기존 내용 수정
3. **수정하기** → 자동으로 일기 목록 페이지로 이동

### 네비게이션 플로우
- **홈페이지**: 하단 탭바 없음
- **일기 탭**: 일기 목록 페이지
- **보고서 탭**: 감정 통계 페이지
- **중앙 캐릭터**: 홈페이지로 이동

## 🎯 향후 개발 계획

### Phase 1 (완료)
- [x] 기본 UI/UX 구현
- [x] 일기 작성/수정 기능
- [x] 감정 태그 시스템
- [x] 로컬 데이터 저장

### Phase 2 (진행 예정)
- [ ] 감정 통계 및 차트
- [ ] 캘린더 뷰 개선
- [ ] 검색 및 필터링
- [ ] 데이터 백업/복원

### Phase 3 (장기 계획)
- [ ] 클라우드 동기화
- [ ] 소셜 기능
- [ ] AI 감정 분석
- [ ] 다국어 지원

## 📝 개발 노트

### 코드 스타일 가이드
- **컴포넌트 네이밍**: `[Domain][Role][State]` 패턴
- **파일 구조**: Feature-based 모듈화
- **상태 관리**: Provider 패턴
- **데이터베이스**: Hive (로컬 저장)

### 성능 최적화
- 이미지 최적화
- 지연 로딩
- 메모리 관리
- 배터리 효율성

### 접근성
- ARIA 라벨
- 키보드 네비게이션
- 색상 대비
- 폰트 크기 조절

---

**마지막 업데이트**: 2025년 1월 25일  
**개발자**: AI Assistant  
**버전**: 1.0.0
