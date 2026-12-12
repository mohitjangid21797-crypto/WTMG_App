import '../../demo/demo_users.dart';
import '../../models/app_user.dart';
import '../user_repository.dart';

class DemoUserRepository implements UserRepository {
  final List<AppUser> _users = List<AppUser>.from(DemoUsers.initialUsers);

  @override
  Future<List<AppUser>> fetchUsers() async => List<AppUser>.from(_users);

  @override
  Future<AppUser?> fetchUserById(String id) async {
    for (final user in _users) {
      if (user.id == id) return user;
    }
    return null;
  }
}
