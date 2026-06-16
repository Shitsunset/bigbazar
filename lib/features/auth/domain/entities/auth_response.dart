import 'package:equatable/equatable.dart';
import 'user.dart';

class AuthResponse extends Equatable {
  final String accessToken;
  final String tokenType;
  final User user;
  
  const AuthResponse({
    required this.accessToken,
    required this.tokenType,
    required this.user,
  });
  
  @override
  List<Object?> get props => [accessToken, tokenType, user];
}










