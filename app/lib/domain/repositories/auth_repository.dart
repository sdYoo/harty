import '../entities/auth_tokens.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  Future<(User, AuthTokens)> login({
    required String email,
    required String password,
  });

  Future<(User, AuthTokens)> signup({
    required String email,
    required String password,
    required String nickname,
    required List<String> topicIds,
  });

  Future<AuthTokens> refreshToken(String refreshToken);

  Future<void> saveTokens(AuthTokens tokens);
  Future<void> saveUser(User user);
  Future<AuthTokens?> getStoredTokens();
  Future<User?> getStoredUser();
  Future<void> clearAll();
}
