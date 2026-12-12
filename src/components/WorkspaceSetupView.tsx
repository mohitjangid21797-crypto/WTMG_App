import React, { useState } from 'react';
import { FolderKanban, Upload, UserPlus } from 'lucide-react';
import { ACADEMIC_RANK_LABELS, AcademicRank } from '../data/models/types';
import { useAppState } from '../state/AppStateContext';

export const WorkspaceSetupView: React.FC = () => {
  const { initializeWorkspace, importWorkspaceJson, showToast } = useAppState();
  const [displayName, setDisplayName] = useState('');
  const [email, setEmail] = useState('');
  const [academicRank, setAcademicRank] = useState<AcademicRank>(AcademicRank.Professor);
  const [researchFocus, setResearchFocus] = useState('');
  const [groupName, setGroupName] = useState('');
  const [institution, setInstitution] = useState('');
  const [department, setDepartment] = useState('');
  const [showRestore, setShowRestore] = useState(false);
  const [backupText, setBackupText] = useState('');

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!displayName.trim() || !email.trim()) {
      showToast('Please enter your name and email.');
      return;
    }
    initializeWorkspace({
      displayName,
      email,
      academicRank,
      researchFocus,
      groupName,
      institution,
      department,
    });
  };

  const handleFileUpload = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    const reader = new FileReader();
    reader.onload = () => {
      if (typeof reader.result === 'string') {
        importWorkspaceJson(reader.result);
      }
    };
    reader.readAsText(file);
  };

  return (
    <div className="space-y-5 pb-10">
      <div className="p-5 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-2">
        <div className="w-10 h-10 rounded-xl bg-blue-600 text-white flex items-center justify-center">
          <FolderKanban className="w-5 h-5" />
        </div>
        <h2 className="text-lg font-bold text-slate-900 dark:text-slate-100">
          Set up your WTMG workspace
        </h2>
        <p className="text-xs text-slate-600 dark:text-slate-400 leading-relaxed">
          Start with your own research profile and group configuration. All tasks, lists, projects,
          and members you add are saved locally in your browser.
        </p>
      </div>

      <form
        onSubmit={handleSubmit}
        className="p-5 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3.5"
      >
        <div className="text-sm font-bold flex items-center gap-2">
          <UserPlus className="w-4 h-4 text-blue-600" /> Primary Profile (Workspace Owner)
        </div>

        <div className="space-y-1">
          <label className="block text-xs font-semibold text-slate-600 dark:text-slate-400">
            Full Name *
          </label>
          <input
            type="text"
            required
            value={displayName}
            onChange={(e) => setDisplayName(e.target.value)}
            placeholder="e.g. Dr. Aditi Rao"
            className="w-full px-3 py-2 text-sm rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
          />
        </div>

        <div className="space-y-1">
          <label className="block text-xs font-semibold text-slate-600 dark:text-slate-400">
            Academic Email *
          </label>
          <input
            type="email"
            required
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            placeholder="name@university.edu"
            className="w-full px-3 py-2 text-sm rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
          />
        </div>

        <div className="space-y-1">
          <label className="block text-xs font-semibold text-slate-600 dark:text-slate-400">
            Academic Rank
          </label>
          <select
            value={academicRank}
            onChange={(e) => setAcademicRank(e.target.value as AcademicRank)}
            className="w-full px-3 py-2 text-sm rounded-xl border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
          >
            {(Object.keys(ACADEMIC_RANK_LABELS) as AcademicRank[]).map((r) => (
              <option key={r} value={r}>
                {ACADEMIC_RANK_LABELS[r]}
              </option>
            ))}
          </select>
        </div>

        <div className="space-y-1">
          <label className="block text-xs font-semibold text-slate-600 dark:text-slate-400">
            Research Focus
          </label>
          <input
            type="text"
            value={researchFocus}
            onChange={(e) => setResearchFocus(e.target.value)}
            placeholder="Primary research area or role"
            className="w-full px-3 py-2 text-sm rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
          />
        </div>

        <div className="pt-2 border-t border-slate-200 dark:border-slate-800 space-y-3">
          <div className="text-sm font-bold">Research Group Details</div>
          <div className="space-y-1">
            <label className="block text-xs font-semibold text-slate-600 dark:text-slate-400">
              Group / Lab Name
            </label>
            <input
              type="text"
              value={groupName}
              onChange={(e) => setGroupName(e.target.value)}
              placeholder="e.g. Catchment Hydrology Lab"
              className="w-full px-3 py-2 text-sm rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
            />
          </div>
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-2.5">
            <input
              type="text"
              value={institution}
              onChange={(e) => setInstitution(e.target.value)}
              placeholder="Institution"
              className="w-full px-3 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
            />
            <input
              type="text"
              value={department}
              onChange={(e) => setDepartment(e.target.value)}
              placeholder="Department"
              className="w-full px-3 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
            />
          </div>
        </div>

        <button
          type="submit"
          className="w-full py-2.5 rounded-xl bg-blue-600 hover:bg-blue-700 text-white text-sm font-semibold"
        >
          Create Workspace
        </button>
      </form>

      <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3">
        <button
          type="button"
          onClick={() => setShowRestore((v) => !v)}
          className="w-full flex items-center justify-between text-xs font-semibold text-slate-700 dark:text-slate-300"
        >
          <span className="inline-flex items-center gap-2">
            <Upload className="w-4 h-4 text-blue-600" /> Restore from JSON Backup
          </span>
          <span>{showRestore ? 'Hide' : 'Expand'}</span>
        </button>

        {showRestore && (
          <div className="space-y-2.5 pt-2 border-t border-slate-200 dark:border-slate-800">
            <label className="block text-xs text-slate-500">
              Choose a saved `.json` workspace backup file or paste JSON below:
            </label>
            <input
              type="file"
              accept=".json,application/json"
              onChange={handleFileUpload}
              className="block w-full text-xs text-slate-600 dark:text-slate-300 file:mr-3 file:py-1.5 file:px-3 file:rounded-lg file:border-0 file:text-xs file:font-semibold file:bg-blue-50 file:text-blue-700"
            />
            <textarea
              rows={3}
              value={backupText}
              onChange={(e) => setBackupText(e.target.value)}
              placeholder="Paste workspace backup JSON..."
              className="w-full px-3 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent font-mono"
            />
            <button
              type="button"
              onClick={() => importWorkspaceJson(backupText)}
              className="w-full py-2 rounded-xl border border-slate-300 dark:border-slate-700 text-xs font-semibold"
            >
              Restore Pasted JSON
            </button>
          </div>
        )}
      </div>
    </div>
  );
};
