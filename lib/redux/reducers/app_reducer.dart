import '../app_state.dart';
import 'auth_reducer.dart';

AppState appReducer(AppState state, dynamic action) {
  return authReducer(state, action);
}
