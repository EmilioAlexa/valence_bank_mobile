class RecipientAccount {
  const RecipientAccount({
    required this.id,
    required this.name,
    this.profilePhotoUrl,
  });

  final String id;
  final String name;
  final String? profilePhotoUrl;
}
