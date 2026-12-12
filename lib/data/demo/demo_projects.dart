import '../models/project.dart';

class DemoProjects {
  static final List<Project> initialProjects = [
    Project(
      id: 'prj-basin-flood',
      name: 'Godavari Basin Flood Early Warning',
      description:
          'Hydrological forecasting pipeline combining satellite rainfall and in-situ river stage telemetry across 18 sub-catchments.',
      ownerId: 'usr-meera',
      startDate: DateTime(2026, 9, 1),
      dueDate: DateTime(2027, 2, 28),
      progress: 68,
      visibleToWholeGroup: true,
      visibilityLabel: 'Visible to whole group',
      members: const [
        ProjectMemberAssignment(userId: 'usr-meera', role: ProjectMemberRole.manager),
        ProjectMemberAssignment(userId: 'usr-arjun', role: ProjectMemberRole.manager),
        ProjectMemberAssignment(userId: 'usr-priya', role: ProjectMemberRole.member),
        ProjectMemberAssignment(userId: 'usr-rohan', role: ProjectMemberRole.member),
        ProjectMemberAssignment(userId: 'usr-ananya', role: ProjectMemberRole.viewer),
      ],
    ),
    Project(
      id: 'prj-aquifer-salinity',
      name: 'Coastal Aquifer Salinity Audit',
      description:
          'Confidential municipal groundwater quality assessment and saltwater intrusion modeling under MoU review.',
      ownerId: 'usr-arjun',
      startDate: DateTime(2026, 10, 15),
      dueDate: DateTime(2027, 1, 30),
      progress: 45,
      visibleToWholeGroup: false,
      visibilityLabel: 'Restricted to project members',
      members: const [
        ProjectMemberAssignment(userId: 'usr-arjun', role: ProjectMemberRole.manager),
        ProjectMemberAssignment(userId: 'usr-meera', role: ProjectMemberRole.viewer),
        ProjectMemberAssignment(userId: 'usr-priya', role: ProjectMemberRole.member),
      ],
    ),
    Project(
      id: 'prj-open-bench',
      name: 'Open Catchment Benchmark Dataset',
      description:
          'Curated, QA-verified multi-year discharge and meteorological benchmark repository for academic teaching.',
      ownerId: 'usr-priya',
      startDate: DateTime(2026, 11, 1),
      dueDate: DateTime(2027, 3, 15),
      progress: 34,
      visibleToWholeGroup: true,
      visibilityLabel: 'Visible to whole group',
      members: const [
        ProjectMemberAssignment(userId: 'usr-priya', role: ProjectMemberRole.manager),
        ProjectMemberAssignment(userId: 'usr-ananya', role: ProjectMemberRole.member),
        ProjectMemberAssignment(userId: 'usr-kabir', role: ProjectMemberRole.member),
        ProjectMemberAssignment(userId: 'usr-rohan', role: ProjectMemberRole.viewer),
      ],
    ),
  ];
}
