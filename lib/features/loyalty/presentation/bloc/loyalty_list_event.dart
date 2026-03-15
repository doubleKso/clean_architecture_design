import 'package:equatable/equatable.dart';

/// Event for Loyalty List.
sealed class LoyaltyListEvent extends Equatable {
  const LoyaltyListEvent();

  @override
  List<Object?> get props => [];
}

/// Represents Loyalty List Requested.
final class LoyaltyListRequested extends LoyaltyListEvent {
  const LoyaltyListRequested();
}
