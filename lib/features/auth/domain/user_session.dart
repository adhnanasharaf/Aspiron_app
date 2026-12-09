import 'dart:convert';

/// Represents the logged-in student user profile
class UserModel {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String enrolledBatchId;
  final String batchName;
  final String batchCode;

  const UserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.enrolledBatchId,
    required this.batchName,
    required this.batchCode,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? 'usr_demo',
      name: json['name'] as String? ?? 'Aspirant',
      phone: json['phone'] as String? ?? '9847123456',
      email: json['email'] as String? ?? 'aspirant@aspiron.app',
      enrolledBatchId: json['enrolled_batch_id'] as String? ?? 'batch_kpsc_hi_2026',
      batchName: json['batch_name'] as String? ?? 'Kerala PSC Health Inspector 2026',
      batchCode: json['batch_code'] as String? ?? 'HI-REG-2026',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'enrolled_batch_id': enrolledBatchId,
      'batch_name': batchName,
      'batch_code': batchCode,
    };
  }
}

/// Represents the authenticated active session with JWT and Session ID
class UserSession {
  final String token;
  final String sessionId;
  final UserModel user;

  const UserSession({
    required this.token,
    required this.sessionId,
    required this.user,
  });

  factory UserSession.fromJson(Map<String, dynamic> json) {
    return UserSession(
      token: json['token'] as String? ?? '',
      sessionId: json['session_id'] as String? ?? '',
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>? ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'session_id': sessionId,
      'user': user.toJson(),
    };
  }

  String encode() => jsonEncode(toJson());

  static UserSession? decode(String? source) {
    if (source == null || source.isEmpty) return null;
    try {
      return UserSession.fromJson(jsonDecode(source) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}
