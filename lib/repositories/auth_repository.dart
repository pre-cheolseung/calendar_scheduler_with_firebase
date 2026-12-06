import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthRepository {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  bool _isGoogleInitialized = false;

  // Firebase 콘솔 → Authentication > Sign-in method > Google 항목 > SDK 구성 > 웹 클라이언트 ID
  // 또는 google-services.json의 client_type: 3 바로 위에 적힌 "client_id" 값
  static const String _webClientId = '627259453558-nlpg13i1uqt1ptcc5cffqt43qbc2tfd9.apps.googleusercontent.com';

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

  // 구글 소셜 로그인
  Future<User?> signInWithGoogle() async {
    if (!_isGoogleInitialized) {
      await _googleSignIn.initialize(
        serverClientId: _webClientId,   // Android 계정 선택 팝업
      );
      _isGoogleInitialized = true;
    }

    try {
      // 구글 계정 선택 창 열기 (signIn -> authenticate로 변경)
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();

      // 구글 인증 토큰(idToken) 수신
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      if (googleAuth.idToken == null) return null;

      // Firebase용 자격 증명 생성 후 로그인 (idToken만으로 인증 가능)
      final OAuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final userCredential =
          await _firebaseAuth.signInWithCredential(credential);
      return userCredential.user;
    } on GoogleSignInException catch (e) {
      // 사용자가 창을 닫아 취소한 경우 에러 대신 null 반환
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
      rethrow;
    }
  }

  // 로그아웃 (Firebase + Google 세션 모두 종료)
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    if (_isGoogleInitialized) {
      await _googleSignIn.signOut();
    }
  }
}