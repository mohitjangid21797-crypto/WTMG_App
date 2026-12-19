# Administering WTMG

Three kinds of admin role exist alongside the academic hierarchy. They can be combined.

| Role | Who (initially) | Can |
|---|---|---|
| **Owner** | Dr. Anshul Yadav, ReAquaFlow | Approve sign-ups and email moves, set roles, make owners and developers, deactivate accounts, edit group details, run and restore group backups. |
| **Developer** | Yaswanth Aragonda | Everything an owner can, plus publishing Android releases and reading the outgoing email log. |
| **Category admin** | none | Add, edit and archive the group's categories and templates, and answer category requests. Owners and developers can do this too. |

Admin roles never reveal anyone's lists or tasks. What a person sees depends only on their rank in the group and on what is shared with them.

## Who sees what

| | Owner of the item | People ranked above the owner | People ranked equal or below | Shared with (list members / project members / people on the task) |
|---|---|---|---|---|
| **Work list** | everything | read and comment | nothing | as shared |
| **Personal list** | everything | nothing | nothing | as shared |
| **Project** | everything | read and comment | nothing (unless *visible to the whole group*) | members: edit; managers: manage; viewers: read |
| **Restricted task** in a work list | everything | read and comment | nothing | only people on the task and the list's managers |

Ranks, highest first: Professor / Group Head (100), Postdoctoral Researcher (80), PhD Scholar (60), M.Tech Scholar (40), Project Student (30), Intern (20), Other member (10). People can **assign** work to themselves and anyone at or below their own rank; the Group Head can assign anyone. Seniors can always be added as reviewers or watchers. Everything is enforced by the server for every change, whatever the app shows.

## Approvals

**Admin › Approvals** lists:

- **People waiting to join**: sign-ups that need a decision. You can change the role before approving. Personal (non-IIT Roorkee) addresses are marked.
- **Moving to a personal email**: members who confirmed a new non-institute address. Approving switches their sign-in email; nothing else in the account changes.
- **Haven't confirmed their email**: useful while email isn't working. *Confirm email* applies the same rules as clicking the link.

Owners get a notification and an email for each new request.

### Pre-approved emails

**Admin › Pre-approved emails** holds addresses that are let in as soon as they confirm their email, at the listed role or lower. It starts with the 26 IIT Roorkee addresses published on the group website. Adding an address here sends nothing to that person.

## People and roles

**Admin › People and roles** shows everyone. The Group Head and owners can change academic roles (only owners can change the Group Head role). Owners and developers can grant owner, developer and category-admin roles and deactivate accounts. A deactivated person is signed out everywhere and can't sign in; their work stays where it is. There must always be at least one owner.

## Linking supervisors and students

The Group Head, postdocs and owners can link a supervisor (or co-supervisor, or mentor) to a student on the **Team** page. Links show on profiles and in the work map. They don't change who can see what.

## Categories and templates

**Admin › Categories**:

- **Add the 15 suggested**: Thesis Work, Conference Work, TA Duty, Research Paper, Literature Review, Research Project, Laboratory Work, Fieldwork, Data Collection, Data Analysis, Report Preparation, Presentation Preparation, Administrative Work, Meetings, Other Academic Activities.
- **New category**: name, icon, colour, and optionally which roles may pick it.
- **Archive** hides a category from new lists and projects; existing lists keep it and keep working. Categories are never deleted.
- **Templates**: a starter set of tasks with deadlines counted in days from a start date. People can pick a template when creating a list in that category.
- **Requests from members** appear at the top. *Add category* creates it (or reuses one with the same name) and tells the person.

Changes reach everyone's devices within seconds.

## Group details

**Admin › Group details**: group name, department, institute, the institute email domain (addresses on it can move accounts without approval), the default daily-summary time, and whether lists may have no category. The *Prepared by ReAquaFlow Private Limited* credit is fixed.

## Group backups

**Admin › Group backups**: back up now, download a backup, upload a backup file from elsewhere, connect Google Drive for off-NAS copies, and restore. Restoring replaces everything with the backup's contents after making a safety backup; it needs your password and typing RESTORE. See [BACKUP-RESTORE.md](BACKUP-RESTORE.md).

## App releases (developer)

**Admin › App releases** shows the live web update the server offers phones, and lets the developer publish a new Android version (APK) with release notes. Phones with the app get a notification and an *Install* banner. *Withdraw* stops offering a version. See [RELEASING.md](RELEASING.md).

## System

**Admin › System** shows whether email, notifications and backups are working, the last backup, connected devices and data counts, and sends a test email. Developers also see the last 50 outgoing emails.

## Command line

Inside the app container (see [DEPLOYMENT.md](DEPLOYMENT.md)): `node cli.js help` lists commands for confirming emails, approving sign-ups, granting roles, printing password-reset links, importing pre-approved addresses, running and restoring backups, publishing releases and testing email.
