import 'package:equatable/equatable.dart';

/// Represents Loyalty Entry.
class LoyaltyEntry extends Equatable {
  const LoyaltyEntry({
    required this.id,
    required this.title,
    required this.points,
    required this.createdAt,
  });

  final String id;
  final String title;
  final int points;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, title, points, createdAt];
}
