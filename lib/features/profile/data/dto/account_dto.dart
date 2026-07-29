import 'package:valence_mobile/features/profile/domain/models/account.dart';

class AccountDto {
  const AccountDto({
    required this.id,
    required this.userId,
    required this.name,
    required this.clabe,
    required this.balance,
    this.profilePhotoUrl,
  });

  final String id;
  final String userId;
  final String name;
  final String clabe;
  final double balance;
  final String? profilePhotoUrl;

  factory AccountDto.fromJson(Map<String, dynamic> json) {
    return AccountDto(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      clabe: json['clabe'] as String,
      balance: (json['balance'] as num).toDouble(),
      profilePhotoUrl: json['profile_photo_url'] as String?,
    );
  }

  Account toDomain() {
    return Account(
      id: id,
      userId: userId,
      name: name,
      clabe: clabe,
      balance: balance,
      profilePhotoUrl: profilePhotoUrl,
    );
  }
}
