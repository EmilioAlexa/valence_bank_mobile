import 'package:valence_mobile/features/transactions/domain/models/movement.dart';

class MovementDto {
  const MovementDto(this.json);

  final Map<String, dynamic> json;

  factory MovementDto.fromJson(Map<String, dynamic> json) {
    return MovementDto(Map.unmodifiable(json));
  }

  Movement toDomain() => Movement(json);
}
