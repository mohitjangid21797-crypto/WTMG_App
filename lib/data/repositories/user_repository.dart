import '../models/app_user.dart';

/// Repository interface for team profiles and directory data.
/// and bearer-token storage against the WTMG server.
abstract class UserRepository {
  Future<List<AppUser>> fetchUsers();
  Future<AppUser?> fetchUserById(String id);
}
