import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:valence_mobile/features/authentication/user_profile.dart';

/// Reads the profile created by the database trigger in `public.users`.
/// This service deliberately has no insert or update operations.
class UserProfileService {
  UserProfileService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<UserProfile?> getCurrentProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    final profile = await _client
        .from('users')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (profile == null) return null;
    return UserProfile.fromMap(profile);
  }
}
