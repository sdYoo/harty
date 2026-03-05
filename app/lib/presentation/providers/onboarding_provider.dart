import 'package:flutter_riverpod/flutter_riverpod.dart';

class OnboardingState {
  final String email;
  final String password;
  final String nickname;
  final List<String> topicIds;

  const OnboardingState({
    this.email = '',
    this.password = '',
    this.nickname = '',
    this.topicIds = const [],
  });

  OnboardingState copyWith({
    String? email,
    String? password,
    String? nickname,
    List<String>? topicIds,
  }) {
    return OnboardingState(
      email: email ?? this.email,
      password: password ?? this.password,
      nickname: nickname ?? this.nickname,
      topicIds: topicIds ?? this.topicIds,
    );
  }
}

class OnboardingNotifier extends StateNotifier<OnboardingState> {
  OnboardingNotifier() : super(const OnboardingState());

  void setCredentials({
    required String email,
    required String password,
    required String nickname,
  }) {
    state = state.copyWith(
      email: email,
      password: password,
      nickname: nickname,
    );
  }

  void toggleTopic(String topicId) {
    final current = List<String>.from(state.topicIds);
    if (current.contains(topicId)) {
      current.remove(topicId);
    } else {
      current.add(topicId);
    }
    state = state.copyWith(topicIds: current);
  }

  void reset() {
    state = const OnboardingState();
  }
}

final onboardingProvider =
    StateNotifierProvider<OnboardingNotifier, OnboardingState>((ref) {
  return OnboardingNotifier();
});
