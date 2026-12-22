import type { DemoTeamMember, WorkspaceTask } from '../types';

export function toDateKey(date: Date): string {
  const y = date.getFullYear();
  const m = String(date.getMonth() + 1).padStart(2, '0');
  const d = String(date.getDate()).padStart(2, '0');
  return `${y}-${m}-${d}`;
}

export function parseDateKey(key: string): Date {
  const [y, m, d] = key.split('-').map(Number);
  return new Date(y, (m || 1) - 1, d || 1);
}

export function addDays(date: Date, days: number): Date {
  return new Date(date.getFullYear(), date.getMonth(), date.getDate() + days);
}

export function isSameDay(a: Date, b: Date): boolean {
  return (
    a.getFullYear() === b.getFullYear() &&
    a.getMonth() === b.getMonth() &&
    a.getDate() === b.getDate()
  );
}

export interface MonthCell {
  date: Date;
  key: string;
  dayNumber: number;
  inCurrentMonth: boolean;
  isToday: boolean;
}

/**
 * Generates a full Monday–Sunday month grid (5 or 6 rows, always 7 columns per row).
 */
export function buildMonthGrid(anchor: Date, today: Date = new Date()): MonthCell[] {
  const year = anchor.getFullYear();
  const month = anchor.getMonth();
  const firstOfMonth = new Date(year, month, 1);
  // Convert JS Sunday=0..Saturday=6 into Monday=0..Sunday=6
  const startOffset = (firstOfMonth.getDay() + 6) % 7;
  const gridStart = new Date(year, month, 1 - startOffset);

  const daysInMonth = new Date(year, month + 1, 0).getDate();
  const totalNeeded = startOffset + daysInMonth;
  const totalCells = Math.ceil(totalNeeded / 7) * 7;

  const cells: MonthCell[] = [];
  for (let i = 0; i < totalCells; i++) {
    const date = addDays(gridStart, i);
    cells.push({
      date,
      key: toDateKey(date),
      dayNumber: date.getDate(),
      inCurrentMonth: date.getMonth() === month && date.getFullYear() === year,
      isToday: isSameDay(date, today),
    });
  }
  return cells;
}

export const WEEKDAY_LABELS = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
export const WEEKDAY_SHORT_LABELS = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

export function formatMonthTitle(date: Date): string {
  return date.toLocaleDateString(undefined, { month: 'long', year: 'numeric' });
}

export function formatShortDate(key: string): string {
  const d = parseDateKey(key);
  return d.toLocaleDateString(undefined, { month: 'short', day: 'numeric' });
}

export const DEMO_TEAM_MEMBERS: DemoTeamMember[] = [
  {
    id: 'mem-1',
    displayName: 'Prof. Anshul Yadav',
    email: 'faculty.example@wtmg.local',
    academicRank: 'professor',
    color: '#0A6670',
    initials: 'AY',
    focus: 'Watershed Hydrology',
  },
  {
    id: 'mem-2',
    displayName: 'Dr. Kavya Menon',
    email: 'postdoc.example@wtmg.local',
    academicRank: 'postdoc',
    color: '#1D4ED8',
    initials: 'KM',
    focus: 'Flood Forecasting',
  },
  {
    id: 'mem-3',
    displayName: 'Priya Nair',
    email: 'phd.example@wtmg.local',
    academicRank: 'phd',
    color: '#7C3AED',
    initials: 'PN',
    focus: 'SWAT Basin Calibration',
  },
  {
    id: 'mem-4',
    displayName: 'Rohan Sharma',
    email: 'mtech.example@wtmg.local',
    academicRank: 'mtech',
    color: '#B45309',
    initials: 'RS',
    focus: 'GIS Rainfall Analysis',
  },
];

export function createInitialDemoTasks(referenceDate: Date = new Date()): WorkspaceTask[] {
  const offset = (days: number) => toDateKey(addDays(referenceDate, days));
  return [
    {
      id: 'tsk-1',
      title: 'Calibrate upper basin SWAT parameters',
      description: 'Compare observed discharge curves against baseline simulation run.',
      status: 'in_progress',
      priority: 'high',
      dueDate: offset(0),
      dueTimeLabel: '16:00',
      assigneeId: 'usr-demo-local',
      projectLabel: 'Ganga Basin Study',
      categoryLabel: 'Modeling',
    },
    {
      id: 'tsk-2',
      title: 'Review rainfall interpolation draft',
      description: 'Check station weighting notes before weekly group seminar.',
      status: 'in_review',
      priority: 'medium',
      dueDate: offset(2),
      dueTimeLabel: '11:30',
      assigneeId: 'mem-3',
      projectLabel: 'Monsoon Telemetry',
      categoryLabel: 'Review',
      reviewPending: true,
    },
    {
      id: 'tsk-3',
      title: 'Prepare monthly sensor QA summary',
      description: 'Summarize missing gauge readings and outlier corrections.',
      status: 'todo',
      priority: 'medium',
      dueDate: offset(-2),
      dueTimeLabel: '17:00',
      assigneeId: 'usr-demo-local',
      projectLabel: 'Monsoon Telemetry',
      categoryLabel: 'Field Data',
    },
    {
      id: 'tsk-4',
      title: 'Finalize literature matrix on sediment yield',
      description: 'Organize key findings from 12 recent watershed papers.',
      status: 'done',
      priority: 'low',
      dueDate: offset(-4),
      dueTimeLabel: '14:00',
      assigneeId: 'mem-2',
      projectLabel: 'Ganga Basin Study',
      categoryLabel: 'Writing',
    },
    {
      id: 'tsk-5',
      title: 'Run ensemble forecast verification script',
      description: 'Export RMSE and NSE metrics for presentation figures.',
      status: 'todo',
      priority: 'urgent',
      dueDate: offset(5),
      dueTimeLabel: '15:00',
      assigneeId: 'mem-4',
      projectLabel: 'Flood Early Warning',
      categoryLabel: 'Analysis',
    },
    {
      id: 'tsk-6',
      title: 'Weekly lab progress briefing slides',
      description: 'Outline milestones completed and upcoming blockers.',
      status: 'in_progress',
      priority: 'medium',
      dueDate: offset(9),
      dueTimeLabel: '10:00',
      assigneeId: 'usr-demo-local',
      projectLabel: 'Group Admin',
      categoryLabel: 'Seminar',
    },
  ];
}
