abstract class AuthState {}

class AuthInitial extends AuthState {}

class LoginLoading extends AuthState {}

class LoginSuccess extends AuthState {
  final Map<String, dynamic>? userData;
  LoginSuccess({this.userData});
}

class LoginFailure extends AuthState {
  final String message;
  LoginFailure(this.message);
}

class RegisterLoading extends AuthState {}

class RegisterSuccess extends AuthState {
  final Map<String, dynamic>? userData;
  RegisterSuccess({this.userData});
}

class RegisterFailure extends AuthState {
  final String message;
  RegisterFailure(this.message);
}
