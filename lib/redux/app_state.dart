import '../models/user_model.dart';

class AppState {
  final bool isLoading;
  final User? currentUser;
  final String? error;
  final bool isAuthenticated;

  AppState({
    this.isLoading = false,
    this.currentUser,
    this.error,
    this.isAuthenticated = false,
  });

  AppState copyWith({
    bool? isLoading,
    User? currentUser,
    String? error,
    bool? isAuthenticated,
  }) {
    return AppState(
      isLoading: isLoading ?? this.isLoading,
      currentUser: currentUser ?? this.currentUser,
      error: error,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}
