enum AdminRole {
  owner(
    label: 'Owner',
    description: 'Manages group details, member approvals, and group backups.',
  ),
  developer(
    label: 'Developer',
    description: 'Previews app releases, diagnostics, and system status.',
  ),
  categoryAdmin(
    label: 'Category admin',
    description: 'Manages shared categories and list templates.',
  );

  const AdminRole({
    required this.label,
    required this.description,
  });

  final String label;
  final String description;
}
