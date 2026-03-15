import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/entities/phone_otp_challenge.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

/// Page for Otp Verify.
class OtpVerifyPage extends StatefulWidget {
  const OtpVerifyPage({
    required this.phoneNumber,
    required this.purpose,
    super.key,
    this.challengeId,
    this.from,
  });

  final String phoneNumber;
  final PhoneOtpPurpose purpose;
  final String? challengeId;
  final String? from;

  @override
  State<OtpVerifyPage> createState() => _OtpVerifyPageState();
}

/// State for Otp Verify Page.
class _OtpVerifyPageState extends State<OtpVerifyPage> {
  final _otpController = TextEditingController();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) {
        return previous.status != current.status ||
            previous.errorMessage != current.errorMessage;
      },
      listener: (context, state) {
        if (state.status == AuthStatus.failure &&
            state.errorMessage != null &&
            state.errorMessage!.isNotEmpty) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.verifyOtpTitle)),
        body: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            final isBusy = state.status == AuthStatus.authenticating;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.phoneValue(widget.phoneNumber),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(l10n.purposeValue(_purposeLabel(l10n, widget.purpose))),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: l10n.otpCodeLabel),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: isBusy ? null : _verifyOtp,
                    child: Text(isBusy ? l10n.verifying : l10n.verifyAndSignIn),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _verifyOtp() {
    final otpCode = _otpController.text.trim();
    if (otpCode.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.enterOtpCodeError)));
      return;
    }

    context.read<AuthBloc>().add(
      PhoneOtpVerified(
        phoneNumber: widget.phoneNumber,
        otpCode: otpCode,
        purpose: widget.purpose,
        challengeId: widget.challengeId,
      ),
    );
  }

  String _purposeLabel(AppLocalizations l10n, PhoneOtpPurpose purpose) {
    switch (purpose) {
      case PhoneOtpPurpose.login:
        return l10n.purposeLogin;
      case PhoneOtpPurpose.registration:
        return l10n.purposeRegister;
    }
  }
}
