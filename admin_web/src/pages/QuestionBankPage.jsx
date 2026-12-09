import React, { useState, useEffect } from 'react';
import { HelpCircle, Plus, Trash2, Edit3, CheckCircle2 } from 'lucide-react';
import { DataService } from '../services/dataService';

export default function QuestionBankPage({ batches = [] }) {
  const [questions, setQuestions] = useState([]);
  const [quizzes, setQuizzes] = useState([]);
  const [selectedUnit, setSelectedUnit] = useState('all');
  const [filterBatchId, setFilterBatchId] = useState('all');
  const [filterQuizId, setFilterQuizId] = useState('all');
  const [showModal, setShowModal] = useState(false);
  const [editingQuestion, setEditingQuestion] = useState(null);

  const [form, setForm] = useState({
    unitNumber: 1,
    topic: '',
    questionEn: '',
    questionMl: '',
    options: [
      { en: '', ml: '' },
      { en: '', ml: '' },
      { en: '', ml: '' },
      { en: '', ml: '' }
    ],
    correctOptionIndex: 0,
    explanationEn: '',
    explanationMl: '',
    difficulty: 'medium',
    batchId: '',
    quizId: ''
  });

  const refreshList = async () => {
    const [list, quizList] = await Promise.all([
      DataService.getQuestions(),
      DataService.getQuizzes(),
    ]);
    setQuestions(list);
    setQuizzes(quizList);
  };

  useEffect(() => {
    refreshList();
  }, []);

  const handleOpenModal = (q = null) => {
    if (q) {
      const linkedQuizId = q.quizIds?.[0] || '';
      const linkedQuiz = quizzes.find(qz => qz.id === linkedQuizId);
      setEditingQuestion(q);
      setForm({
        ...q,
        batchId: linkedQuiz?.batchId || (filterBatchId !== 'all' ? filterBatchId : (batches[0]?.id || '')),
        quizId: linkedQuizId
      });
    } else {
      const defaultBatchId = filterBatchId !== 'all' ? filterBatchId : (batches[0]?.id || '');
      const defaultQuizId = filterQuizId !== 'all' ? filterQuizId : '';
      setEditingQuestion(null);
      setForm({
        unitNumber: 1,
        topic: '',
        questionEn: '',
        questionMl: '',
        options: [
          { en: '', ml: '' },
          { en: '', ml: '' },
          { en: '', ml: '' },
          { en: '', ml: '' }
        ],
        correctOptionIndex: 0,
        explanationEn: '',
        explanationMl: '',
        difficulty: 'medium',
        batchId: defaultBatchId,
        quizId: defaultQuizId
      });
    }
    setShowModal(true);
  };

  const handleOptionChange = (idx, lang, val) => {
    const updatedOptions = [...form.options];
    updatedOptions[idx] = { ...updatedOptions[idx], [lang]: val };
    setForm({ ...form, options: updatedOptions });
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!form.questionEn || !form.options[0].en) return;
    await DataService.saveQuestion({
      ...(editingQuestion ? { id: editingQuestion.id } : {}),
      ...form,
      unitNumber: parseInt(form.unitNumber),
      correctOptionIndex: parseInt(form.correctOptionIndex)
    });
    setShowModal(false);
    refreshList();
  };

  const handleDelete = async (id) => {
    if (confirm('Delete this question from Supabase?')) {
      await DataService.deleteQuestion(id);
      refreshList();
    }
  };

  const filterQuizzes = filterBatchId === 'all'
    ? quizzes
    : quizzes.filter(qz => qz.batchId === filterBatchId);

  const modalQuizzes = (form.batchId
    ? quizzes.filter(qz => qz.batchId === form.batchId)
    : quizzes
  ).filter(qz => {
    if (editingQuestion && qz.id === form.quizId) return true;
    return (qz.questionCount ?? 0) === 0;
  });

  const filteredQuestions = questions.filter(q => {
    const matchesUnit = selectedUnit === 'all' || q.unitNumber === parseInt(selectedUnit, 10);
    const matchesQuiz = filterQuizId === 'all' || (q.quizIds || []).includes(filterQuizId);
    const matchesBatch =
      filterBatchId === 'all' ||
      filterQuizId !== 'all' ||
      (q.quizIds || []).some(qid => {
        const qz = quizzes.find(item => item.id === qid);
        return qz && qz.batchId === filterBatchId;
      });
    return matchesUnit && matchesQuiz && matchesBatch;
  });

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 bg-slate-900/60 p-6 rounded-2xl border border-slate-800">
        <div>
          <h3 className="text-xl font-bold text-white flex items-center gap-2">
            <HelpCircle className="w-5 h-5 text-teal-400" />
            Kerala PSC Bilingual Question Bank Studio (Live Supabase)
          </h3>
          <p className="text-sm text-slate-400 mt-1">
            Author and maintain questions in English & Malayalam Unicode.
          </p>
        </div>

        <button
          onClick={() => handleOpenModal()}
          className="px-4 py-2.5 rounded-xl bg-gradient-to-r from-teal-500 to-emerald-600 hover:from-teal-600 hover:to-emerald-700 text-white font-semibold text-sm shadow-lg shadow-teal-500/20 flex items-center gap-2 transition-all self-start sm:self-auto"
        >
          <Plus className="w-4 h-4" />
          <span>New Question</span>
        </button>
      </div>

      {/* Batch & Mock Test Filter Bar */}
      <div className="flex flex-col sm:flex-row gap-3 items-start sm:items-center justify-between bg-[#0F172A] p-4 rounded-xl border border-slate-800">
        <div className="text-xs text-slate-300 font-semibold">
          Filter by Mock Test (Batch &amp; Test Number):
        </div>
        <div className="flex flex-wrap items-center gap-2">
          <select
            value={filterBatchId}
            onChange={(e) => {
              setFilterBatchId(e.target.value);
              setFilterQuizId('all');
            }}
            className="px-3 py-1.5 rounded-lg bg-slate-900 border border-slate-700 text-xs text-white focus:outline-none focus:border-teal-500"
          >
            <option value="all">All Batches</option>
            {batches.map(b => (
              <option key={b.id} value={b.id}>{b.code} — {b.name}</option>
            ))}
          </select>

          <select
            value={filterQuizId}
            onChange={(e) => setFilterQuizId(e.target.value)}
            className="px-3 py-1.5 rounded-lg bg-slate-900 border border-slate-700 text-xs text-white focus:outline-none focus:border-teal-500"
          >
            <option value="all">All Mock Tests</option>
            {filterQuizzes.map(qz => (
              <option key={qz.id} value={qz.id}>
                {qz.batchCode || 'BATCH'} • {qz.title}
              </option>
            ))}
          </select>
        </div>
      </div>

      {/* Unit Filter Tabs */}
      <div className="flex gap-2 overflow-x-auto pb-2">
        <button
          onClick={() => setSelectedUnit('all')}
          className={`px-4 py-2 rounded-xl text-xs font-semibold shrink-0 transition-all ${
            selectedUnit === 'all'
              ? 'bg-teal-500 text-white shadow-md shadow-teal-500/20'
              : 'bg-[#0F172A] border border-slate-800 text-slate-400 hover:text-white'
          }`}
        >
          All Units ({questions.length})
        </button>
        {[1, 2, 3, 4, 5].map((u) => {
          const count = questions.filter(q => q.unitNumber === u).length;
          return (
            <button
              key={u}
              onClick={() => setSelectedUnit(String(u))}
              className={`px-4 py-2 rounded-xl text-xs font-semibold shrink-0 transition-all ${
                selectedUnit === String(u)
                  ? 'bg-teal-500 text-white shadow-md shadow-teal-500/20'
                  : 'bg-[#0F172A] border border-slate-800 text-slate-400 hover:text-white'
              }`}
            >
              Unit {u} ({count})
            </button>
          );
        })}
      </div>

      {/* Questions List */}
      <div className="space-y-4">
        {filteredQuestions.length === 0 ? (
          <div className="bg-[#0F172A] border border-slate-800 rounded-2xl p-12 text-center">
            <HelpCircle className="w-12 h-12 text-slate-700 mx-auto mb-3" />
            <p className="text-sm text-slate-400">No questions found in this syllabus unit.</p>
          </div>
        ) : (
          filteredQuestions.map((q, idx) => (
            <div 
              key={q.id}
              className="bg-[#0F172A] border border-slate-800 rounded-2xl p-6 hover:border-slate-700 transition-all space-y-4"
            >
              <div className="flex items-start justify-between gap-4">
                <div className="flex items-center gap-2">
                  <span className="w-7 h-7 rounded-lg bg-teal-500/20 text-teal-300 font-bold text-xs flex items-center justify-center border border-teal-500/30">
                    Q{idx + 1}
                  </span>
                  <span className="px-2.5 py-0.5 rounded text-[11px] font-bold uppercase bg-slate-800 text-slate-400 border border-slate-700">
                    Unit {q.unitNumber} • {q.topic || 'General'}
                  </span>
                  {(q.quizIds || []).map(qid => {
                    const linkedQuiz = quizzes.find(qz => qz.id === qid);
                    if (!linkedQuiz) return null;
                    return (
                      <span
                        key={qid}
                        className="px-2.5 py-0.5 rounded text-[11px] font-mono font-bold bg-amber-500/15 text-amber-300 border border-amber-500/30"
                      >
                        {linkedQuiz.batchCode || 'BATCH'} • {linkedQuiz.testNumber ? `Test #${linkedQuiz.testNumber}` : linkedQuiz.title}
                      </span>
                    );
                  })}
                  <span className={`text-[10px] px-2 py-0.5 rounded-full uppercase font-bold ${
                    q.difficulty === 'easy' ? 'bg-emerald-500/10 text-emerald-400' :
                    q.difficulty === 'hard' ? 'bg-rose-500/10 text-rose-400' : 'bg-amber-500/10 text-amber-400'
                  }`}>
                    {q.difficulty}
                  </span>
                </div>

                <div className="flex items-center gap-2">
                  <button
                    onClick={() => handleOpenModal(q)}
                    className="p-1.5 rounded-lg bg-slate-800 hover:bg-slate-700 text-slate-300 text-xs flex items-center gap-1"
                  >
                    <Edit3 className="w-3.5 h-3.5" />
                    <span>Edit</span>
                  </button>
                  <button
                    onClick={() => handleDelete(q.id)}
                    className="p-1.5 rounded-lg bg-rose-500/10 hover:bg-rose-500/20 text-rose-400 text-xs flex items-center gap-1"
                  >
                    <Trash2 className="w-3.5 h-3.5" />
                    <span>Delete</span>
                  </button>
                </div>
              </div>

              {/* Bilingual Question Text */}
              <div className="space-y-1.5 bg-slate-900/50 p-4 rounded-xl border border-slate-800/80">
                <p className="text-sm font-semibold text-white leading-relaxed">
                  {q.questionEn}
                </p>
                {q.questionMl && (
                  <p className="text-xs text-teal-300/90 font-['Noto_Sans_Malayalam'] leading-relaxed pt-1 border-t border-slate-800/60">
                    {q.questionMl}
                  </p>
                )}
              </div>

              {/* 4 Options Grid */}
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                {(q.options || []).map((opt, optIdx) => {
                  const isCorrect = q.correctOptionIndex === optIdx;
                  return (
                    <div 
                      key={optIdx}
                      className={`p-3 rounded-xl border text-xs flex items-start gap-2.5 transition-all ${
                        isCorrect 
                          ? 'bg-emerald-500/10 border-emerald-500/40 text-emerald-300 font-semibold' 
                          : 'bg-slate-900/40 border-slate-800 text-slate-300'
                      }`}
                    >
                      <span className={`w-5 h-5 rounded-full flex items-center justify-center text-[10px] font-bold shrink-0 ${
                        isCorrect ? 'bg-emerald-500 text-slate-900' : 'bg-slate-800 text-slate-400'
                      }`}>
                        {String.fromCharCode(65 + optIdx)}
                      </span>
                      <div className="space-y-0.5">
                        <div>{opt.en}</div>
                        {opt.ml && (
                          <div className="text-[11px] font-['Noto_Sans_Malayalam'] opacity-80">{opt.ml}</div>
                        )}
                      </div>
                      {isCorrect && <CheckCircle2 className="w-4 h-4 text-emerald-400 ml-auto shrink-0" />}
                    </div>
                  );
                })}
              </div>

              {/* Explanation Note */}
              {(q.explanationEn || q.explanationMl) && (
                <div className="p-3 bg-amber-500/5 border border-amber-500/20 rounded-xl text-xs space-y-1 text-slate-300">
                  <div className="font-bold text-amber-400 text-[11px] uppercase tracking-wider">PSC Official Explanation:</div>
                  {q.explanationEn && <div>{q.explanationEn}</div>}
                  {q.explanationMl && <div className="font-['Noto_Sans_Malayalam'] text-amber-300/80 text-[11px]">{q.explanationMl}</div>}
                </div>
              )}
            </div>
          ))
        )}
      </div>

      {/* Modal: Add/Edit Question */}
      {showModal && (
        <div className="fixed inset-0 z-50 bg-black/70 backdrop-blur-sm flex items-center justify-center p-4">
          <div className="bg-[#0F172A] border border-slate-800 rounded-2xl w-full max-w-2xl p-6 shadow-2xl max-h-[90vh] overflow-y-auto">
            <h4 className="text-lg font-bold text-white mb-4">
              {editingQuestion ? 'Edit PSC Question' : 'Author New Bilingual Question'}
            </h4>
            <form onSubmit={handleSubmit} className="space-y-4">
              {/* Mock Test Assignment (Batch + Test Number) */}
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 p-3 rounded-xl bg-slate-900/70 border border-teal-500/25">
                <div>
                  <label className="block text-xs font-semibold text-teal-300 mb-1">Batch (For Mock Test)</label>
                  <select
                    value={form.batchId}
                    onChange={(e) => setForm({ ...form, batchId: e.target.value, quizId: '' })}
                    className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-xs focus:outline-none focus:border-teal-500"
                  >
                    <option value="">All Batches</option>
                    {batches.map(b => (
                      <option key={b.id} value={b.id}>{b.code} — {b.name}</option>
                    ))}
                  </select>
                </div>
                <div>
                  <label className="block text-xs font-semibold text-teal-300 mb-1">Assign to Mock Test (Test #)</label>
                  <select
                    value={form.quizId}
                    onChange={(e) => setForm({ ...form, quizId: e.target.value })}
                    className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-xs focus:outline-none focus:border-teal-500"
                  >
                    <option value="">General Bank (No specific test)</option>
                    {modalQuizzes.map(qz => (
                      <option key={qz.id} value={qz.id}>
                        {qz.testNumber ? `Test #${qz.testNumber}: ${qz.cleanTitle || qz.title}` : qz.title}
                      </option>
                    ))}
                  </select>
                </div>
              </div>

              <div className="grid grid-cols-3 gap-3">
                <div>
                  <label className="block text-xs font-semibold text-slate-300 mb-1">PSC Unit</label>
                  <select
                    value={form.unitNumber}
                    onChange={(e) => setForm({ ...form, unitNumber: e.target.value })}
                    className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-xs focus:outline-none focus:border-teal-500"
                  >
                    <option value="1">Unit 1: Public Health Laws</option>
                    <option value="2">Unit 2: Epidemiology</option>
                    <option value="3">Unit 3: Food & Milk Hygiene</option>
                    <option value="4">Unit 4: Sanitation & Waste</option>
                    <option value="5">Unit 5: MCH & UIP</option>
                  </select>
                </div>

                <div>
                  <label className="block text-xs font-semibold text-slate-300 mb-1">Topic Tag</label>
                  <input
                    type="text"
                    placeholder="e.g. FSSAI Act 2006"
                    value={form.topic}
                    onChange={(e) => setForm({ ...form, topic: e.target.value })}
                    className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-xs focus:outline-none focus:border-teal-500"
                  />
                </div>

                <div>
                  <label className="block text-xs font-semibold text-slate-300 mb-1">Difficulty</label>
                  <select
                    value={form.difficulty}
                    onChange={(e) => setForm({ ...form, difficulty: e.target.value })}
                    className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-xs focus:outline-none focus:border-teal-500"
                  >
                    <option value="easy">Easy</option>
                    <option value="medium">Medium</option>
                    <option value="hard">Hard (Negative Trap)</option>
                  </select>
                </div>
              </div>

              <div>
                <label className="block text-xs font-semibold text-slate-300 mb-1">Question Statement (English)</label>
                <textarea
                  rows="2"
                  required
                  placeholder="Type the question in English..."
                  value={form.questionEn}
                  onChange={(e) => setForm({ ...form, questionEn: e.target.value })}
                  className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-sm focus:outline-none focus:border-teal-500"
                ></textarea>
              </div>

              <div>
                <label className="block text-xs font-semibold text-slate-300 mb-1">Question Statement (Malayalam Unicode)</label>
                <textarea
                  rows="2"
                  placeholder="മലയാളത്തിൽ ചോദ്യം ഇവിടെ രേഖപ്പെടുത്തുക..."
                  value={form.questionMl}
                  onChange={(e) => setForm({ ...form, questionMl: e.target.value })}
                  className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-sm font-['Noto_Sans_Malayalam'] focus:outline-none focus:border-teal-500"
                ></textarea>
              </div>

              {/* 4 Options Inputs */}
              <div className="space-y-3 pt-2 border-t border-slate-800">
                <label className="block text-xs font-bold text-teal-400 uppercase tracking-wider">
                  Answer Options (Select Radio Button for Correct Answer)
                </label>
                {form.options.map((opt, optIdx) => (
                  <div key={optIdx} className="flex items-center gap-3 bg-slate-900/60 p-3 rounded-xl border border-slate-800">
                    <input
                      type="radio"
                      name="correctOption"
                      checked={form.correctOptionIndex === optIdx}
                      onChange={() => setForm({ ...form, correctOptionIndex: optIdx })}
                      className="w-4 h-4 text-teal-500 focus:ring-teal-500 bg-slate-800 border-slate-700"
                    />
                    <span className="font-bold text-xs text-white">Option {String.fromCharCode(65 + optIdx)}</span>
                    <div className="grid grid-cols-2 gap-2 flex-1">
                      <input
                        type="text"
                        required
                        placeholder="Option in English"
                        value={opt.en}
                        onChange={(e) => handleOptionChange(optIdx, 'en', e.target.value)}
                        className="px-2.5 py-1.5 rounded-lg bg-slate-900 border border-slate-700 text-white text-xs"
                      />
                      <input
                        type="text"
                        placeholder="മലയാളം ഓപ്ഷൻ"
                        value={opt.ml}
                        onChange={(e) => handleOptionChange(optIdx, 'ml', e.target.value)}
                        className="px-2.5 py-1.5 rounded-lg bg-slate-900 border border-slate-700 text-white text-xs font-['Noto_Sans_Malayalam']"
                      />
                    </div>
                  </div>
                ))}
              </div>

              {/* Explanations */}
              <div className="grid grid-cols-2 gap-3 pt-2">
                <div>
                  <label className="block text-xs font-semibold text-slate-300 mb-1">Explanation (English)</label>
                  <textarea
                    rows="2"
                    placeholder="Reference textbook act or provision..."
                    value={form.explanationEn}
                    onChange={(e) => setForm({ ...form, explanationEn: e.target.value })}
                    className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-xs"
                  ></textarea>
                </div>
                <div>
                  <label className="block text-xs font-semibold text-slate-300 mb-1">Explanation (Malayalam)</label>
                  <textarea
                    rows="2"
                    placeholder="വിശദീകരണം മലയാളത്തിൽ..."
                    value={form.explanationMl}
                    onChange={(e) => setForm({ ...form, explanationMl: e.target.value })}
                    className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-xs font-['Noto_Sans_Malayalam']"
                  ></textarea>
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
                  Save to Supabase
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
