import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'data/db/diary_db.dart';
import 'core/supabase_client.dart';
import 'admob.dart';
import 'app.dart';

void main() async {
  try {
    print('🚀 Flutter 앱 시작 중...');
    WidgetsFlutterBinding.ensureInitialized();
    print('✅ WidgetsFlutterBinding 초기화 완료');

    // 화면 방향을 세로로 고정
    print('📱 화면 방향 설정 중...');
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    print('✅ 화면 방향 설정 완료');

    // 환경변수 로드
    print('🔧 환경변수 로드 중...');
    await dotenv.load(fileName: ".env");
    print('✅ 환경변수 로드 완료');

    // Supabase 초기화
    print('🗄️ Supabase 초기화 중...');
    await SupabaseService.initialize();
    print('✅ Supabase 초기화 완료');

    // Hive 데이터베이스 초기화
    print('💾 Hive 데이터베이스 초기화 중...');
    await DiaryDB.init();
    print('✅ Hive 데이터베이스 초기화 완료');

    // intl 로케일 데이터 초기화 (한국어)
    print('🌏 한국어 로케일 초기화 중...');
    await initializeDateFormatting('ko_KR', null);
    print('✅ 한국어 로케일 초기화 완료');

    // AdMob 초기화
    print('📢 AdMob 초기화 중...');
    await AdmobHandler().initialize();
    print('✅ AdMob 초기화 완료');

    print('🎉 모든 초기화 완료! 앱 시작...');
    runApp(const RoomieApp());
  } catch (e, stackTrace) {
    print('❌ 앱 초기화 중 오류 발생: $e');
    print('📍 스택 트레이스: $stackTrace');

    // 오류가 발생해도 최소한의 앱은 실행
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text(
                  '앱 초기화 중 오류가 발생했습니다',
                  style: TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 8),
                Text(
                  '오류: $e',
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
