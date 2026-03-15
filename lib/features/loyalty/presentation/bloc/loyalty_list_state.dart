import 'package:equatable/equatable.dart';

import '../../domain/entities/loyalty_entry.dart';

/// Supported Loyalty List Status values.
enum LoyaltyListStatus { initial, loading, success, failure }

/// State for Loyalty List.
class LoyaltyListState extends Equatable {
  const LoyaltyListState({
    this.status = LoyaltyListStatus.initial,
    this.entries = const <LoyaltyEntry>[],
    this.errorMessage,
  });

  final LoyaltyListStatus status;
  final List<LoyaltyEntry> entries;
  final String? errorMessage;

  int get totalPoints =>
      entries.fold<int>(0, (sum, entry) => sum + entry.points);

  LoyaltyListState copyWith({
    LoyaltyListStatus? status,
    List<LoyaltyEntry>? entries,
    String? errorMessage,
  }) {
    return LoyaltyListState(
      status: status ?? this.status,
      entries: entries ?? this.entries,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, entries, errorMessage];
}
