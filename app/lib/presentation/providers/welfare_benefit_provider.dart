import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/api_constants.dart';
import '../../data/datasources/api_client.dart';
import '../../data/models/welfare_benefit_model.dart';

class WelfareBenefitState {
  final List<WelfareBenefitModel> benefits;
  final bool isLoading;
  final String? error;

  const WelfareBenefitState({
    this.benefits = const [],
    this.isLoading = false,
    this.error,
  });

  WelfareBenefitState copyWith({
    List<WelfareBenefitModel>? benefits,
    bool? isLoading,
    String? error,
  }) {
    return WelfareBenefitState(
      benefits: benefits ?? this.benefits,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class WelfareBenefitNotifier extends StateNotifier<WelfareBenefitState> {
  final ApiClient _apiClient;

  WelfareBenefitNotifier(this._apiClient) : super(const WelfareBenefitState());

  Future<void> fetchByRegion(String region) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _apiClient.get(
        ApiConstants.welfareBenefits,
        queryParameters: {'region': region},
      );
      final data = response.data['data'] as List;
      final benefits =
          data.map((e) => WelfareBenefitModel.fromJson(e as Map<String, dynamic>)).toList();
      state = state.copyWith(benefits: benefits, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: '혜택 정보를 불러오지 못했습니다.',
      );
    }
  }
}

final welfareBenefitProvider =
    StateNotifierProvider<WelfareBenefitNotifier, WelfareBenefitState>((ref) {
  return WelfareBenefitNotifier(ref.watch(apiClientProvider));
});
