import 'user_model.dart';

class AuthResponseModel {
  final UserModel user;
  final String token;
  final String refreshToken;

  const AuthResponseModel({
    required this.user,
    required this.token,
    required this.refreshToken,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    return AuthResponseModel(
      user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
      token: data['token'] as String,
      refreshToken: data['refresh_token'] as String? ?? '',
    );
  }
}
