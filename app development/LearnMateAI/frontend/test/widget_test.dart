import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/main.dart';
import 'package:frontend/features/auth/domain/entities/user.dart';
import 'package:frontend/features/auth/domain/repositories/auth_repository.dart';
import 'package:frontend/features/auth/data/repositories/auth_repository_impl.dart';

// Fake AuthRepository to stub database calls during widget test runs
class FakeAuthRepository implements AuthRepository {
  final User? mockUser;
  
  FakeAuthRepository({this.mockUser});

  @override
  Future<User?> getMe() async => mockUser;

  @override
  Future<User> login({required String email, required String password}) async {
    if (mockUser != null) return mockUser!;
    throw Exception('Incorrect email or password');
  }

  @override
  Future<User> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    if (mockUser != null) return mockUser!;
    throw Exception('Registration failed');
  }

  @override
  Future<void> logout() async {}

  @override
  Future<bool> hasToken() async => mockUser != null;
}

void main() {
  const testUser = User(
    id: 'test-uuid-12345',
    email: 'test@learnmate.ai',
    fullName: 'Test User',
    isActive: true,
    isVerified: true,
    preferences: {},
    learningGoals: {},
    currentLevel: 'beginner',
  );

  testWidgets('LearnMateApp shows HomeScreen when Authenticated', (WidgetTester tester) async {
    // Override authRepositoryProvider to return a logged-in user
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository(mockUser: testUser),
          ),
        ],
        child: const LearnMateApp(),
      ),
    );

    // Let all startup tasks and animations settle
    await tester.pumpAndSettle();

    // Verify it renders the welcome message on HomeScreen
    expect(find.text('Hello, Test User 👋'), findsOneWidget);
    expect(find.text('LearnMate AI'), findsOneWidget);
  });

  testWidgets('LearnMateApp redirects to LoginScreen when Unauthenticated', (WidgetTester tester) async {
    // Override authRepositoryProvider to return null (unauthenticated)
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository(mockUser: null),
          ),
        ],
        child: const LearnMateApp(),
      ),
    );

    // Let the GoRouter redirect microtasks settle
    await tester.pumpAndSettle();

    // Verify it redirects and renders the LoginScreen
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
  });
}
