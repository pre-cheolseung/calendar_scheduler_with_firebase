import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthRepository {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // 주소가 잘리지 않도록 정확한 구글 캘린더 읽기 전용 스코프 생성
  static const List<String> _calendarScopes = <String>[
    'https://www.googleapis.com',
    // 'https://www.googleapis.com/auth/calendar.readonly',
  ];

  // serverClientId는 생략 (android/app/google-services.json의 설정을 자동 인식)
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: _calendarScopes,
    // 안드로이드에서 항상 유효한 새 idToken을 발급받도록 웹 클라이언트 ID 명시
    // serverClientId:
    //     'https://www.googleusercontent.com',
  );

  User? get currentUser => _firebaseAuth.currentUser;   // 현재 로그인된 사용자 객체 (자동 로그인 확인용)

  // 이메일 로그인
  Future<User?> loginWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user;
  }

  // 이메일 회원가입
  Future<User?> registerWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user;
  }

  // 구글 소셜 로그인 (네이티브 팝업으로 로그인 + 캘린더 권한 동시 승인)
  Future<User?> signInWithGoogle() async {
    // 기기 내부에 캐시된 만료 토큰까지 완전히 초기화 (disconnect 사용)
    try {
      await _googleSignIn.disconnect();
    } catch (_) {}

    // // GoogleSignIn(scopes: _calendarScopes)가 계정 선택 + 캘린더 권한 팝업을 함께 요청
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null;

    // await _googleSignIn.requestScopes(_calendarScopes);   // 캘린더 읽기 권한이 아직 승인되지 않았다면 권한 승인 팝업 생성

    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

    // Firebase용 자격 증명 생성 후 로그인
    final OAuthCredential credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    // Firebase 공식 OAuth 창으로 로그인 + 캘린더 권한 허용 동시 진행
    final userCredential =
        await _firebaseAuth.signInWithCredential(credential);
    return userCredential.user;
  }

  // 구글 캘린더 API 호출용 인증 헤더 수신 (이메일 로그인 사용자는 null 반환)
  Future<Map<String, String>?> getGoogleCalendarHeaders() async {
    if (_firebaseAuth.currentUser == null) return null;

    // 구글 로그인 사용자인지 확인
    final isGoogleUser = _firebaseAuth.currentUser!.providerData
        .any((info) => info.providerId == 'google.com');
    if (!isGoogleUser) return null;

    // 현재 로그인된 구글 계정 (앱 재실행 시 조용히 복원)
    final googleUser =
        _googleSignIn.currentUser ?? await _googleSignIn.signInSilently();
    if (googleUser == null) return null;

    return await googleUser.authHeaders;
  }

  // 로그아웃 (Firebase + Google 세션 모두 종료)
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    if (await _googleSignIn.isSignedIn()) {
      await _googleSignIn.signOut();
    }
  }
}