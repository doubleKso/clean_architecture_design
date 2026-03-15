import 'package:equatable/equatable.dart';

/// Supported Phone Otp Purpose values.
enum PhoneOtpPurpose {
  login('login'),
  registration('registration');

  const PhoneOtpPurpose(this.value);

  final String value;
}

/// Represents Phone Otp Challenge.
class PhoneOtpChallenge extends Equatable {
  const PhoneOtpChallenge({
    required this.phoneNumber,
    required this.purpose,
    this.challengeId,
    this.maskedPhoneNumber,
    this.resendAfterSeconds,
    this.expiresAt,
  });

  final String phoneNumber;
  final PhoneOtpPurpose purpose;
  final String? challengeId;
  final String? maskedPhoneNumber;
  final int? resendAfterSeconds;
  final DateTime? expiresAt;

  @override
  List<Object?> get props => [
    phoneNumber,
    purpose,
    challengeId,
    maskedPhoneNumber,
    resendAfterSeconds,
    expiresAt,
  ];
}
