import '../models/project.dart';

/// Repository interface for research projects and member role assignments.
///
/// TODO(integration): Connect to WTMG server projects endpoints and server-enforced visibility.
abstract class ProjectRepository {
  Future<List<Project>> fetchProjects();
}
