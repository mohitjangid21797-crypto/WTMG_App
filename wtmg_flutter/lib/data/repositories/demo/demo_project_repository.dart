import '../../demo/demo_projects.dart';
import '../../models/project.dart';
import '../project_repository.dart';

class DemoProjectRepository implements ProjectRepository {
  final List<Project> _projects =
      List<Project>.from(DemoProjects.initialProjects);

  @override
  Future<List<Project>> fetchProjects() async => List<Project>.from(_projects);
}
