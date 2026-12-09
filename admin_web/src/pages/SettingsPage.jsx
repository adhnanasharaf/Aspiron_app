import React, { useState } from 'react';
import { Database, Key, CheckCircle, AlertCircle, Download, Upload, Copy } from 'lucide-react';
import { isSupabaseConfigured } from '../services/dataService';

export default function SettingsPage() {
  const [supabaseUrl, setSupabaseUrl] = useState(
    localStorage.getItem('aspiron_supabase_url') ||
    import.meta.env.VITE_SUPABASE_URL ||
    'https://qtymztdqupkcwjdeiivz.supabase.co'
  );
  const [supabaseKey, setSupabaseKey] = useState(
    localStorage.getItem('aspiron_supabase_key') ||
    import.meta.env.VITE_SUPABASE_KEY ||
    ''
  );
  const [savedSuccess, setSavedSuccess] = useState(false);
  const [copied, setCopied] = useState(false);

  const handleSave = (e) => {
    e.preventDefault();
    localStorage.setItem('aspiron_supabase_url', supabaseUrl.trim());
    localStorage.setItem('aspiron_supabase_key', supabaseKey.trim());
    setSavedSuccess(true);
    setTimeout(() => {
      window.location.reload();
    }, 1200);
  };

  const handleClear = () => {
    if (confirm('Disconnect Supabase and switch back to Local Browser Storage mode?')) {
      localStorage.removeItem('aspiron_supabase_url');
      localStorage.removeItem('aspiron_supabase_key');
      window.location.reload();
    }
  };

  const handleExportData = () => {
    const backup = {
      batches: JSON.parse(localStorage.getItem('aspiron_batches') || '[]'),
      modules: JSON.parse(localStorage.getItem('aspiron_modules') || '[]'),
      lectures: JSON.parse(localStorage.getItem('aspiron_lectures') || '[]'),
      students: JSON.parse(localStorage.getItem('aspiron_students') || '[]'),
      questions: JSON.parse(localStorage.getItem('aspiron_questions') || '[]'),
      quizzes: JSON.parse(localStorage.getItem('aspiron_quizzes') || '[]'),
      exportedAt: new Date().toISOString()
    };
    const blob = new Blob([JSON.stringify(backup, null, 2)], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `aspiron_backup_${new Date().toISOString().split('T')[0]}.json`;
    a.click();
  };

  return (
    <div className="space-y-6 max-w-4xl">
      {/* Header */}
      <div className="bg-slate-900/60 p-6 rounded-2xl border border-slate-800">
        <h3 className="text-xl font-bold text-white flex items-center gap-2">
          <Database className="w-5 h-5 text-teal-400" />
          Cloud Database & Supabase Synchronization
        </h3>
        <p className="text-sm text-slate-400 mt-1">
          Connect your live Supabase cloud project so changes made here immediately sync to student mobile apps.
        </p>
      </div>

      {/* Supabase Connection Form */}
      <div className="bg-[#0F172A] border border-slate-800 rounded-2xl p-6 space-y-6">
        <div className="flex items-center justify-between pb-3 border-b border-slate-800">
          <h4 className="text-sm font-bold text-white uppercase tracking-wider">
            Supabase Project Credentials
          </h4>
          <span className={`text-xs px-2.5 py-0.5 rounded-full font-semibold ${isSupabaseConfigured()
            ? 'bg-emerald-500/10 text-emerald-400 border border-emerald-500/20'
            : 'bg-amber-500/10 text-amber-300 border border-amber-500/20'
            }`}>
            {isSupabaseConfigured() ? 'Connected to Cloud' : 'Operating in Local Sandbox Mode'}
          </span>
        </div>

        <form onSubmit={handleSave} className="space-y-4">
          <div>
            <label className="block text-xs font-semibold text-slate-300 mb-1">
              Project URL
            </label>
            <input
              type="url"
              placeholder="https://xyzprojectid.supabase.co"
              value={supabaseUrl}
              onChange={(e) => setSupabaseUrl(e.target.value)}
              className="w-full px-3.5 py-2.5 rounded-xl bg-slate-900 border border-slate-700 text-white font-mono text-xs focus:outline-none focus:border-teal-500"
            />
            <p className="text-[11px] text-slate-500 mt-1">
              Found under Project Settings → API in your Supabase Dashboard.
            </p>
          </div>

          <div>
            <label className="block text-xs font-semibold text-slate-300 mb-1">
              Anon / Public API Key
            </label>
            <input
              type="password"
              placeholder="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
              value={supabaseKey}
              onChange={(e) => setSupabaseKey(e.target.value)}
              className="w-full px-3.5 py-2.5 rounded-xl bg-slate-900 border border-slate-700 text-white font-mono text-xs focus:outline-none focus:border-teal-500"
            />
          </div>

          {savedSuccess && (
            <div className="p-3 bg-emerald-500/10 border border-emerald-500/30 rounded-xl text-xs text-emerald-300 flex items-center gap-2">
              <CheckCircle className="w-4 h-4 text-emerald-400" />
              Credentials saved! Reloading workspace...
            </div>
          )}

          <div className="flex items-center justify-between pt-2">
            {isSupabaseConfigured() && (
              <button
                type="button"
                onClick={handleClear}
                className="text-xs text-rose-400 hover:text-rose-300 font-semibold"
              >
                Disconnect & Reset to Local
              </button>
            )}

            <button
              type="submit"
              className="px-5 py-2.5 rounded-xl bg-teal-500 hover:bg-teal-600 text-white font-semibold text-xs shadow-lg shadow-teal-500/20 ml-auto"
            >
              Save & Connect
            </button>
          </div>
        </form>
      </div>

      {/* Schema Instructions */}
      <div className="bg-[#0F172A] border border-slate-800 rounded-2xl p-6 space-y-4">
        <h4 className="text-sm font-bold text-white uppercase tracking-wider flex items-center gap-2">
          <Key className="w-4 h-4 text-amber-400" />
          Setup Database Tables in 1-Click
        </h4>
        <p className="text-xs text-slate-400">
          We have generated the full SQL schema at <code className="text-teal-300 bg-slate-900 px-1 py-0.5 rounded font-mono">supabase_schema.sql</code>. Copy the SQL script and paste it into the <b>SQL Editor</b> in your Supabase dashboard to create all 10 tables automatically.
        </p>

        <div className="pt-3 border-t border-slate-800/80">
          <h5 className="text-xs font-bold text-slate-200 mb-1">Uncap Unit Number Constraint (Support 6+ Units)</h5>
          <p className="text-xs text-slate-400 mb-2">
            If your Kerala PSC course requires more than 5 syllabus units, run this SQL statement in your Supabase SQL editor:
          </p>
          <div className="p-3 bg-slate-950 border border-slate-800 rounded-xl flex flex-col sm:flex-row sm:items-center justify-between gap-2 font-mono text-xs text-teal-300">
            <span className="truncate">ALTER TABLE modules DROP CONSTRAINT IF EXISTS modules_unit_number_check; ALTER TABLE modules ADD CONSTRAINT modules_unit_number_check CHECK (unit_number &gt;= 1);</span>
            <button
              onClick={() => {
                navigator.clipboard.writeText('ALTER TABLE modules DROP CONSTRAINT IF EXISTS modules_unit_number_check; ALTER TABLE modules ADD CONSTRAINT modules_unit_number_check CHECK (unit_number >= 1);');
                setCopied(true);
                setTimeout(() => setCopied(false), 2000);
              }}
              className="px-3 py-1.5 rounded-lg bg-teal-500/20 hover:bg-teal-500/30 text-teal-300 text-xs font-semibold flex items-center gap-1.5 shrink-0"
            >
              <Copy className="w-3.5 h-3.5" />
              <span>{copied ? 'Copied SQL!' : 'Copy SQL'}</span>
            </button>
          </div>
        </div>
      </div>

      {/* Data Backup Card */}
      <div className="bg-[#0F172A] border border-slate-800 rounded-2xl p-6 flex items-center justify-between">
        <div>
          <h4 className="text-sm font-bold text-white">Full Database JSON Export</h4>
          <p className="text-xs text-slate-400 mt-0.5">
            Download an offline backup of all batches, classes, students, and questions.
          </p>
        </div>
        <button
          onClick={handleExportData}
          className="px-4 py-2 rounded-xl bg-slate-800 hover:bg-slate-700 text-slate-200 border border-slate-700 text-xs font-semibold flex items-center gap-1.5 transition-all"
        >
          <Download className="w-4 h-4 text-teal-400" />
          <span>Export JSON</span>
        </button>
      </div>
    </div>
  );
}
