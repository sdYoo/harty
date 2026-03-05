import '../../domain/entities/auth_tokens.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../datasources/token_local_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final TokenLocalDataSource _localDataSource;

  AuthRepositoryImpl(this._remoteDataSource, this._localDataSource);

  @override
  Future<(User, AuthTokens)> login({
    required String email,
    required String password,
  }) async {
    final response = await _remoteDataSource.login(
      email: email,
      password: password,
    );
    final user = response.user.toEntity();
    final tokens = response.tokens.toEntity();
    await saveTokens(tokens);
    await saveUser(user);
    return (user, tokens);
  }

  @override
  Future<(User, AuthTokens)> signup({
    required String email,
    required String password,
    required String nickname,
    required List<String> topicIds,
  }) async {
    final response = await _remoteDataSource.signup(
      email: email,
      password: password,
      nickname: nickname,
      topicIds: topicIds,
    );
    final user = response.user.toEntity();
    final tokens = response.tokens.toEntity();
    await saveTokens(tokens);
    await saveUser(user);
    return (user, tokens);
  }

  @override
  Future<AuthTokens> refreshToken(String refreshToken) async {
    final model = await _remoteDataSource.refreshToken(refreshToken);
    final tokens = model.toEntity();
    await saveTokens(tokens);
    return tokens;
  }

  @override
  Future<void> saveTokens(AuthTokens tokens) =>
      _localDataSource.saveTokens(tokens);

  @override
  Future<void> saveUser(User user) => _localDataSource.saveUser(user);

  @override
  Future<AuthTokens?> getStoredTokens() => _localDataSource.getTokens();

  @override
  Future<User?> getStoredUser() => _localDataSource.getUser();

  @override
  Future<void> clearAll() => _localDataSource.clearAll();
}
