class Account {
  const Account({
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
}
