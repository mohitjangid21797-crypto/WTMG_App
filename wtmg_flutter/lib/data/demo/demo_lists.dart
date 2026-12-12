import 'package:flutter/material.dart';
import '../models/category.dart';
import '../models/work_list.dart';

class DemoLists {
  static const List<Category> initialCategories = [
    Category(
      id: 'cat-field',
      name: 'Fieldwork & Sensors',
      iconLabel: 'sensors',
      displayColor: Color(0xFF0F766E),
      description: 'Gauge deployments, water sampling, and field station maintenance',
    ),
    Category(
      id: 'cat-modeling',
      name: 'Hydrological Modeling',
      iconLabel: 'modeling',
      displayColor: Color(0xFF1D4ED8),
      description: 'SWAT/HEC-RAS runs, calibration, and validation pipelines',
    ),
    Category(
      id: 'cat-manuscript',
      name: 'Manuscripts & Reviews',
      iconLabel: 'manuscripts',
      displayColor: Color(0xFF6D28D9),
      description: 'Journal drafts, peer responses, and thesis chapters',
    ),
    Category(
      id: 'cat-grants',
      name: 'Grants & Ethics',
      iconLabel: 'grants',
      displayColor: Color(0xFFB45309),
      description: 'Funding proposals, MoU compliance, and sponsor progress reports',
    ),
    Category(
      id: 'cat-lab',
      name: 'Group Ops & Seminars',
      iconLabel: 'lab',
      displayColor: Color(0xFF334155),
      description: 'Weekly group meetings, onboarding, and lab infrastructure',
    ),
  ];

  static const List<ListTemplate> initialTemplates = [
    ListTemplate(
      id: 'tpl-field-campaign',
      name: 'Field Sampling Campaign',
      description:
          'Standard checklist for basin sensor deployment, calibration, and data upload.',
      defaultType: WorkListType.work,
      categoryId: 'cat-field',
      sampleTaskTitles: [
        'Verify pressure transducer calibration logs',
        'Pack field sampling kits and chain-of-custody sheets',
        'Upload raw CSV logger dumps to group archive',
      ],
    ),
    ListTemplate(
      id: 'tpl-paper-submission',
      name: 'Journal Manuscript Submission',
      description:
          'Structured sequence from internal pre-review through journal portal submission.',
      defaultType: WorkListType.work,
      categoryId: 'cat-manuscript',
      sampleTaskTitles: [
        'Finalize figures and error-bar captions',
        'Internal co-author review sign-off',
        'Prepare data availability statement and cover letter',
      ],
    ),
    ListTemplate(
      id: 'tpl-personal-sprint',
      name: 'Personal Weekly Research Plan',
      description:
          'Private weekly focus list for literature notes, drafts, and self-paced goals.',
      defaultType: WorkListType.personal,
      categoryId: 'cat-lab',
      sampleTaskTitles: [
        'Summarize three benchmark papers on drought indices',
        'Prepare slides for Friday lab journal club',
      ],
    ),
  ];

  static const List<WorkList> initialLists = [
    WorkList(
      id: 'lst-flood-ops',
      name: 'Basin Model Calibration Sprint',
      description:
          'Shared calibration deliverables for the Godavari flood forecasting pipeline.',
      type: WorkListType.work,
      ownerId: 'usr-meera',
      categoryId: 'cat-modeling',
      projectId: 'prj-basin-flood',
      visibilityLabel: 'Work list · Senior & project visibility',
      sharedWithUserIds: ['usr-arjun', 'usr-priya', 'usr-rohan'],
      seniorVisibilityEnabled: true,
    ),
    WorkList(
      id: 'lst-field-logs',
      name: 'Monsoon Post-Season Sensor Audit',
      description:
          'Field station maintenance, sediment grab samples, and logger recovery.',
      type: WorkListType.work,
      ownerId: 'usr-rohan',
      categoryId: 'cat-field',
      projectId: 'prj-basin-flood',
      visibilityLabel: 'Work list · Visible to supervisors & seniors',
      sharedWithUserIds: ['usr-priya', 'usr-ananya'],
      seniorVisibilityEnabled: true,
    ),
    WorkList(
      id: 'lst-aquifer-confidential',
      name: 'Municipal MoU & Borehole Data Review',
      description:
          'Restricted work list for coastal salinity partner deliverables.',
      type: WorkListType.work,
      ownerId: 'usr-arjun',
      categoryId: 'cat-grants',
      projectId: 'prj-aquifer-salinity',
      visibilityLabel: 'Work list · Restricted to project team',
      sharedWithUserIds: ['usr-priya'],
      seniorVisibilityEnabled: false,
    ),
    WorkList(
      id: 'lst-priya-personal',
      name: 'Priya Thesis Defense Prep (Private)',
      description:
          'Personal checklist for PhD pre-synopsis slides and personal reading notes.',
      type: WorkListType.personal,
      ownerId: 'usr-priya',
      categoryId: 'cat-manuscript',
      visibilityLabel: 'Personal list · Private to owner',
    ),
    WorkList(
      id: 'lst-meera-personal',
      name: 'Faculty Promotion Dossier Notes',
      description: 'Private personal notes and confidential reference drafts.',
      type: WorkListType.personal,
      ownerId: 'usr-meera',
      categoryId: 'cat-grants',
      visibilityLabel: 'Personal list · Private to owner',
    ),
    WorkList(
      id: 'lst-bench-qa',
      name: 'Benchmark Dataset Schema & QA',
      description:
          'Quality-control checks and metadata documentation for open catchment datasets.',
      type: WorkListType.work,
      ownerId: 'usr-priya',
      categoryId: 'cat-lab',
      projectId: 'prj-open-bench',
      visibilityLabel: 'Work list · Group-visible',
      sharedWithUserIds: ['usr-ananya', 'usr-kabir'],
      seniorVisibilityEnabled: true,
    ),
  ];
}
