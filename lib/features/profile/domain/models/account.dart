class Account {
  const Account({
    required this.id,
    required this.userId,
    required this.profilePhoto,
    required this.name,
    required this.clabe,
    required this.balance,
    this.profilePhotoUrl,
  });

  final String id;
  final String userId;
  final String profilePhoto;
  final String name;
  final String clabe;
  final double balance;
  final String? profilePhotoUrl;

  factory Account.fromJson(Map<String, dynamic> json) {
    return Account(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      profilePhoto: json['profile_photo'] as String,
      name: json['name'] as String,
      clabe: json['clabe'] as String,
      balance: (json['balance'] as num).toDouble(),
      profilePhotoUrl: json['profile_photo_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'profile_photo': profilePhoto,
      'name': name,
      'clabe': clabe,
      'balance': balance,
      'profile_photo_url': profilePhotoUrl,
    };
  }

  Account copyWith({
    String? id,
    String? userId,
    String? profilePhoto,
    String? name,
    String? clabe,
    double? balance,
    Object? profilePhotoUrl = _unset,
  }) {
    return Account(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      name: name ?? this.name,
      clabe: clabe ?? this.clabe,
      balance: balance ?? this.balance,
      profilePhotoUrl: identical(profilePhotoUrl, _unset)
          ? this.profilePhotoUrl
          : profilePhotoUrl as String?,
    );
  }
}

const _unset = Object();
