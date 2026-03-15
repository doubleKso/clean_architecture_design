import 'package:equatable/equatable.dart';

/// Represents Campaign.
class Campaign extends Equatable {
  const Campaign({
    required this.id,
    required this.title,
    required this.description,
    required this.startsAt,
    required this.endsAt,
  });

  final String id;
  final String title;
  final String description;
  final DateTime startsAt;
  final DateTime endsAt;

  @override
  List<Object?> get props => [id, title, description, startsAt, endsAt];
}
