import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _fire = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  User? get currentUser => _auth.currentUser;

  // Sign up with email/password and create Firestore user doc
  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
    required String birthDate, // ISO string or 'YYYY-MM-DD'
    required String birthCity,
    required String timezone,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = cred.user!.uid;
    await _createOrUpdateUserDoc(uid, {
      "id": uid,
      "fullName": fullName,
      "email": email,
      "birthDate": birthDate,
      "birthCity": birthCity,
      "timezone": timezone,
      "createdAt": DateTime.now().toIso8601String(),
    });
    return cred;
  }

  // Sign in with email/password
  Future<UserCredential> signInWithEmail(String email, String password) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  // Google sign-in (force account picker)
  Future<UserCredential?> signInWithGoogle() async {
    // 🔑 ensure old account is signed out so chooser appears
    await _googleSignIn.signOut();

    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null;

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final cred = await _auth.signInWithCredential(credential);
    final uid = cred.user!.uid;

    await _createOrUpdateUserDoc(uid, {
      "id": uid,
      "fullName": cred.user!.displayName ?? "",
      "email": cred.user!.email ?? "",
      "createdAt": DateTime.now().toIso8601String(),
    }, merge: true);

    return cred;
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  Future<void> _createOrUpdateUserDoc(
      String uid,
      Map<String, dynamic> data, {
        bool merge = false,
      }) {
    return _fire
        .collection("users")
        .doc(uid)
        .set(data, SetOptions(merge: merge));
  }

  // helper to fetch profile doc
  Stream<DocumentSnapshot<Map<String, dynamic>>> userDocStream(String uid) {
    return _fire.collection('users').doc(uid).snapshots();
  }
}
