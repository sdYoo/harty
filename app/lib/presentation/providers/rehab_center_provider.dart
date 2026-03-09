import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/api_constants.dart';
import '../../data/datasources/api_client.dart';
import '../../data/models/rehab_center_model.dart';

class RehabCenterState {
  final List<RehabCenterModel> centers;
  final bool isLoading;
  final String? error;
  final RehabCenterModel? selected;

  const RehabCenterState({
    this.centers = const [],
    this.isLoading = false,
    this.error,
    this.selected,
  });

  RehabCenterState copyWith({
    List<RehabCenterModel>? centers,
    bool? isLoading,
    String? error,
    RehabCenterModel? selected,
    bool clearSelected = false,
  }) {
    return RehabCenterState(
      centers: centers ?? this.centers,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      selected: clearSelected ? null : (selected ?? this.selected),
    );
  }
}

class RehabCenterNotifier extends StateNotifier<RehabCenterState> {
  final ApiClient _apiClient;

  RehabCenterNotifier(this._apiClient) : super(const RehabCenterState());

  Future<void> fetchByRegion(String region) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _apiClient.get(
        ApiConstants.rehabCenters,
        queryParameters: {'region': region},
      );
      final data = response.data['data'] as List;
      final centers = data
          .map((e) => RehabCenterModel.fromJson(e as Map<String, dynamic>))
          .toList();
      state = state.copyWith(centers: centers, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: '재활센터 정보를 불러오지 못했습니다.',
      );
    }
  }

  void selectCenter(RehabCenterModel? center) {
    if (center == null) {
      state = state.copyWith(clearSelected: true);
    } else {
      state = state.copyWith(selected: center);
    }
  }
}

final rehabCenterProvider =
    StateNotifierProvider<RehabCenterNotifier, RehabCenterState>((ref) {
  return RehabCenterNotifier(ref.watch(apiClientProvider));
});
