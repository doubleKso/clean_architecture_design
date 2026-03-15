import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/single_child_widget.dart';

/// Router service for navigation.
///
/// Wraps GoRouter navigation and provides a standard way to pass bloc
/// providers and route arguments via `GoRouterState.extra`.
class RouterService {
  RouterService({required BuildContext context}) {
    _context = context;
  }

  // Key used to store providers inside GoRouter `extra`.
  final String _providerKey = 'providers';

  late BuildContext _context;

  /// Create a [RouterService] bound to the given build context.
  static RouterService of(BuildContext context) {
    return RouterService(context: context);
  }

  /// Push a location onto the page stack with arguments and an optional bloc.
  ///
  /// - When [redirect] is false, a new page is pushed.
  /// - When [redirect] is true, the current location is replaced.
  /// - [provider] is stored in `GoRouterState.extra` when provided.
  /// - [willPush] acts as a guard; returning false triggers [fallBack].
  Future<void> push<T extends Bloc>(
    String fullPath, {
    T? provider,
    Map<String, dynamic> arguments = const {},
    FutureOr<bool> Function(BuildContext context)? willPush,
    FutureOr<void> Function(BuildContext context)? fallBack,
    bool redirect = false,
  }) async {
    if (willPush != null) {
      final isWillPush = await willPush(_context);

      if (!isWillPush && _context.mounted) {
        await fallBack?.call(_context);
        return;
      }

      if (!_context.mounted) {
        return;
      }
    }

    final extra = _buildExtra(
      arguments: arguments,
      blocs: provider == null ? const [] : [provider],
    );

    if (redirect) {
      _context.go(fullPath, extra: extra);
    } else {
      await _context.push(fullPath, extra: extra);
    }
  }

  /// Push a location onto the page stack with multiple blocs.
  ///
  /// The provider list is stored in `GoRouterState.extra` for retrieval via
  /// [allProviders] on the destination screen.
  Future<void> pushMultiBloc(
    String fullPath, {
    List<SingleChildWidget> providers = const [],
    Map<String, dynamic> arguments = const {},
    FutureOr<bool> Function(BuildContext context)? willPush,
    FutureOr<void> Function(BuildContext context)? fallBack,
    bool redirect = false,
  }) async {
    if (willPush != null) {
      final isWillPush = await willPush(_context);

      if (!isWillPush && _context.mounted) {
        await fallBack?.call(_context);
        return;
      }

      if (!_context.mounted) {
        return;
      }
    }

    final extra = _buildExtra(arguments: arguments, providers: providers);

    if (redirect) {
      _context.go(fullPath, extra: extra);
    } else {
      await _context.push(fullPath, extra: extra);
    }
  }

  /// Pop the current route, optionally returning a [result].
  void pop<T extends Object?>({BuildContext? context, T? result}) {
    Navigator.of(context ?? _context).pop(result);
  }

  /// Read and normalize router extras into a structured view.
  RouterExtras getExtras() {
    return RouterExtras.fromExtra(
      GoRouterState.of(_context).extra,
      providerKey: _providerKey,
    );
  }

  /// Get the first provider from router arguments.
  ///
  /// Use with `BlocProvider.value` in a destination widget.
  T firstProvider<T extends Bloc>() {
    return getExtras().firstBloc<T>();
  }

  /// Get all providers from router arguments for `MultiBlocProvider`.
  List<SingleChildWidget> allProviders() {
    return getExtras().providers;
  }

  /// Get the arguments provided in router `extra`.
  Map<String, dynamic> getArguments() {
    return getExtras().arguments;
  }

  Map<String, dynamic> _buildExtra({
    required Map<String, dynamic> arguments,
    List<Bloc> blocs = const [],
    List<SingleChildWidget> providers = const [],
  }) {
    final extra = <String, dynamic>{...arguments};

    if (providers.isNotEmpty) {
      extra[_providerKey] = providers;
    } else if (blocs.isNotEmpty) {
      extra[_providerKey] = blocs;
    }

    return extra;
  }
}

/// Normalized view of GoRouter extras.
///
/// Supports both legacy (list of Bloc instances) and newer
/// (list of provider widgets) payloads.
class RouterExtras {
  const RouterExtras({
    required this.arguments,
    required this.providers,
    required this.blocs,
  });

  /// Extra arguments without internal provider payloads.
  final Map<String, dynamic> arguments;

  /// Provider widgets to be used with `MultiBlocProvider`.
  final List<SingleChildWidget> providers;

  /// Bloc instances passed via [RouterService.push].
  final List<Bloc> blocs;

  /// Build from a raw GoRouter extra payload.
  factory RouterExtras.fromExtra(Object? extra, {required String providerKey}) {
    if (extra is! Map<String, dynamic>) {
      return const RouterExtras(
        arguments: <String, dynamic>{},
        providers: <SingleChildWidget>[],
        blocs: <Bloc>[],
      );
    }

    final arguments = Map<String, dynamic>.from(extra)..remove(providerKey);
    final rawProviders = extra[providerKey];

    if (rawProviders is List<SingleChildWidget>) {
      return RouterExtras(
        arguments: arguments,
        providers: rawProviders,
        blocs: const <Bloc>[],
      );
    }

    if (rawProviders is List<Bloc>) {
      final providers = rawProviders
          .map((bloc) => BlocProvider.value(value: bloc))
          .toList(growable: false);
      return RouterExtras(
        arguments: arguments,
        providers: providers,
        blocs: rawProviders,
      );
    }

    return RouterExtras(
      arguments: arguments,
      providers: const <SingleChildWidget>[],
      blocs: const <Bloc>[],
    );
  }

  /// Retrieve a required argument by key with type casting.
  T require<T>(String key) {
    final value = arguments[key];
    if (value is T) {
      return value;
    }
    throw StateError('Missing or invalid argument: $key');
  }

  /// Retrieve an optional argument by key with type casting.
  T? read<T>(String key) {
    final value = arguments[key];
    if (value is T) {
      return value;
    }
    return null;
  }

  /// Return the first bloc passed via [RouterService.push].
  T firstBloc<T extends Bloc>() {
    if (blocs.isEmpty) {
      throw StateError(
        'No Bloc instances found. Use allProviders() for provider widgets.',
      );
    }
    return blocs.first as T;
  }
}

/// Convenience extension for accessing [RouterExtras] from a [BuildContext].
extension RouterExtrasX on BuildContext {
  /// Read and normalize the current route extras.
  RouterExtras get routerExtras => RouterService.of(this).getExtras();
}
