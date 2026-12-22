import { useMemo, useState } from 'react';
import {
  CalendarDays,
  CalendarRange,
  ChevronLeft,
  ChevronRight,
} from 'lucide-react';
import type { TaskItem } from '../types';
import {
  MONTH_NAMES_FULL,
  MONTH_NAMES_SHORT,
  WEEKDAYS_TWO,
  WEEKDAYS_UPPER,
  buildMonthGridDays,
  buildWeekDays,
  colorForMemberKey,
  formatWeekRange,
  sameDay,
  sameMonth,
  startOfMonth,
  startOfWeekMonday,
  toDateKey,
} from '../utils/calendar';

interface CalendarGridProps {
  mode: 'week' | 'month';
  tasks: TaskItem[];
  selectedDate: string | null;
  onSelectDate: (dateKey: string | null) => void;
  onOpenTask: (task: TaskItem) => void;
  isDark: boolean;
}

export function CalendarGrid({
  mode,
  tasks,
  selectedDate,
  onSelectDate,
  onOpenTask,
  isDark,
}: CalendarGridProps) {
  const today = useMemo(() => {
    const n = new Date();
    return new Date(n.getFullYear(), n.getMonth(), n.getDate());
  }, []);

  const [weekStart, setWeekStart] = useState<Date>(() => startOfWeekMonday(today));
  const [focusedMonth, setFocusedMonth] = useState<Date>(() => startOfMonth(today));

  const isMonth = mode === 'month';
  const days = useMemo(
    () => (isMonth ? buildMonthGridDays(focusedMonth) : buildWeekDays(weekStart)),
    [focusedMonth, isMonth, weekStart],
  );

  const tasksByDate = useMemo(() => {
    const map = new Map<string, TaskItem[]>();
    for (const task of tasks) {
      const list = map.get(task.dueDate);
      if (list) {
        list.push(task);
      } else {
        map.set(task.dueDate, [task]);
      }
    }
    return map;
  }, [tasks]);

  const totalInView = useMemo(() => {
    if (isMonth) {
      return tasks.filter((t) => {
        const [y, m] = t.dueDate.split('-').map(Number);
        return y === focusedMonth.getFullYear() && m - 1 === focusedMonth.getMonth();
      }).length;
    }
    return days.reduce((sum, d) => sum + (tasksByDate.get(toDateKey(d))?.length ?? 0), 0);
  }, [days, focusedMonth, isMonth, tasks, tasksByDate]);

  const isCurrentView = isMonth
    ? sameMonth(focusedMonth, today)
    : days.some((d) => sameDay(d, today));

  const title = isMonth
    ? `${MONTH_NAMES_FULL[focusedMonth.getMonth()]} ${focusedMonth.getFullYear()}`
    : formatWeekRange(days);

  const subtitle = isMonth
    ? `${totalInView} ${totalInView === 1 ? 'event' : 'events'} scheduled this month`
    : `${totalInView} ${totalInView === 1 ? 'event' : 'events'} scheduled this week`;

  const goPrev = () => {
    if (isMonth) {
      setFocusedMonth((prev) => new Date(prev.getFullYear(), prev.getMonth() - 1, 1));
    } else {
      setWeekStart((prev) => {
        const next = new Date(prev);
        next.setDate(prev.getDate() - 7);
        return next;
      });
    }
  };

  const goNext = () => {
    if (isMonth) {
      setFocusedMonth((prev) => new Date(prev.getFullYear(), prev.getMonth() + 1, 1));
    } else {
      setWeekStart((prev) => {
        const next = new Date(prev);
        next.setDate(prev.getDate() + 7);
        return next;
      });
    }
  };

  const goToday = () => {
    setWeekStart(startOfWeekMonday(today));
    setFocusedMonth(startOfMonth(today));
    onSelectDate(toDateKey(today));
  };

  const handleSelectDay = (day: Date) => {
    const key = toDateKey(day);
    if (selectedDate === key) {
      onSelectDate(null);
      return;
    }
    if (isMonth && !sameMonth(day, focusedMonth)) {
      setFocusedMonth(startOfMonth(day));
    }
    onSelectDate(key);
  };

  const weekCount = Math.ceil(days.length / 7);

  return (
    <div className="rounded-2xl border border-slate-200 bg-white p-2.5 sm:p-4 dark:border-slate-800 dark:bg-slate-900">
      {/* Header controls */}
      <div className="mb-3 flex flex-wrap items-center justify-between gap-2">
        <div className="flex min-w-0 items-center gap-2.5">
          <div className="flex h-8 w-8 shrink-0 items-center justify-center rounded-lg border border-slate-200 bg-blue-50 text-blue-700 dark:border-slate-700 dark:bg-slate-800 dark:text-blue-400">
            {isMonth ? (
              <CalendarDays className="h-4 w-4" />
            ) : (
              <CalendarRange className="h-4 w-4" />
            )}
          </div>
          <div className="min-w-0">
            <h3 className="truncate text-sm font-bold text-slate-900 tabular-nums dark:text-slate-100">
              {title}
            </h3>
            <p className="truncate text-xs text-slate-500 tabular-nums dark:text-slate-400">
              {subtitle}
            </p>
          </div>
        </div>

        <div className="flex flex-wrap items-center gap-1">
          <button
            type="button"
            onClick={goToday}
            className={`rounded-lg border px-2.5 py-1 text-xs font-semibold transition-colors ${
              isCurrentView
                ? 'border-slate-200 text-slate-700 hover:bg-slate-50 dark:border-slate-700 dark:text-slate-200 dark:hover:bg-slate-800'
                : 'border-blue-600 text-blue-700 hover:bg-blue-50 dark:border-blue-400 dark:text-blue-400 dark:hover:bg-blue-950/50'
            }`}
          >
            Today
          </button>
          <button
            type="button"
            onClick={goPrev}
            aria-label={isMonth ? 'Previous month' : 'Previous week'}
            className="rounded-lg p-1.5 text-slate-600 transition-colors hover:bg-slate-100 dark:text-slate-300 dark:hover:bg-slate-800"
          >
            <ChevronLeft className="h-4 w-4" />
          </button>
          <button
            type="button"
            onClick={goNext}
            aria-label={isMonth ? 'Next month' : 'Next week'}
            className="rounded-lg p-1.5 text-slate-600 transition-colors hover:bg-slate-100 dark:text-slate-300 dark:hover:bg-slate-800"
          >
            <ChevronRight className="h-4 w-4" />
          </button>
          {selectedDate !== null && (
            <button
              type="button"
              onClick={() => onSelectDate(null)}
              className="rounded-lg px-2 py-1 text-xs font-semibold text-blue-700 hover:bg-blue-50 dark:text-blue-400 dark:hover:bg-blue-950/50"
            >
              All
            </button>
          )}
        </div>
      </div>

      {/* Equal 7-column grid container (border wraps cleanly around inner grid) */}
      <div className="w-full overflow-hidden rounded-xl border border-slate-200 dark:border-slate-700">
        {/* Shared Monday–Sunday Header Row */}
        <div className="grid w-full grid-cols-7 border-b border-slate-200 bg-slate-50 dark:border-slate-700 dark:bg-slate-800/70">
          {WEEKDAYS_UPPER.map((label, i) => (
            <div
              key={label}
              className={`min-w-0 py-2 text-center ${
                i > 0 ? 'border-l border-slate-200/80 dark:border-slate-700/80' : ''
              }`}
            >
              <span className="hidden text-[10.5px] font-bold tracking-wide text-slate-500 sm:inline dark:text-slate-400">
                {label}
              </span>
              <span className="text-[10px] font-bold text-slate-500 sm:hidden dark:text-slate-400">
                {WEEKDAYS_TWO[i]}
              </span>
            </div>
          ))}
        </div>

        {/* Date cells: exact same 7 equal columns */}
        <div className="w-full">
          {Array.from({ length: weekCount }, (_, row) => (
            <div
              key={row}
              className={`grid w-full grid-cols-7 ${
                row > 0 ? 'border-t border-slate-200/80 dark:border-slate-700/80' : ''
              }`}
            >
              {days.slice(row * 7, row * 7 + 7).map((day, col) => {
                const cellIndex = row * 7 + col;
                const key = toDateKey(day);
                const isToday = sameDay(day, today);
                const isSelected = selectedDate === key;
                const isInMonth = !isMonth || sameMonth(day, focusedMonth);
                const dayTasks = tasksByDate.get(key) ?? [];
                const showMonthTag =
                  isMonth && (day.getDate() === 1 || (!isInMonth && cellIndex === 0));
                const dayLabel = showMonthTag
                  ? `${MONTH_NAMES_SHORT[day.getMonth()]} ${day.getDate()}`
                  : `${day.getDate()}`;

                return (
                  <button
                    key={key}
                    type="button"
                    onClick={() => handleSelectDay(day)}
                    className={`flex min-w-0 flex-col items-stretch p-1 text-left transition-colors sm:p-1.5 ${
                      isMonth ? 'min-h-[68px] sm:min-h-[92px]' : 'min-h-[84px] sm:min-h-[112px]'
                    } ${
                      col > 0 ? 'border-l border-slate-200/80 dark:border-slate-700/80' : ''
                    } ${
                      isToday
                        ? 'bg-blue-50/70 dark:bg-blue-950/35'
                        : isSelected
                          ? 'bg-blue-50/40 dark:bg-slate-800/80'
                          : !isInMonth
                            ? 'bg-slate-50/90 dark:bg-slate-950/50'
                            : 'bg-white hover:bg-slate-50/70 dark:bg-slate-900 dark:hover:bg-slate-800/50'
                    }`}
                  >
                    <div
                      className={`mb-1 flex ${
                        isMonth ? 'justify-center sm:justify-start' : 'justify-center'
                      }`}
                    >
                      <span
                        className={`inline-flex items-center justify-center text-[10.5px] font-bold tabular-nums sm:text-xs ${
                          showMonthTag
                            ? 'hidden h-6 rounded-full px-2 sm:inline-flex'
                            : 'h-5 w-5 rounded-full sm:h-6 sm:w-6'
                        } ${
                          isToday
                            ? 'bg-blue-700 text-white dark:bg-blue-500 dark:text-slate-950'
                            : isSelected
                              ? 'bg-blue-100 text-blue-700 dark:bg-blue-900/70 dark:text-blue-300'
                              : !isInMonth
                                ? 'text-slate-400 dark:text-slate-500'
                                : 'text-slate-800 dark:text-slate-200'
                        }`}
                      >
                        {dayLabel}
                      </span>
                      {showMonthTag && (
                        <span
                          className={`inline-flex h-5 w-5 items-center justify-center rounded-full text-[10.5px] font-bold tabular-nums sm:hidden ${
                            isToday
                              ? 'bg-blue-700 text-white dark:bg-blue-500 dark:text-slate-950'
                              : isSelected
                                ? 'bg-blue-100 text-blue-700 dark:bg-blue-900/70 dark:text-blue-300'
                                : !isInMonth
                                  ? 'text-slate-400 dark:text-slate-500'
                                  : 'text-slate-800 dark:text-slate-200'
                          }`}
                        >
                          {day.getDate()}
                        </span>
                      )}
                    </div>

                    {dayTasks.length > 0 && (
                      <div
                        className={`flex min-w-0 flex-col gap-1 ${
                          !isInMonth ? 'opacity-60' : ''
                        }`}
                      >
                        {dayTasks.slice(0, 3).map((task) => {
                          const color = colorForMemberKey(task.ownerId, isDark);
                          const isDone = task.status === 'done';
                          return (
                            <div
                              key={task.id}
                              role="button"
                              tabIndex={0}
                              onClick={(e) => {
                                e.stopPropagation();
                                onOpenTask(task);
                              }}
                              onKeyDown={(e) => {
                                if (e.key === 'Enter' || e.key === ' ') {
                                  e.preventDefault();
                                  e.stopPropagation();
                                  onOpenTask(task);
                                }
                              }}
                              title={`${task.title} (${task.dueTimeLabel})`}
                              className="min-w-0 rounded px-1 py-0.5 text-left transition-opacity hover:opacity-85 sm:px-1.5 sm:py-1"
                              style={{
                                backgroundColor: `${color}${isDark ? '2e' : '1a'}`,
                                borderLeft: `2.5px solid ${color}`,
                              }}
                            >
                              <div className="hidden truncate text-[9.5px] font-bold leading-tight text-slate-800 sm:block dark:text-slate-100">
                                <span className={isDone ? 'line-through opacity-65' : ''}>
                                  {task.title}
                                </span>
                              </div>
                              <div
                                className="h-1.5 w-full rounded-sm sm:hidden"
                                style={{ backgroundColor: color, opacity: isDone ? 0.5 : 1 }}
                              />
                              <div className="hidden truncate text-[8.5px] font-medium text-slate-500 sm:block dark:text-slate-400">
                                {task.dueTimeLabel}
                              </div>
                            </div>
                          );
                        })}
                        {dayTasks.length > 3 && (
                          <span className="text-center text-[9px] font-bold text-blue-700 tabular-nums dark:text-blue-400">
                            +{dayTasks.length - 3}
                          </span>
                        )}
                      </div>
                    )}
                  </button>
                );
              })}
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
