import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthenViewModel extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool isLoading = false;
  String? errorMessage;
  UserModel? currentUser;

  /// Register a new user with email and password
  Future<bool> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = UserModel(
        uid: cred.user!.uid,
        fullName: fullName,
        phone: phone,
        email: email,
        image: '',
        role: 'user',
        isActive: true,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('users').doc(user.uid).set(user.toMap());
      currentUser = user;

      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = authErrorMessage(e);
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Login using email and password, and check if the account is blocked
  Future<bool> login({required String email, required String password}) async {
    try {
      isLoading = true;
      errorMessage = null;
      errorMessage = null;
      notifyListeners();

      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = credential.user!.uid;
      final doc = await _firestore.collection('users').doc(uid).get();

      if (!doc.exists) {
        await _auth.signOut();
        errorMessage = "Tài khoản không tồn tại";
        isLoading = false;
        notifyListeners();
        return false;
      }

      final user = UserModel.fromMap(doc.data()!);

      if (!user.isActive) {
        await _auth.signOut();
        errorMessage = "Tài khoản của bạn đã bị chặn bởi quản trị viên";
        isLoading = false;
        notifyListeners();
        return false;
      }

      currentUser = user;

      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = authErrorMessage(e);
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Login with Google account and verify user status
  Future<bool> signInWithGoogle() async {
    try {
      isLoading = true;
      errorMessage = null;
      errorMessage = null;
      notifyListeners();

      final googleSignIn = GoogleSignIn();
      await googleSignIn.signOut();

      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        errorMessage = "Bạn đã hủy đăng nhập Google.";
        isLoading = false;
        notifyListeners();
        return false;
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final firebaseUser = userCredential.user!;

      final doc = await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .get();

      if (!doc.exists) {
        final newUser = UserModel(
          uid: firebaseUser.uid,
          fullName: firebaseUser.displayName ?? 'Người dùng Google',
          phone: firebaseUser.phoneNumber ?? '',
          email: firebaseUser.email ?? '',
          image: firebaseUser.photoURL ?? '',
          role: 'user',
          isActive: true,
          createdAt: DateTime.now(),
        );

        await _firestore
            .collection('users')
            .doc(firebaseUser.uid)
            .set(newUser.toMap());

        currentUser = newUser;
      } else {
        final user = UserModel.fromMap(doc.data()!);

        if (!user.isActive) {
          await _auth.signOut();
          errorMessage = "Tài khoản của bạn đã bị chặn bởi quản trị viên";
          isLoading = false;
          notifyListeners();
          return false;
        }

        currentUser = user;
      }

      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = authErrorMessage(e);
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Fetch current logged-in user from Firestore
  Future<void> fetchCurrentUser() async {
    final session = await _auth.authStateChanges().first;
    final uid = session?.uid;
    currentUser = null;
    if (uid == null) {
      notifyListeners();
      return;
    }

    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) {
      final profile = UserModel.fromMap(doc.data()!);
      if (profile.isActive) {
        currentUser = profile;
      } else {
        await _auth.signOut();
      }
    } else {
      await _auth.signOut();
    }
    notifyListeners();
  }

  /// Sign out the current user
  Future<void> signOut() async {
    await _auth.signOut();
    currentUser = null;
    notifyListeners();
  }

  /// Update profile information of the current user
  Future<void> updateUserProfile({
    required String fullName,
    required String phone,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    await _firestore.collection('users').doc(uid).update({
      'fullName': fullName,
      'phone': phone,
    });

    if (currentUser != null) {
      currentUser = UserModel(
        uid: currentUser!.uid,
        fullName: fullName,
        phone: phone,
        email: currentUser!.email,
        image: currentUser!.image,
        role: currentUser!.role,
        isActive: currentUser!.isActive,
        createdAt: currentUser!.createdAt,
      );
    }

    notifyListeners();
  }

  /// Update user information by admin
  Future<void> updateUserByAdmin({
    required String uid,
    required String fullName,
    required String email,
    required String role,
  }) async {
    await _firestore.collection('users').doc(uid).update({
      'fullName': fullName,
      'email': email,
      'role': role,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}

String authErrorMessage(Object error) {
  final code = error is FirebaseException ? error.code : '';
  switch (code) {
    case 'invalid-email':
      return 'Email không đúng định dạng.';
    case 'email-already-in-use':
      return 'Email này đã được đăng ký.';
    case 'weak-password':
      return 'Mật khẩu quá yếu. Hãy dùng mật khẩu mạnh hơn.';
    case 'invalid-credential':
    case 'invalid-login-credentials':
    case 'wrong-password':
      return 'Email hoặc mật khẩu không đúng.';
    case 'user-not-found':
      return 'Tài khoản chưa được đăng ký.';
    case 'user-disabled':
      return 'Tài khoản đã bị khóa.';
    case 'too-many-requests':
      return 'Bạn thử quá nhiều lần. Vui lòng thử lại sau.';
    case 'network-request-failed':
    case 'unavailable':
      return 'Không kết nối được mạng. Vui lòng thử lại.';
    case 'permission-denied':
      return 'Không thể truy cập hồ sơ. Vui lòng liên hệ quản trị viên.';
    case 'operation-not-allowed':
      return 'Cách đăng nhập này chưa được bật.';
    case 'account-exists-with-different-credential':
      return 'Email này dùng cách đăng nhập khác.';
    case 'popup-closed-by-user':
    case 'web-context-canceled':
      return 'Bạn đã hủy đăng nhập.';
    default:
      return 'Có lỗi xảy ra. Vui lòng thử lại.';
  }
}
