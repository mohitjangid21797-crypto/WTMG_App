import '../models/app_user.dart';

/// Repository interface for team profiles and directory data.
///
/// TODO(integration): Implement remote API user directory, auth session,
/// and bearer-token storage against the WTMG server.
abstract class UserRepository {
  Future<List<AppUser>> fetchUsers();
  Future<AppUser?> fetchUserById(String id);
}
