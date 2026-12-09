import React, { useState, useEffect } from 'react';
import { BarChart3, RefreshCw, ShieldAlert, Search, Award, Users, CheckCircle2 } from 'lucide-react';
import { DataService } from '../services/dataService';

export default function ResultsPage({ batches = [] }) {
  const [attempts, setAttempts] = useState([]);
  const [quizzes, setQuizzes] = useState([]);
  const [isLoading, setIsLoading] = useState(true);
  const [resultBatchFilter, setResultBatchFilter] = useState('all');
  const [resultTestFilter, setResultTestFilter] = useState('all');
  const [searchQuery, setSearchQuery] = useState('');

  const refreshResults = async () => {
    setIsLoading(true);
    try {
      const [attemptList, quizList] = await Promise.all([
        DataService.getQuizAttempts(),
        DataService.getQuizzes(),
      ]);
      setAttempts(attemptList);
      setQuizzes(quizList);
    } finally {
      setIsLoading(false);
    }
  };

  useEffect(() => {
    refreshResults();
  }, []);

  const availableTestNumbers = Array.from(
    new Set([
      ...quizzes
        .filter(q => resultBatchFilter === 'all' || q.batchId === resultBatchFilter)
        .map(q => q.testNumber)
        .filter(Boolean),
      ...attempts
        .filter(a => resultBatchFilter === 'all' || a.batchId === resultBatchFilter)
        .map(a => a.testNumber)
        .filter(Boolean),
    ])
  ).sort((a, b) => a - b);

  const filteredAttempts = attempts.filter(a => {
    const matchesBatch = resultBatchFilter === 'all' || a.batchId === resultBatchFilter;
    const matchesTest =
      resultTestFilter === 'all' || String(a.testNumber) === String(resultTestFilter);
    const q = searchQuery.trim().toLowerCase();
    const matchesSearch =
      !q ||
      a.studentName.toLowerCase().includes(q) ||
      a.studentPhone.includes(q) ||
      (a.rollNumber && a.rollNumber.toLowerCase().includes(q));
    return matchesBatch && matchesTest && matchesSearch;
  });

  const avgScore = filteredAttempts.length > 0
    ? (filteredAttempts.reduce((sum, a) => sum + a.score, 0) / filteredAttempts.length).toFixed(2)
    : '0.00';
  const topScore = filteredAttempts.length > 0
    ? Math.max(...filteredAttempts.map(a => a.score)).toFixed(2)
    : '0.00';
  const totalWarnings = filteredAttempts.reduce((sum, a) => sum + (a.cheatingViolationsCount || 0), 0);

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 bg-slate-900/60 p-6 rounded-2xl border border-slate-800">
        <div>
          <h3 className="text-xl font-bold text-white flex items-center gap-2">
            <BarChart3 className="w-5 h-5 text-teal-400" />
            Mock Test Results &amp; Rank Ledger (Live Supabase)
          </h3>
          <p className="text-sm text-slate-400 mt-1">
            Batch-wise and Test-Number-wise student scores synced from the mobile app.
          </p>
        </div>

        <button
          onClick={refreshResults}
          className="px-4 py-2.5 rounded-xl bg-slate-800 hover:bg-slate-700 text-slate-200 border border-slate-700 font-semibold text-sm flex items-center gap-2 transition-all self-start sm:self-auto"
        >
          <RefreshCw className={`w-4 h-4 text-teal-400 ${isLoading ? 'animate-spin' : ''}`} />
          <span>Sync Results</span>
        </button>
      </div>

      {/* Summary KPIs */}
      <div className="grid grid-cols-2 sm:grid-cols-4 gap-4">
        <div className="bg-[#0F172A] border border-slate-800 rounded-2xl p-4">
          <div className="text-[11px] text-slate-400 uppercase font-semibold flex items-center gap-1.5">
            <Users className="w-3.5 h-3.5 text-teal-400" />
            Submissions
          </div>
          <div className="text-2xl font-extrabold text-white mt-1 font-mono">
            {filteredAttempts.length}
          </div>
        </div>
        <div className="bg-[#0F172A] border border-slate-800 rounded-2xl p-4">
          <div className="text-[11px] text-slate-400 uppercase font-semibold flex items-center gap-1.5">
            <CheckCircle2 className="w-3.5 h-3.5 text-emerald-400" />
            Average Score
          </div>
          <div className="text-2xl font-extrabold text-emerald-400 mt-1 font-mono">
            {avgScore}
          </div>
        </div>
        <div className="bg-[#0F172A] border border-slate-800 rounded-2xl p-4">
          <div className="text-[11px] text-slate-400 uppercase font-semibold flex items-center gap-1.5">
            <Award className="w-3.5 h-3.5 text-amber-400" />
            Highest Score
          </div>
          <div className="text-2xl font-extrabold text-amber-300 mt-1 font-mono">
            {topScore}
          </div>
        </div>
        <div className="bg-[#0F172A] border border-slate-800 rounded-2xl p-4">
          <div className="text-[11px] text-slate-400 uppercase font-semibold flex items-center gap-1.5">
            <ShieldAlert className="w-3.5 h-3.5 text-rose-400" />
            Proctoring Flags
          </div>
          <div className="text-2xl font-extrabold text-rose-400 mt-1 font-mono">
            {totalWarnings}
          </div>
        </div>
      </div>

      {/* Filters */}
      <div className="flex flex-col sm:flex-row gap-3 items-stretch sm:items-center justify-between bg-[#0F172A] p-4 rounded-xl border border-slate-800">
        <div className="relative w-full sm:w-72">
          <Search className="w-4 h-4 text-slate-500 absolute left-3 top-2.5" />
          <input
            type="text"
            placeholder="Search student, phone, or roll no..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            className="w-full pl-9 pr-3 py-1.5 rounded-lg bg-slate-900 border border-slate-700 text-xs text-white focus:outline-none focus:border-teal-500"
          />
        </div>

        <div className="flex flex-wrap items-center gap-2">
          <select
            value={resultBatchFilter}
            onChange={(e) => {
              setResultBatchFilter(e.target.value);
              setResultTestFilter('all');
            }}
            className="px-3 py-1.5 rounded-lg bg-slate-900 border border-slate-700 text-xs text-white focus:outline-none focus:border-teal-500"
          >
            <option value="all">All Batches</option>
            {batches.map(b => (
              <option key={b.id} value={b.id}>{b.code} — {b.name}</option>
            ))}
          </select>

          <select
            value={resultTestFilter}
            onChange={(e) => setResultTestFilter(e.target.value)}
            className="px-3 py-1.5 rounded-lg bg-slate-900 border border-slate-700 text-xs text-white focus:outline-none focus:border-teal-500"
          >
            <option value="all">All Test Numbers</option>
            {availableTestNumbers.map(num => (
              <option key={num} value={num}>Test #{num}</option>
            ))}
          </select>
        </div>
      </div>

      {/* Results Table */}
      <div className="bg-[#0F172A] border border-slate-800 rounded-2xl overflow-hidden">
        {filteredAttempts.length === 0 ? (
          <div className="p-12 text-center text-xs text-slate-400">
            No student mock test submissions found for the selected batch / test number.
          </div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs">
              <thead className="bg-slate-900/70 text-slate-400 uppercase text-[10px] tracking-wider">
                <tr>
                  <th className="px-6 py-3">Student</th>
                  <th className="px-4 py-3">Batch</th>
                  <th className="px-4 py-3">Test #</th>
                  <th className="px-4 py-3">Exam</th>
                  <th className="px-4 py-3 text-center">Score</th>
                  <th className="px-4 py-3 text-center">Breakdown (C / W / S)</th>
                  <th className="px-4 py-3 text-center">Time</th>
                  <th className="px-4 py-3 text-center">Warnings</th>
                  <th className="px-6 py-3 text-right">Submitted</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-800/80">
                {filteredAttempts.map((a) => {
                  const mins = Math.floor(a.timeTakenSeconds / 60);
                  const secs = a.timeTakenSeconds % 60;
                  return (
                    <tr key={a.id} className="hover:bg-slate-900/40">
                      <td className="px-6 py-3.5">
                        <div className="font-semibold text-white">{a.studentName}</div>
                        <div className="text-[11px] text-slate-400 font-mono">
                          {a.rollNumber} • {a.studentPhone}
                        </div>
                      </td>
                      <td className="px-4 py-3.5">
                        <span className="px-2 py-0.5 rounded bg-teal-500/10 text-teal-300 font-mono font-semibold text-[11px]">
                          {a.batchCode}
                        </span>
                      </td>
                      <td className="px-4 py-3.5">
                        {a.testNumber ? (
                          <span className="px-2 py-0.5 rounded bg-amber-500/15 text-amber-300 font-mono font-bold text-[11px]">
                            Test #{a.testNumber}
                          </span>
                        ) : (
                          <span className="text-slate-500 font-mono">—</span>
                        )}
                      </td>
                      <td className="px-4 py-3.5 text-slate-300 max-w-[220px] truncate">
                        {a.quizTitle}
                      </td>
                      <td className="px-4 py-3.5 text-center">
                        <span className="px-2.5 py-1 rounded-md bg-emerald-500/15 text-emerald-300 font-mono font-bold">
                          {a.score.toFixed(2)}
                        </span>
                      </td>
                      <td className="px-4 py-3.5 text-center font-mono">
                        <span className="text-emerald-400 font-semibold">{a.correctCount}</span>
                        <span className="text-slate-600 mx-1">/</span>
                        <span className="text-rose-400 font-semibold">{a.incorrectCount}</span>
                        <span className="text-slate-600 mx-1">/</span>
                        <span className="text-slate-400">{a.skippedCount}</span>
                      </td>
                      <td className="px-4 py-3.5 text-center font-mono text-slate-300">
                        {mins}m {String(secs).padStart(2, '0')}s
                      </td>
                      <td className="px-4 py-3.5 text-center">
                        {a.cheatingViolationsCount > 0 ? (
                          <span className="inline-flex items-center gap-1 px-2 py-0.5 rounded bg-rose-500/15 text-rose-300 font-semibold">
                            <ShieldAlert className="w-3 h-3" />
                            {a.cheatingViolationsCount}
                          </span>
                        ) : (
                          <span className="text-slate-500">0</span>
                        )}
                      </td>
                      <td className="px-6 py-3.5 text-right text-slate-400 font-mono text-[11px]">
                        {a.submittedAt ? new Date(a.submittedAt).toLocaleString() : '-'}
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  );
}
