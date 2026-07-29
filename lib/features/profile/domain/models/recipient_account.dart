class RecipientAccount {
  const RecipientAccount({
    required this.id,
    required this.profilePhoto,
    required this.name,
    this.profilePhotoUrl,
  });

  final String id;
  final String profilePhoto;
  final String name;
  final String? profilePhotoUrl;

  factory RecipientAccount.fromJson(Map<String, dynamic> json) {
    return RecipientAccount(
      id: json['id'] as String,
      profilePhoto: json['profile_photo'] as String,
      name: json['name'] as String,
      profilePhotoUrl: json['profile_photo_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'profile_photo': profilePhoto,
      'name': name,
      'profile_photo_url': profilePhotoUrl,
    };
  }

  RecipientAccount copyWith({
    String? id,
    String? profilePhoto,
    String? name,
    Object? profilePhotoUrl = _unset,
  }) {
    return RecipientAccount(
      id: id ?? this.id,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      name: name ?? this.name,
      profilePhotoUrl: identical(profilePhotoUrl, _unset)
          ? this.profilePhotoUrl
          : profilePhotoUrl as String?,
    );
  }
}

const _unset = Object();
