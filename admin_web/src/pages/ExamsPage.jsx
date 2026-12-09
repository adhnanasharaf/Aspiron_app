import React, { useState, useEffect } from 'react';
import { Award, Plus, Trash2, HelpCircle } from 'lucide-react';
import { DataService } from '../services/dataService';

export default function ExamsPage({ batches }) {
  const [quizzes, setQuizzes] = useState([]);
  const [showModal, setShowModal] = useState(false);

  // Batch Filter
  const [selectedBatchFilter, setSelectedBatchFilter] = useState('all');

  const [form, setForm] = useState({
    title: '',
    description: '',
    batchId: batches[0]?.id || '',
    testNumber: 1,
    durationMinutes: 75,
    totalMarks: 100,
    positiveMark: 1.0,
    negativeMark: 0.33,
    passPercentage: 40,
    isPublished: false
  });

  const refreshList = async () => {
    const list = await DataService.getQuizzes();
    setQuizzes(list);
  };

  useEffect(() => {
    refreshList();
  }, []);

  const getNextTestNumber = (batchId, quizList = quizzes) => {
    const batchQuizzes = quizList.filter(q => q.batchId === batchId);
    if (batchQuizzes.length === 0) return 1;
    const maxNum = batchQuizzes.reduce((max, q) => {
      const n = q.testNumber || 0;
      return n > max ? n : max;
    }, 0);
    return Math.max(maxNum, batchQuizzes.length) + 1;
  };

  const handleOpenCreateModal = () => {
    const defaultBatchId =
      selectedBatchFilter !== 'all' ? selectedBatchFilter : (batches[0]?.id || '');
    const nextNum = getNextTestNumber(defaultBatchId);
    setForm({
      title: '',
      description: '',
      batchId: defaultBatchId,
      testNumber: nextNum,
      durationMinutes: 75,
      totalMarks: 100,
      positiveMark: 1.0,
      negativeMark: 0.33,
      passPercentage: 40,
      isPublished: false
    });
    setShowModal(true);
  };

  const handleBatchChangeInModal = (newBatchId) => {
    const nextNum = getNextTestNumber(newBatchId);
    setForm(prev => ({
      ...prev,
      batchId: newBatchId,
      testNumber: nextNum
    }));
  };

  const handleTogglePublish = async (quizId) => {
    await DataService.toggleQuizPublish(quizId);
    refreshList();
  };

  const handleDeleteQuiz = async (quiz) => {
    if (confirm(`Delete "${quiz.title}"? This will also remove its linked attempts.`)) {
      await DataService.deleteQuiz(quiz.id);
      refreshList();
    }
  };

  const handleSaveQuiz = async (e) => {
    e.preventDefault();
    if (!form.title) return;
    const targetBatchId = form.batchId || batches[0]?.id;
    await DataService.saveQuiz({
      ...form,
      batchId: targetBatchId,
      testNumber: parseInt(form.testNumber, 10) || getNextTestNumber(targetBatchId),
      durationMinutes: parseInt(form.durationMinutes, 10) || 75
    });
    setShowModal(false);
    refreshList();
  };

  const filteredQuizzes = selectedBatchFilter === 'all'
    ? quizzes
    : quizzes.filter(q => q.batchId === selectedBatchFilter);

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 bg-slate-900/60 p-6 rounded-2xl border border-slate-800">
        <div>
          <h3 className="text-xl font-bold text-white flex items-center gap-2">
            <Award className="w-5 h-5 text-teal-400" />
            Kerala PSC Mock Exams & Test Series (Live Supabase)
          </h3>
          <p className="text-sm text-slate-400 mt-1">
            Create batch-wise tests with auto-assigned Test Numbers and +1.0 / -0.33 marking.
          </p>
        </div>

        <button
          onClick={handleOpenCreateModal}
          className="px-4 py-2.5 rounded-xl bg-gradient-to-r from-teal-500 to-emerald-600 hover:from-teal-600 hover:to-emerald-700 text-white font-semibold text-sm shadow-lg shadow-teal-500/20 flex items-center gap-2 transition-all self-start sm:self-auto"
        >
          <Plus className="w-4 h-4" />
          <span>Create Mock Test</span>
        </button>
      </div>

      {/* Batch Filter Tabs for Mock Exams */}
      <div className="flex gap-2 overflow-x-auto pb-1">
        <button
          onClick={() => setSelectedBatchFilter('all')}
          className={`px-4 py-2 rounded-xl text-xs font-semibold shrink-0 transition-all ${
            selectedBatchFilter === 'all'
              ? 'bg-teal-500 text-white shadow-md shadow-teal-500/20'
              : 'bg-[#0F172A] border border-slate-800 text-slate-400 hover:text-white'
          }`}
        >
          All Batches ({quizzes.length})
        </button>
        {batches.map((b) => {
          const count = quizzes.filter(q => q.batchId === b.id).length;
          return (
            <button
              key={b.id}
              onClick={() => setSelectedBatchFilter(b.id)}
              className={`px-4 py-2 rounded-xl text-xs font-semibold shrink-0 transition-all ${
                selectedBatchFilter === b.id
                  ? 'bg-teal-500 text-white shadow-md shadow-teal-500/20'
                  : 'bg-[#0F172A] border border-slate-800 text-slate-400 hover:text-white'
              }`}
            >
              {b.code} ({count})
            </button>
          );
        })}
      </div>

      {/* Quizzes List */}
      {filteredQuizzes.length === 0 ? (
        <div className="bg-[#0F172A] border border-slate-800 rounded-2xl p-10 text-center">
          <Award className="w-10 h-10 text-slate-700 mx-auto mb-2" />
          <p className="text-sm text-slate-400">No mock tests created for this batch yet.</p>
        </div>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
          {filteredQuizzes.map((quiz) => {
            const batch = batches.find(b => b.id === quiz.batchId);
            return (
              <div
                key={quiz.id}
                className="bg-[#0F172A] border border-slate-800 rounded-2xl p-6 hover:border-slate-700 transition-all flex flex-col justify-between"
              >
                <div>
                  <div className="flex items-start justify-between gap-3 mb-3">
                    <div className="flex items-center gap-2 flex-wrap">
                      <span className="px-2.5 py-1 rounded-md text-xs font-mono font-bold bg-teal-500/10 text-teal-300 border border-teal-500/30">
                        {batch?.code || quiz.batchCode || 'ALL-BATCHES'}
                      </span>
                      {quiz.testNumber && (
                        <span className="px-2.5 py-1 rounded-md text-xs font-mono font-bold bg-amber-500/15 text-amber-300 border border-amber-500/30">
                          Test #{quiz.testNumber}
                        </span>
                      )}
                    </div>
                    <span className={`inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full text-xs font-semibold ${
                      quiz.isPublished
                        ? 'bg-emerald-500/10 text-emerald-400 border border-emerald-500/20'
                        : 'bg-slate-800 text-slate-400'
                    }`}>
                      {quiz.isPublished ? 'Live on Mobile App' : 'Draft / Unpublished'}
                    </span>
                  </div>

                  <h4 className="text-lg font-bold text-white mb-2">
                    {quiz.cleanTitle || quiz.title}
                  </h4>
                  <p className="text-xs text-slate-400 mb-4">{quiz.description}</p>
                </div>

                <div className="pt-4 border-t border-slate-800/80 space-y-3">
                  <div className="grid grid-cols-4 gap-2 text-center text-xs">
                    <div className="bg-slate-900/60 p-2 rounded-xl border border-slate-800">
                      <span className="text-[10px] text-slate-500 uppercase block font-semibold">Duration</span>
                      <span className="font-bold text-white">{quiz.durationMinutes}m</span>
                    </div>
                    <div className="bg-slate-900/60 p-2 rounded-xl border border-slate-800">
                      <span className="text-[10px] text-slate-500 uppercase block font-semibold">Questions</span>
                      <span className="font-bold text-sky-400 flex items-center justify-center gap-1">
                        <HelpCircle className="w-3 h-3" />
                        {quiz.questionCount ?? 0}
                      </span>
                    </div>
                    <div className="bg-slate-900/60 p-2 rounded-xl border border-slate-800">
                      <span className="text-[10px] text-slate-500 uppercase block font-semibold">Marking</span>
                      <span className="font-bold text-teal-400">+{quiz.positiveMark}/-{quiz.negativeMark}</span>
                    </div>
                    <div className="bg-slate-900/60 p-2 rounded-xl border border-slate-800">
                      <span className="text-[10px] text-slate-500 uppercase block font-semibold">Pass %</span>
                      <span className="font-bold text-white">{quiz.passPercentage}%</span>
                    </div>
                  </div>

                  <div className="flex items-center justify-between pt-2 gap-2">
                    <button
                      onClick={() => handleDeleteQuiz(quiz)}
                      className="px-3 py-1.5 rounded-lg bg-rose-500/10 hover:bg-rose-500/20 text-rose-400 border border-rose-500/20 text-xs font-semibold flex items-center gap-1.5 transition-all"
                      title="Delete Mock Test"
                    >
                      <Trash2 className="w-3.5 h-3.5" />
                      <span>Delete</span>
                    </button>
                    <button
                      onClick={() => handleTogglePublish(quiz.id)}
                      className={`px-3.5 py-1.5 rounded-lg text-xs font-semibold transition-all ${
                        quiz.isPublished
                          ? 'bg-amber-500/10 hover:bg-amber-500/20 text-amber-300 border border-amber-500/20'
                          : 'bg-emerald-500 hover:bg-emerald-600 text-white shadow-lg shadow-emerald-500/20'
                      }`}
                    >
                      {quiz.isPublished ? 'Unpublish' : 'Publish to App'}
                    </button>
                  </div>
                </div>
              </div>
            );
          })}
        </div>
      )}

      {/* Create Modal */}
      {showModal && (
        <div className="fixed inset-0 z-50 bg-black/70 backdrop-blur-sm flex items-center justify-center p-4">
          <div className="bg-[#0F172A] border border-slate-800 rounded-2xl w-full max-w-lg p-6 shadow-2xl">
            <h4 className="text-lg font-bold text-white mb-4">Create Kerala PSC Mock Test</h4>
            <form onSubmit={handleSaveQuiz} className="space-y-4">
              <div className="grid grid-cols-3 gap-3">
                <div className="col-span-2">
                  <label className="block text-xs font-semibold text-slate-300 mb-1">Assign to Batch</label>
                  <select
                    value={form.batchId}
                    onChange={(e) => handleBatchChangeInModal(e.target.value)}
                    className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-sm focus:outline-none focus:border-teal-500"
                  >
                    {batches.map(b => (
                      <option key={b.id} value={b.id}>{b.name} ({b.code})</option>
                    ))}
                  </select>
                </div>

                <div>
                  <label className="block text-xs font-semibold text-slate-300 mb-1">
                    Test Number <span className="text-teal-400">(Auto)</span>
                  </label>
                  <input
                    type="number"
                    min="1"
                    required
                    value={form.testNumber}
                    onChange={(e) => setForm({ ...form, testNumber: e.target.value })}
                    className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-teal-500/40 text-amber-300 font-mono font-bold text-sm focus:outline-none focus:border-teal-500"
                  />
                </div>
              </div>

              <div>
                <label className="block text-xs font-semibold text-slate-300 mb-1">Exam Title</label>
                <input
                  type="text"
                  required
                  placeholder="e.g. Health Inspector Grand Mock Test"
                  value={form.title}
                  onChange={(e) => setForm({ ...form, title: e.target.value })}
                  className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-sm focus:outline-none focus:border-teal-500"
                />
                <p className="text-[11px] text-slate-400 mt-1">
                  Will be saved as: <span className="text-teal-300 font-mono">Test #{form.testNumber}: {form.title || 'Mock Exam'}</span>
                </p>
              </div>

              <div>
                <label className="block text-xs font-semibold text-slate-300 mb-1">Description / Syllabus Scope</label>
                <textarea
                  rows="2"
                  placeholder="Covers Unit 1 to 5 with full negative marking..."
                  value={form.description}
                  onChange={(e) => setForm({ ...form, description: e.target.value })}
                  className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-xs focus:outline-none focus:border-teal-500 resize-none"
                />
              </div>

              <div className="grid grid-cols-3 gap-3">
                <div>
                  <label className="block text-xs font-semibold text-slate-300 mb-1">Duration (Mins)</label>
                  <input
                    type="number"
                    required
                    value={form.durationMinutes}
                    onChange={(e) => setForm({ ...form, durationMinutes: e.target.value })}
                    className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-sm focus:outline-none focus:border-teal-500"
                  />
                </div>
                <div>
                  <label className="block text-xs font-semibold text-slate-300 mb-1">Positive Mark</label>
                  <input
                    type="number"
                    step="0.1"
                    value={form.positiveMark}
                    onChange={(e) => setForm({ ...form, positiveMark: parseFloat(e.target.value) })}
                    className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-sm focus:outline-none focus:border-teal-500"
                  />
                </div>
                <div>
                  <label className="block text-xs font-semibold text-slate-300 mb-1">Negative Mark</label>
                  <input
                    type="number"
                    step="0.01"
                    value={form.negativeMark}
                    onChange={(e) => setForm({ ...form, negativeMark: parseFloat(e.target.value) })}
                    className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-sm focus:outline-none focus:border-teal-500"
                  />
                </div>
              </div>

              <div className="flex items-center justify-end gap-3 pt-4 border-t border-slate-800">
                <button
                  type="button"
                  onClick={() => setShowModal(false)}
                  className="px-4 py-2 rounded-lg bg-slate-800 hover:bg-slate-700 text-slate-300 text-sm font-medium"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  className="px-4 py-2 rounded-lg bg-teal-500 hover:bg-teal-600 text-white text-sm font-semibold shadow-lg shadow-teal-500/20"
                >
                  Create Mock Test
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
