enum AcademicRank {
  professor(
    label: 'Professor / Group Head',
    shortLabel: 'Professor',
    seniorityLevel: 7,
  ),
  postdoc(
    label: 'Postdoctoral Researcher',
    shortLabel: 'Postdoc',
    seniorityLevel: 6,
  ),
  phd(
    label: 'PhD Scholar',
    shortLabel: 'PhD Scholar',
    seniorityLevel: 5,
  ),
  mtech(
    label: 'M.Tech Scholar',
    shortLabel: 'M.Tech Scholar',
    seniorityLevel: 4,
  ),
  projectStudent(
    label: 'Project Student',
    shortLabel: 'Project Student',
    seniorityLevel: 3,
  ),
  intern(
    label: 'Intern',
    shortLabel: 'Intern',
    seniorityLevel: 2,
  ),
  other(
    label: 'Other member',
    shortLabel: 'Other member',
    seniorityLevel: 1,
  );

  const AcademicRank({
    required this.label,
    required this.shortLabel,
    required this.seniorityLevel,
  });

  final String label;
  final String shortLabel;
  final int seniorityLevel;

  bool get isSeniorRole => seniorityLevel >= AcademicRank.postdoc.seniorityLevel;
}
