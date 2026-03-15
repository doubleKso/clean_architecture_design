import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/auth/auth_config.dart';
import '../../../../app/di/injection_container.dart';
import '../../../../app/router/route_path.dart';
import '../../../../app/router/router_service.dart';
import '../../../../l10n/l10n.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';

/// Page for Auth Entry.
class AuthEntryPage extends StatelessWidget {
  const AuthEntryPage({super.key, this.from});

  final String? from;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final authState = context.watch<AuthBloc>().state;
    final authConfig = getIt<AuthConfig>();
    final isBusy = authState.status == AuthStatus.authenticating;
    final errorMessage = authState.status == AuthStatus.failure
        ? authState.errorMessage
        : null;
    final resolvedFrom = from ?? context.routerExtras.read<String>('from');
    final guestDestination = _guestDestination(resolvedFrom);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.authSignInTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.authSignInSubtitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            if (errorMessage != null) ...[
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    errorMessage,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            FilledButton.icon(
              onPressed: isBusy
                  ? null
                  : () => context.push(
                      _withFrom(RouterPath.I.phone.fullPath, resolvedFrom),
                    ),
              icon: const Icon(Icons.phone_android),
              label: Text(l10n.authContinueWithPhoneOtp),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: isBusy
                  ? null
                  : () => context.push(
                      _withFrom(RouterPath.I.email.fullPath, resolvedFrom),
                    ),
              icon: const Icon(Icons.alternate_email),
              label: Text(l10n.authContinueWithEmailPassword),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.authOtherMethodsHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (authConfig.isOptionalLogin) ...[
              const SizedBox(height: 24),
              TextButton(
                onPressed: isBusy ? null : () => context.go(guestDestination),
                child: Text(l10n.authContinueAsGuest),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _withFrom(String path, String? resolvedFrom) {
    if (resolvedFrom == null || resolvedFrom.isEmpty) {
      return path;
    }

    return Uri(
      path: path,
      queryParameters: <String, String>{'from': resolvedFrom},
    ).toString();
  }

  String _guestDestination(String? resolvedFrom) {
    if (resolvedFrom == null || resolvedFrom.isEmpty) {
      return RouterPath.I.home.fullPath;
    }

    try {
      final path = Uri.parse(resolvedFrom).path;
      if (path == RouterPath.I.login.fullPath ||
          path.startsWith(RouterPath.I.login.fullPath)) {
        return RouterPath.I.home.fullPath;
      }
      return resolvedFrom;
    } catch (_) {
      return RouterPath.I.home.fullPath;
    }
  }
}
