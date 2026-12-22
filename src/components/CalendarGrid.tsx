import React, { useMemo } from 'react';
import { ChevronLeft, ChevronRight } from 'lucide-react';
import type { DemoTeamMember, WorkspaceTask } from '../types';
import {
  buildMonthGrid,
  formatMonthTitle,
  toDateKey,
  WEEKDAY_LABELS,
  WEEKDAY_SHORT_LABELS,
} from '../utils/calendar';

interface CalendarGridProps {
  monthAnchor: Date;
  selectedDate: string;
  tasks: WorkspaceTask[];
  membersById: Record<string, { color: string; displayName: string } | DemoTeamMember>;
  onPrevMonth: () => void;
  onNextMonth: () => void;
  onToday: () => void;
  onSelectDate: (dateKey: string) => void;
  onTaskClick: (task: WorkspaceTask) => void;
}

export const CalendarGrid: React.FC<CalendarGridProps> = ({
  monthAnchor,
  selectedDate,
  tasks,
  membersById,
  onPrevMonth,
  onNextMonth,
  onToday,
  onSelectDate,
  onTaskClick,
}) => {
  const today = useMemo(() => new Date(), []);
  const cells = useMemo(() => buildMonthGrid(monthAnchor, today), [monthAnchor, today]);

  const tasksByDate = useMemo(() => {
    const map: Record<string, WorkspaceTask[]> = {};
    for (const task of tasks) {
      if (!map[task.dueDate]) map[task.dueDate] = [];
      map[task.dueDate].push(task);
    }
    return map;
  }, [tasks]);

  const todayKey = toDateKey(today);

  return (
    <div className="w-full min-w-0 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 shadow-xs overflow-hidden">
      {/* Header controls */}
      <div className="flex flex-wrap items-center justify-between gap-2 px-3 sm:px-4 py-3 border-b border-slate-200 dark:border-slate-800">
        <h3 className="text-sm sm:text-base font-bold text-slate-900 dark:text-slate-100 truncate">
          {formatMonthTitle(monthAnchor)}
        </h3>
        <div className="flex items-center gap-1.5">
          <button
            type="button"
            onClick={onToday}
            className="px-2.5 py-1 text-xs font-semibold rounded-lg border border-slate-200 dark:border-slate-700 text-slate-700 dark:text-slate-200 hover:bg-slate-100 dark:hover:bg-slate-800 transition-colors"
          >
            Today
          </button>
          <button
            type="button"
            onClick={onPrevMonth}
            aria-label="Previous month"
            className="p-1.5 rounded-lg border border-slate-200 dark:border-slate-700 text-slate-700 dark:text-slate-200 hover:bg-slate-100 dark:hover:bg-slate-800 transition-colors"
          >
            <ChevronLeft className="w-4 h-4" />
          </button>
          <button
            type="button"
            onClick={onNextMonth}
            aria-label="Next month"
            className="p-1.5 rounded-lg border border-slate-200 dark:border-slate-700 text-slate-700 dark:text-slate-200 hover:bg-slate-100 dark:hover:bg-slate-800 transition-colors"
          >
            <ChevronRight className="w-4 h-4" />
          </button>
        </div>
      </div>

      {/* Seven equal-width columns Monday–Sunday, guaranteed no horizontal overflow */}
      <div className="grid grid-cols-7 w-full min-w-0 bg-slate-50 dark:bg-slate-800/50 border-b border-slate-200 dark:border-slate-800">
        {WEEKDAY_LABELS.map((label, idx) => (
          <div
            key={label}
            className="min-w-0 py-2 px-1 text-center text-[11px] font-semibold uppercase tracking-wide text-slate-500 dark:text-slate-400"
          >
            <span className="hidden sm:inline">{label}</span>
            <span className="sm:hidden">{WEEKDAY_SHORT_LABELS[idx]}</span>
          </div>
        ))}
      </div>

      <div className="grid grid-cols-7 w-full min-w-0 divide-x divide-y divide-slate-200/80 dark:divide-slate-800">
        {cells.map((cell) => {
          const dayTasks = tasksByDate[cell.key] ?? [];
          const isSelected = cell.key === selectedDate;
          const isTodayCell = cell.key === todayKey;

          return (
            <button
              key={cell.key}
              type="button"
              onClick={() => onSelectDate(cell.key)}
              className={`min-w-0 min-h-[64px] sm:min-h-[96px] p-1 sm:p-1.5 text-left flex flex-col items-stretch justify-start transition-colors overflow-hidden ${
                cell.inCurrentMonth
                  ? 'bg-white dark:bg-slate-900 hover:bg-slate-50 dark:hover:bg-slate-800/60'
                  : 'bg-slate-50/70 dark:bg-slate-950/60 text-slate-400 dark:text-slate-600'
              } ${
                isSelected
                  ? 'ring-2 ring-inset ring-[#0A6670] dark:ring-teal-400 bg-teal-50/40 dark:bg-teal-950/30'
                  : ''
              }`}
            >
              <div className="flex items-center justify-between gap-0.5 mb-1 min-w-0">
                <span
                  className={`inline-flex items-center justify-center w-5 h-5 sm:w-6 sm:h-6 rounded-full text-[11px] sm:text-xs font-semibold shrink-0 ${
                    isTodayCell
                      ? 'bg-[#0A6670] text-white'
                      : cell.inCurrentMonth
                        ? 'text-slate-800 dark:text-slate-200'
                        : 'text-slate-400 dark:text-slate-600'
                  }`}
                >
                  {cell.dayNumber}
                </span>
                {dayTasks.length > 0 && (
                  <span className="text-[10px] font-medium text-slate-500 dark:text-slate-400 sm:hidden shrink-0">
                    {dayTasks.length}
                  </span>
                )}
              </div>

              {/* Event pills on tablet/desktop */}
              <div className="hidden sm:flex flex-col gap-0.5 min-w-0">
                {dayTasks.slice(0, 2).map((task) => {
                  const ownerColor = membersById[task.assigneeId]?.color ?? '#0A6670';
                  return (
                    <span
                      key={task.id}
                      role="button"
                      tabIndex={0}
                      onClick={(e) => {
                        e.stopPropagation();
                        onTaskClick(task);
                      }}
                      onKeyDown={(e) => {
                        if (e.key === 'Enter' || e.key === ' ') {
                          e.stopPropagation();
                          onTaskClick(task);
                        }
                      }}
                      className="block w-full min-w-0 truncate rounded px-1.5 py-0.5 text-[10px] font-medium text-white hover:opacity-90"
                      style={{ backgroundColor: ownerColor }}
                      title={task.title}
                    >
                      {task.status === 'done' ? '✓ ' : ''}
                      {task.title}
                    </span>
                  );
                })}
                {dayTasks.length > 2 && (
                  <span className="text-[10px] font-medium text-slate-500 dark:text-slate-400 px-1 truncate">
                    +{dayTasks.length - 2} more
                  </span>
                )}
              </div>

              {/* Compact dots on narrow phones so Sunday is never clipped */}
              {dayTasks.length > 0 && (
                <div className="flex sm:hidden flex-wrap gap-0.5 mt-auto pt-1 min-w-0">
                  {dayTasks.slice(0, 4).map((task) => {
                    const ownerColor = membersById[task.assigneeId]?.color ?? '#0A6670';
                    return (
                      <span
                        key={task.id}
                        className="w-1.5 h-1.5 rounded-full shrink-0"
                        style={{ backgroundColor: ownerColor }}
                      />
                    );
                  })}
                </div>
              )}
            </button>
          );
        })}
      </div>
    </div>
  );
};
