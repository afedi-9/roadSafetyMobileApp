import '../app_state.dart';
import '../actions/auth_actions.dart';

AppState authReducer(AppState state, dynamic action) {
  if (action is SetLoadingAction) {
    return state.copyWith(isLoading: action.isLoading);
  } else if (action is SetErrorAction) {
    return state.copyWith(error: action.error);
  } else if (action is SetUserAction) {
    return state.copyWith(
      currentUser: action.user,
      isAuthenticated: action.isAuthenticated,
      error: null,
    );
  }
  return state;
}
