import 'package:firebase_auth/firebase_auth.dart';
import '../utils/app_logger.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../services/fallback_auth_service.dart';
import '../firebase_config.dart';

class UnifiedAuthController extends GetxController {
  FirebaseAuth? _auth;
  FirebaseFirestore? _firestore;
  GoogleSignIn? _googleSignIn;

  RxBool isLoading = false.obs;
  Rx<User?> firebaseUser = Rx<User?>(null);
  // Kept for main.dart auth-state listener compatibility
  Rx<Map<String, dynamic>?> fallbackUser = Rx<Map<String, dynamic>?>(null);

  @override
  void onInit() {
    super.onInit();
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    try {
      await FirebaseConfig.initialize();
      _auth = FirebaseAuth.instance;
      _firestore = FirebaseFirestore.instance;
      _googleSignIn = GoogleSignIn(
        clientId:
            '95265449953-72omd189s6ksuaus8ojg450e8985a8rh.apps.googleusercontent.com',
        scopes: ['email', 'profile'],
      );
      firebaseUser.bindStream(_auth!.authStateChanges());
    } catch (e) {
      AppLogger.info('âŒ Auth initialization failed: $e');
    }
  }

  bool get isLoggedIn => firebaseUser.value != null;

  User? get currentUser => firebaseUser.value;

  Map<String, dynamic>? get currentUserInfo {
    final user = firebaseUser.value;
    if (user == null) return null;
    return {
      'uid': user.uid,
      'email': user.email,
      'displayName': user.displayName,
      'isAnonymous': user.isAnonymous,
      'provider': 'firebase',
    };
  }

  Future<Map<String, dynamic>> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      final cred = await _auth!
          .signInWithEmailAndPassword(email: email.trim(), password: password)
          .timeout(const Duration(seconds: 10));
      isLoading.value = false;
      return {'success': true, 'message': 'Welcome back!', 'user': cred.user};
    } on FirebaseAuthException catch (e) {
      isLoading.value = false;
      return {'success': false, 'message': _authError(e), 'errorCode': e.code};
    } catch (e) {
      isLoading.value = false;
      return {'success': false, 'message': 'Sign in failed: $e'};
    }
  }

  Future<Map<String, dynamic>> signUpWithEmailPassword({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      isLoading.value = true;
      final cred = await _auth!
          .createUserWithEmailAndPassword(email: email.trim(), password: password)
          .timeout(const Duration(seconds: 10));
      await cred.user?.updateDisplayName(name);
      isLoading.value = false;
      return {'success': true, 'message': 'Account created!', 'user': cred.user};
    } on FirebaseAuthException catch (e) {
      isLoading.value = false;
      return {'success': false, 'message': _authError(e), 'errorCode': e.code};
    } catch (e) {
      isLoading.value = false;
      return {'success': false, 'message': 'Sign up failed: $e'};
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth!.sendPasswordResetEmail(email: email);
  }

  Future<Map<String, dynamic>> signInAnonymously() async {
    try {
      isLoading.value = true;
      await _auth!.signInAnonymously().timeout(const Duration(seconds: 10));
      isLoading.value = false;
      return {'success': true, 'message': 'Welcome, Guest!'};
    } catch (e) {
      isLoading.value = false;
      return {'success': false, 'message': 'Guest sign in failed: $e'};
    }
  }

  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      isLoading.value = true;
      await _googleSignIn!.signOut();

      final googleUser = await _googleSignIn!
          .signIn()
          .timeout(const Duration(seconds: 30));
      if (googleUser == null) {
        isLoading.value = false;
        return {'success': false, 'message': 'Google sign in cancelled', 'cancelled': true};
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCred = await _auth!
          .signInWithCredential(credential)
          .timeout(const Duration(seconds: 15));
      final user = userCred.user!;

      await _firestore!.collection('users').doc(user.uid).set({
        'email': user.email,
        'displayName': user.displayName ?? user.email?.split('@')[0] ?? 'User',
        'photoURL': user.photoURL,
        'lastLoginAt': FieldValue.serverTimestamp(),
        'provider': 'google',
      }, SetOptions(merge: true));

      isLoading.value = false;
      return {'success': true, 'message': 'Signed in with Google!', 'user': user};
    } catch (e) {
      isLoading.value = false;
      final msg = e.toString();
      if (msg.contains('network_error') || msg.contains('NetworkError')) {
        return {'success': false, 'message': 'Network error. Check your connection.'};
      }
      if (msg.contains('sign_in_canceled') || msg.contains('cancelled')) {
        return {'success': false, 'message': 'Google sign in cancelled', 'cancelled': true};
      }
      return {'success': false, 'message': 'Google sign in failed: $e'};
    }
  }

  Future<void> signOut() async {
    try {
      await _auth?.signOut();
      await FallbackAuthService.signOut();
      fallbackUser.value = null;
    } catch (e) {
      AppLogger.info('âŒ Sign out error: $e');
    }
  }

  String _authError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':      return 'No account found with this email.';
      case 'wrong-password':      return 'Incorrect password.';
      case 'invalid-credential':  return 'Invalid email or password.';
      case 'email-already-in-use':return 'This email is already registered.';
      case 'weak-password':       return 'Password is too weak.';
      case 'invalid-email':       return 'Invalid email address.';
      case 'user-disabled':       return 'Account disabled. Contact support.';
      case 'too-many-requests':   return 'Too many attempts. Try again later.';
      case 'network-request-failed': return 'Network error. Check your connection.';
      default: return e.message ?? 'Authentication failed.';
    }
  }
}

