import 'package:redux_thunk/redux_thunk.dart';
import 'package:redux/redux.dart';
import '../app_state.dart';
import '../../services/auth_service.dart' show User, AuthService;
import '../../models/user_model.dart' show UserType;

final _authService = AuthService();

// Action: Set Loading
class SetLoadingAction {
  final bool isLoading;
  SetLoadingAction(this.isLoading);
}

// Action: Set Error
class SetErrorAction {
  final String? error;
  SetErrorAction(this.error);
}

// Action: Set User
class SetUserAction {
  final User? user;
  final bool isAuthenticated;
  SetUserAction({required this.user, required this.isAuthenticated});
}

// Thunk Action: Sign In with Email
ThunkAction<AppState> signInWithEmail({
  required String email,
  required String password,
}) {
  return (Store<AppState> store) async {
    try {
      store.dispatch(SetLoadingAction(true));
      store.dispatch(SetErrorAction(null));
      
      final user = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      
      store.dispatch(SetUserAction(user: user, isAuthenticated: true));
    } catch (e) {
      store.dispatch(SetErrorAction(e.toString()));
      rethrow;
    } finally {
      store.dispatch(SetLoadingAction(false));
    }
  };
}

// Thunk Action: Sign Up with Email
ThunkAction<AppState> signUpWithEmail({
  required String email,
  required String password,
  required String fullName,
  required String phoneNumber,
  UserType userType = UserType.driver,
}) {
  return (Store<AppState> store) async {
    try {
      store.dispatch(SetLoadingAction(true));
      store.dispatch(SetErrorAction(null));
      
      final user = await _authService.signUpWithEmail(
        email: email,
        password: password,
        fullName: fullName,
        phoneNumber: phoneNumber,
        userType: userType,
      );
      
      store.dispatch(SetUserAction(user: user, isAuthenticated: true));
    } catch (e) {
      store.dispatch(SetErrorAction(e.toString()));
      rethrow;
    } finally {
      store.dispatch(SetLoadingAction(false));
    }
  };
}

// Thunk Action: Sign Out
ThunkAction<AppState> signOut() {
  return (Store<AppState> store) async {
    try {
      store.dispatch(SetLoadingAction(true));
      
      await _authService.signOut();
      
      store.dispatch(SetUserAction(user: null, isAuthenticated: false));
    } catch (e) {
      store.dispatch(SetErrorAction(e.toString()));
      rethrow;
    } finally {
      store.dispatch(SetLoadingAction(false));
    }
  };
}

// Thunk Action: Reset Password
ThunkAction<AppState> resetPassword(String email) {
  return (Store<AppState> store) async {
    try {
      store.dispatch(SetLoadingAction(true));
      store.dispatch(SetErrorAction(null));
      
      await _authService.resetPassword(email);
    } catch (e) {
      store.dispatch(SetErrorAction(e.toString()));
      rethrow;
    } finally {
      store.dispatch(SetLoadingAction(false));
    }
  };
}
