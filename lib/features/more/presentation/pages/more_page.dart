import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/config/app_locale_controller.dart';
import '../../../../app/di/injection_container.dart';
import '../../../../app/router/route_path.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';

/// Page for More.
class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final showLogDevTools = getIt<AppConfig>().isDevelopment;
    final localeController = getIt<AppLocaleController>();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          final isAuthenticated = state.status == AuthStatus.authenticated;
          final session = state.session;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.moreAuthenticationTitle,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(isAuthenticated ? l10n.signedIn : l10n.guestMode),
                      if (isAuthenticated && session?.refreshToken != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          l10n.sessionValue(
                            _tokenPreview(session!.refreshToken!),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (!isAuthenticated)
                FilledButton(
                  onPressed: () {
                    context.go(
                      Uri(
                        path: RouterPath.I.login.fullPath,
                        queryParameters: <String, String>{
                          'from': RouterPath.I.more.fullPath,
                        },
                      ).toString(),
                    );
                  },
                  child: Text(l10n.signInRegister),
                ),
              if (isAuthenticated)
                OutlinedButton(
                  onPressed: () {
                    context.read<AuthBloc>().add(const LoggedOut());
                  },
                  child: Text(l10n.signOut),
                ),
              const SizedBox(height: 16),
              AnimatedBuilder(
                animation: localeController,
                builder: (context, child) {
                  const supportedCodes = <String>{'en', 'my'};
                  final storedCode = localeController.locale?.languageCode;
                  final selectedCode = supportedCodes.contains(storedCode)
                      ? storedCode
                      : null;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.languageTitle,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String?>(
                            initialValue: selectedCode,
                            decoration: InputDecoration(
                              labelText: l10n.languageLabel,
                            ),
                            items: [
                              DropdownMenuItem<String?>(
                                value: null,
                                child: Text(l10n.languageSystemDefault),
                              ),
                              DropdownMenuItem<String?>(
                                value: 'en',
                                child: Text(l10n.languageEnglish),
                              ),
                              DropdownMenuItem<String?>(
                                value: 'my',
                                child: Text(l10n.languageMyanmar),
                              ),
                            ],
                            onChanged: (value) {
                              localeController.setLocaleCode(value);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              if (showLogDevTools) ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.developerTitle,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(l10n.openTalkerLogConsole),
                        const SizedBox(height: 12),
                        FilledButton.tonal(
                          onPressed: () =>
                              context.push(RouterPath.I.devtoolsLogs.fullPath),
                          child: Text(l10n.openLogDevTools),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  String _tokenPreview(String token) {
    if (token.length <= 8) {
      return token;
    }

    return '${token.substring(0, 8)}...';
  }
}
