import '../models/category.dart';
import '../models/work_list.dart';

class DemoLists {
  static const List<Category> initialCategories = [];

  static const List<ListTemplate> initialTemplates = [
    ListTemplate(
      id: 'tpl-field-campaign',
      name: 'Field Sampling Campaign',
      description:
          'Standard checklist for sensor deployment, calibration, and data upload.',
      defaultType: WorkListType.work,
      categoryId: 'Fieldwork & Sensors',
      sampleTaskTitles: [
        'Verify sensor calibration logs',
        'Pack field sampling kits and chain-of-custody sheets',
        'Upload raw logger dumps to group archive',
      ],
    ),
    ListTemplate(
      id: 'tpl-paper-submission',
      name: 'Journal Manuscript Submission',
      description:
          'Structured sequence from internal pre-review through journal submission.',
      defaultType: WorkListType.work,
      categoryId: 'Manuscripts & Reviews',
      sampleTaskTitles: [
        'Finalize figures and captions',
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
      categoryId: 'Research Operations',
      sampleTaskTitles: [
        'Summarize benchmark papers',
        'Prepare slides for weekly lab seminar',
      ],
    ),
  ];

  static const List<WorkList> initialLists = [];
}
