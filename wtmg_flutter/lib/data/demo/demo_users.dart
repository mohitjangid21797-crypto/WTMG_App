import 'package:flutter/material.dart';
import '../models/academic_rank.dart';
import '../models/admin_role.dart';
import '../models/app_user.dart';

class DemoUsers {
  static const List<AppUser> initialUsers = [
    AppUser(
      id: 'usr-meera',
      displayName: 'Prof. Meera Nair',
      emailPlaceholder: 'meera.nair@wtmg-demo.edu',
      academicRank: AcademicRank.professor,
      adminRoles: [AdminRole.owner],
      avatarColor: Color(0xFF1D4ED8),
      supervisorIds: [],
      researchFocus: 'Watershed Hydrology & Reservoir Optimization',
    ),
    AppUser(
      id: 'usr-arjun',
      displayName: 'Dr. Arjun Deshmukh',
      emailPlaceholder: 'arjun.deshmukh@wtmg-demo.edu',
      academicRank: AcademicRank.postdoc,
      adminRoles: [AdminRole.categoryAdmin],
      avatarColor: Color(0xFF0F766E),
      supervisorIds: ['usr-meera'],
      researchFocus: 'Coupled Surface-Groundwater Modeling',
    ),
    AppUser(
      id: 'usr-priya',
      displayName: 'Priya Kulkarni',
      emailPlaceholder: 'priya.kulkarni@wtmg-demo.edu',
      academicRank: AcademicRank.phd,
      adminRoles: [AdminRole.developer],
      avatarColor: Color(0xFF4338CA),
      supervisorIds: ['usr-meera'],
      coSupervisorIds: ['usr-arjun'],
      researchFocus: 'Urban Flood Forecasting & Sensor Calibration',
    ),
    AppUser(
      id: 'usr-rohan',
      displayName: 'Rohan Verma',
      emailPlaceholder: 'rohan.verma@wtmg-demo.edu',
      academicRank: AcademicRank.mtech,
      adminRoles: [],
      avatarColor: Color(0xFFB45309),
      supervisorIds: ['usr-meera'],
      mentorIds: ['usr-priya'],
      researchFocus: 'Sediment Transport & Basin Telemetry',
    ),
    AppUser(
      id: 'usr-ananya',
      displayName: 'Ananya Iyer',
      emailPlaceholder: 'ananya.iyer@wtmg-demo.edu',
      academicRank: AcademicRank.projectStudent,
      adminRoles: [],
      avatarColor: Color(0xFF0369A1),
      supervisorIds: ['usr-arjun'],
      mentorIds: ['usr-priya'],
      researchFocus: 'Rain-Gauge QA/QC Pipelines',
    ),
    AppUser(
      id: 'usr-kabir',
      displayName: 'Kabir Sharma',
      emailPlaceholder: 'kabir.sharma@wtmg-demo.edu',
      academicRank: AcademicRank.intern,
      adminRoles: [AdminRole.developer],
      avatarColor: Color(0xFF7C2D12),
      supervisorIds: ['usr-arjun'],
      mentorIds: ['usr-priya'],
      researchFocus: 'Hydrological Visualization & Tooling',
    ),
  ];
}
