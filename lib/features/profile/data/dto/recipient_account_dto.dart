import 'package:valence_mobile/features/profile/domain/models/recipient_account.dart';

class RecipientAccountDto {
  const RecipientAccountDto({
    required this.id,
    required this.name,
    this.profilePhotoUrl,
  });

  final String id;
  final String name;
  final String? profilePhotoUrl;

  factory RecipientAccountDto.fromJson(Map<String, dynamic> json) {
    return RecipientAccountDto(
      id: json['id'] as String,
      name: json['name'] as String,
      profilePhotoUrl: json['profile_photo_url'] as String?,
    );
  }

  RecipientAccount toDomain() {
    return RecipientAccount(
      id: id,
      name: name,
      profilePhotoUrl: profilePhotoUrl,
    );
  }
}
