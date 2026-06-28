import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.email,
    super.fullName,
    required super.isActive,
    required super.isVerified,
    required super.preferences,
    required super.learningGoals,
    required super.currentLevel,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final profile = json['profile'] as Map<String, dynamic>?;
    
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      isVerified: json['is_verified'] as bool? ?? false,
      preferences: profile?['preferences'] as Map<String, dynamic>? ?? {},
      learningGoals: profile?['learning_goals'] as Map<String, dynamic>? ?? {},
      currentLevel: profile?['current_level'] as String? ?? 'beginner',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'is_active': isActive,
      'is_verified': isVerified,
      'profile': {
        'preferences': preferences,
        'learning_goals': learningGoals,
        'current_level': currentLevel,
      }
    };
  }
}
