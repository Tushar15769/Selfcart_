import 'package:flutter/foundation.dart';

@immutable
class AppUser {
  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final String provider;
  final DateTime createdAt;

  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
    required this.provider,
    required this.createdAt,
  });

  AppUser copyWith({
    String? uid,
    String? name,
    String? email,
    String? photoUrl,
    String? provider,
    DateTime? createdAt,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      provider: provider ?? this.provider,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'provider': provider,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      uid: map['uid'] as String? ?? '',
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      photoUrl: map['photoUrl'] as String?,
      provider: map['provider'] as String? ?? 'email',
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] is String
              ? DateTime.tryParse(map['createdAt'] as String) ?? DateTime.now()
              : map['createdAt'] is int
                  ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int)
                  : DateTime.now())
          : DateTime.now(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is AppUser &&
        other.uid == uid &&
        other.name == name &&
        other.email == email &&
        other.photoUrl == photoUrl &&
        other.provider == provider &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return uid.hashCode ^
        name.hashCode ^
        email.hashCode ^
        photoUrl.hashCode ^
        provider.hashCode ^
        createdAt.hashCode;
  }

  @override
  String toString() {
    return 'AppUser(uid: $uid, name: $name, email: $email, photoUrl: $photoUrl, provider: $provider, createdAt: $createdAt)';
  }
}
