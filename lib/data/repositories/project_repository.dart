import '../models/project.dart';

/// Repository interface for research projects and member role assignments.
abstract class ProjectRepository {
  Future<List<Project>> fetchProjects();
}
