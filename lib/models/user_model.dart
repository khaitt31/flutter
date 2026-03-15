class UserModel {
  final String uid;
  final String email;
  String fullName;
  String phone;
  String address;
  String avatarUrl; // Stored in Firestore
  String? fcmToken;

  UserModel({
    required this.uid,
    required this.email,
    this.fullName = '',
    this.phone = '',
    this.address = '',
    this.avatarUrl = '',
    this.fcmToken,
  });

  // Convert to Map for Realtime Database (no avatarUrl - stored in Firestore)
  Map<String, dynamic> toRealtimeDB() {
    return {
      'uid': uid,
      'email': email,
      'fullName': fullName,
      'phone': phone,
      'address': address,
      'fcmToken': fcmToken ?? '',
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    };
  }

  // Convert to Map for Firestore (avatar metadata)
  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      // 'avatarUrl': avatarUrl,
      'avatarBase64': avatarUrl,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    };
  }

  // Create from Realtime Database snapshot
  factory UserModel.fromRealtimeDB(Map<dynamic, dynamic> data) {
    return UserModel(
      uid: data['uid'] ?? '',
      email: data['email'] ?? '',
      fullName: data['fullName'] ?? '',
      phone: data['phone'] ?? '',
      address: data['address'] ?? '',
      fcmToken: data['fcmToken'],
    );
  }

  // Merge avatar from Firestore
  UserModel copyWithAvatar(String url) {
    return UserModel(
      uid: uid,
      email: email,
      fullName: fullName,
      phone: phone,
      address: address,
      avatarUrl: url,
      fcmToken: fcmToken,
    );
  }

  UserModel copyWith({
    String? fullName,
    String? phone,
    String? address,
    String? avatarUrl,
    String? fcmToken,
  }) {
    return UserModel(
      uid: uid,
      email: email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }
}