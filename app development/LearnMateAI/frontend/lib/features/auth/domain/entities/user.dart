class User {
  final String id;
  final String email;
  final String? fullName;
  final bool isActive;
  final bool isVerified;
  final Map<String, dynamic> preferences;
  final Map<String, dynamic> learningGoals;
  final String currentLevel;

  const User({
    required this.id,
    required this.email,
    this.fullName,
    required this.isActive,
    required this.isVerified,
    required this.preferences,
    required this.learningGoals,
    required this.currentLevel,
  });

  User copyWith({
    String? id,
    String? email,
    String? fullName,
    bool? isActive,
    bool? isVerified,
    Map<String, dynamic>? preferences,
    Map<String, dynamic>? learningGoals,
    String? currentLevel,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      isActive: isActive ?? this.isActive,
      isVerified: isVerified ?? this.isVerified,
      preferences: preferences ?? this.preferences,
      learningGoals: learningGoals ?? this.learningGoals,
      currentLevel: currentLevel ?? this.currentLevel,
    );
  }

  @override
  String toString() {
    return 'User(id: $id, email: $email, fullName: $fullName, isActive: $isActive)';
  }
}
