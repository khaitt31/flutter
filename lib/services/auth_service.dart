import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseDatabase _database = FirebaseDatabase.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Auth state stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Current user
  User? get currentUser => _auth.currentUser;

  // ─── SIGN UP ───────────────────────────────────────────────────────────────
  Future<UserModel?> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user!;

    // Get FCM token
    final fcmToken = await FirebaseMessaging.instance.getToken();

    final userModel = UserModel(
      uid: user.uid,
      email: email,
      fullName: fullName,
      fcmToken: fcmToken,
    );

    // Save to Realtime Database
    await _database.ref('users/${user.uid}').set(userModel.toRealtimeDB());

    // Create Firestore doc for avatar (empty initially)
    await _firestore.collection('users').doc(user.uid).set(userModel.toFirestore());

    // ✅ THÊM: chờ ghi xong
    await Future.delayed(const Duration(milliseconds: 2500));

    return userModel;
  }

  // ─── SIGN IN ───────────────────────────────────────────────────────────────
  Future<UserModel?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user!;

    // Update FCM token on login
    final fcmToken = await FirebaseMessaging.instance.getToken();
    if (fcmToken != null) {
      await _database.ref('users/${user.uid}/fcmToken').set(fcmToken);
    }

    return await getUserProfile(user.uid);
  }

  // ─── SIGN OUT ──────────────────────────────────────────────────────────────
  Future<void> signOut() async {
    // Clear FCM token on sign out
    final uid = currentUser?.uid;
    if (uid != null) {
      await _database.ref('users/$uid/fcmToken').set('');
    }
    await _auth.signOut();
  }

  // ─── GET PROFILE ──────────────────────────────────────────────────────────
  Future<UserModel?> getUserProfile(String uid) async {
    // Fetch from Realtime Database
    final snapshot = await _database.ref('users/$uid').get();
    if (!snapshot.exists) return null;

    final data = Map<dynamic, dynamic>.from(snapshot.value as Map);
    UserModel user = UserModel.fromRealtimeDB(data);

    // Fetch avatar from Firestore
    final firestoreDoc = await _firestore.collection('users').doc(uid).get();
    if (firestoreDoc.exists) {
      final avatarBase64 = firestoreDoc.data()?['avatarBase64'] ?? '';  // ← đổi key
      user = user.copyWithAvatar(avatarBase64);
    }

    return user;
  }

  // ─── REALTIME STREAM ──────────────────────────────────────────────────────
  Stream<UserModel?> userProfileStream(String uid) {
    return _database.ref('users/$uid').onValue.asyncMap((event) async {
      if (!event.snapshot.exists) return null;
      final data = Map<dynamic, dynamic>.from(event.snapshot.value as Map);
      UserModel user = UserModel.fromRealtimeDB(data);

      // Also get avatar from Firestore
      final firestoreDoc = await _firestore.collection('users').doc(uid).get();
      if (firestoreDoc.exists) {
        final avatarBase64 = firestoreDoc.data()?['avatarBase64'] ?? '';  // ← đổi key
        user = user.copyWithAvatar(avatarBase64);
      }
      return user;
    });
  }
}