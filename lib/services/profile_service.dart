import 'dart:io';
import 'dart:convert';
import 'package:firebase_database/firebase_database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

class ProfileService {
  final FirebaseDatabase _database = FirebaseDatabase.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ─── UPDATE PROFILE INFO (Realtime Database) ──────────────────────────────
  Future<void> updateProfile({
    required String uid,
    required String fullName,
    required String phone,
    required String address,
  }) async {
    await _database.ref('users/$uid').update({
      'fullName': fullName,
      'phone': phone,
      'address': address,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  // ─── UPLOAD AVATAR dưới dạng Base64 → lưu vào Firestore ──────────────────
  // Không cần Firebase Storage (tránh yêu cầu Blaze plan)
  Future<String> uploadAvatar({
    required String uid,
    required File imageFile,
  }) async {
    // Đọc file ảnh và convert sang Base64
    final bytes = await imageFile.readAsBytes();

    // Resize ảnh nếu quá lớn (Firestore giới hạn 1MB/document)
    // Khuyến nghị: dùng image_picker với maxWidth/maxHeight để giới hạn kích thước
    final base64String = base64Encode(bytes);
    final dataUrl = 'data:image/jpeg;base64,$base64String';

    // Lưu Base64 string vào Firestore
    await _firestore.collection('users').doc(uid).set({
      'uid': uid,
      'avatarBase64': dataUrl,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    }, SetOptions(merge: true));

    return dataUrl;
  }

  // ─── GET AVATAR (từ Firestore) ────────────────────────────────────────────
  Future<String> getAvatarUrl(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    return doc.data()?['avatarBase64'] ?? '';
  }

  // ─── UPDATE FCM TOKEN ─────────────────────────────────────────────────────
  Future<void> updateFcmToken({
    required String uid,
    required String token,
  }) async {
    await _database.ref('users/$uid/fcmToken').set(token);
  }
}