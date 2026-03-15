import 'package:equatable/equatable.dart';

import '../../domain/entities/auth_login_method.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/entities/phone_otp_challenge.dart';

/// Event for Auth.
sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Represents App Started.
final class AppStarted extends AuthEvent {
  const AppStarted();
}

/// Represents Logged In.
final class LoggedIn extends AuthEvent {
  const LoggedIn(this.session);

  final AuthSession session;

  @override
  List<Object?> get props => [session];
}

/// Represents Logged Out.
final class LoggedOut extends AuthEvent {
  const LoggedOut({this.revokeRemote = true});

  final bool revokeRemote;

  @override
  List<Object?> get props => [revokeRemote];
}

/// Represents Session Expired.
final class SessionExpired extends AuthEvent {
  const SessionExpired();
}

/// Represents Phone Otp Requested.
final class PhoneOtpRequested extends AuthEvent {
  const PhoneOtpRequested({required this.phoneNumber, required this.purpose});

  final String phoneNumber;
  final PhoneOtpPurpose purpose;

  @override
  List<Object?> get props => [phoneNumber, purpose];
}

/// Represents Phone Otp Verified.
final class PhoneOtpVerified extends AuthEvent {
  const PhoneOtpVerified({
    required this.phoneNumber,
    required this.otpCode,
    required this.purpose,
    this.challengeId,
  });

  final String phoneNumber;
  final String otpCode;
  final PhoneOtpPurpose purpose;
  final String? challengeId;

  @override
  List<Object?> get props => [phoneNumber, otpCode, purpose, challengeId];
}

/// Represents Email Password Login Requested.
final class EmailPasswordLoginRequested extends AuthEvent {
  const EmailPasswordLoginRequested({
    required this.identifier,
    required this.password,
  });

  final String identifier;
  final String password;

  @override
  List<Object?> get props => [identifier, password];
}

/// Represents Method Login Requested.
final class MethodLoginRequested extends AuthEvent {
  const MethodLoginRequested(this.method);

  final AuthLoginMethod method;

  @override
  List<Object?> get props => [method];
}
