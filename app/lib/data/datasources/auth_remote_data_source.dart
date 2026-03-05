import '../../core/constants/api_constants.dart';
import '../models/auth_tokens_model.dart';
import '../models/login_response_model.dart';
import 'api_client.dart';

class AuthRemoteDataSource {
  final ApiClient _apiClient;

  AuthRemoteDataSource(this._apiClient);

  Future<LoginResponseModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      ApiConstants.login,
      data: {'email': email, 'password': password},
    );
    return LoginResponseModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }

  Future<LoginResponseModel> signup({
    required String email,
    required String password,
    required String nickname,
    required List<String> topicIds,
  }) async {
    final response = await _apiClient.post(
      ApiConstants.signup,
      data: {
        'email': email,
        'password': password,
        'nickname': nickname,
        'topicIds': topicIds,
      },
    );
    return LoginResponseModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }

  Future<AuthTokensModel> refreshToken(String refreshToken) async {
    final response = await _apiClient.post(
      ApiConstants.refresh,
      data: {'refreshToken': refreshToken},
    );
    return AuthTokensModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }
}
