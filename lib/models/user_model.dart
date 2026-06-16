import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String userId;
  final String displayName;
  final String email;
  final bool notifyBefore24h;
  final bool notifyBefore1h;
  final String? photoUrl;

  UserModel({
    required this.userId,
    required this.displayName,
    required this.email,
    this.notifyBefore24h = true,
    this.notifyBefore1h = true,
    this.photoUrl,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      userId: doc.id,
      displayName: data['displayName'] as String? ?? '',
      email: data['email'] as String? ?? '',
      notifyBefore24h: data['notifyBefore24h'] as bool? ?? true,
      notifyBefore1h: data['notifyBefore1h'] as bool? ?? true,
      photoUrl: data['photoUrl'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'displayName': displayName,
        'email': email,
        'notifyBefore24h': notifyBefore24h,
        'notifyBefore1h': notifyBefore1h,
        'photoUrl': photoUrl,
      };

  UserModel copyWith({
    String? displayName,
    String? email,
    bool? notifyBefore24h,
    bool? notifyBefore1h,
    String? photoUrl,
  }) {
    return UserModel(
      userId: userId,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      notifyBefore24h: notifyBefore24h ?? this.notifyBefore24h,
      notifyBefore1h: notifyBefore1h ?? this.notifyBefore1h,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}
