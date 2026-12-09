import React, { useState, useEffect } from 'react';
import { Users, Plus, Smartphone, LogOut, CheckCircle, Ban, Search, Filter } from 'lucide-react';
import { DataService } from '../services/dataService';

export default function StudentsPage({ batches, onUpdate }) {
  const [students, setStudents] = useState([]);
  const [searchQuery, setSearchQuery] = useState('');
  const [filterBatchId, setFilterBatchId] = useState('all');
  const [showAddModal, setShowAddModal] = useState(false);

  const [form, setForm] = useState({
    name: '',
    phone: '',
    email: '',
    rollNumber: '',
    batchId: batches[0]?.id || '',
    status: 'active'
  });

  const refreshList = async () => {
    const list = await DataService.getStudents();
    setStudents(list);
  };

  useEffect(() => {
    refreshList();
  }, []);

  const handleRevokeSession = async (studentId, studentName) => {
    if (confirm(`Instantly kick ${studentName} from their mobile device? This executes a 401 session ejection.`)) {
      await DataService.revokeStudentSession(studentId);
      refreshList();
    }
  };

  const handleToggleStatus = async (studentId) => {
    await DataService.toggleStudentStatus(studentId);
    refreshList();
  };

  const handleSaveStudent = async (e) => {
    e.preventDefault();
    if (!form.name || !form.phone) return;
    await DataService.saveStudent({
      ...form,
      batchId: form.batchId || batches[0]?.id
    });
    setShowAddModal(false);
    refreshList();
    if (onUpdate) onUpdate();
  };

  const filteredStudents = students.filter(s => {
    const matchesSearch = s.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
                          s.phone.includes(searchQuery) ||
                          (s.rollNumber && s.rollNumber.toLowerCase().includes(searchQuery.toLowerCase()));
    const matchesBatch = filterBatchId === 'all' || s.batchId === filterBatchId;
    return matchesSearch && matchesBatch;
  });

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 bg-slate-900/60 p-6 rounded-2xl border border-slate-800">
        <div>
          <h3 className="text-xl font-bold text-white flex items-center gap-2">
            <Users className="w-5 h-5 text-teal-400" />
            Student Directory (Live Supabase)
          </h3>
          <p className="text-sm text-slate-400 mt-1">
            Real student admissions, device fingerprints, and one-click session terminations.
          </p>
        </div>

        <button
          onClick={() => {
            setForm({
              name: '',
              phone: '',
              email: '',
              rollNumber: `HI-26-${String(students.length + 1).padStart(3, '0')}`,
              batchId: batches[0]?.id || '',
              status: 'active'
            });
            setShowAddModal(true);
          }}
          className="px-4 py-2.5 rounded-xl bg-gradient-to-r from-teal-500 to-emerald-600 hover:from-teal-600 hover:to-emerald-700 text-white font-semibold text-sm shadow-lg shadow-teal-500/20 flex items-center gap-2 transition-all self-start sm:self-auto"
        >
          <Plus className="w-4 h-4" />
          <span>Enroll Student</span>
        </button>
      </div>

      {/* Filter and Search Bar */}
      <div className="flex flex-col sm:flex-row gap-4 items-center justify-between bg-[#0F172A] p-4 rounded-xl border border-slate-800">
        <div className="relative w-full sm:w-80">
          <Search className="w-4 h-4 text-slate-500 absolute left-3 top-3" />
          <input
            type="text"
            placeholder="Search by student name, phone, or roll no..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            className="w-full pl-9 pr-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-xs placeholder:text-slate-500 focus:outline-none focus:border-teal-500"
          />
        </div>

        <div className="flex items-center gap-3 w-full sm:w-auto">
          <Filter className="w-4 h-4 text-slate-400" />
          <select
            value={filterBatchId}
            onChange={(e) => setFilterBatchId(e.target.value)}
            className="px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-xs focus:outline-none focus:border-teal-500"
          >
            <option value="all">All Batches</option>
            {batches.map(b => (
              <option key={b.id} value={b.id}>{b.code} ({b.name})</option>
            ))}
          </select>
        </div>
      </div>

      {/* Students Table */}
      <div className="bg-[#0F172A] border border-slate-800 rounded-2xl overflow-hidden shadow-xl">
        <div className="overflow-x-auto">
          <table className="w-full text-left border-collapse text-xs">
            <thead>
              <tr className="bg-slate-900/80 border-b border-slate-800 text-slate-400 uppercase tracking-wider font-semibold">
                <th className="py-3.5 px-5">Student & Roll No</th>
                <th className="py-3.5 px-5">Contact</th>
                <th className="py-3.5 px-5">Batch</th>
                <th className="py-3.5 px-5">Surveillance</th>
                <th className="py-3.5 px-5">Account Status</th>
                <th className="py-3.5 px-5 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-800/80">
              {filteredStudents.length === 0 ? (
                <tr>
                  <td colSpan="6" className="py-10 text-center text-slate-500">
                    No students found.
                  </td>
                </tr>
              ) : (
                filteredStudents.map((s) => (
                  <tr key={s.id} className="hover:bg-slate-900/40 transition-colors">
                    <td className="py-4 px-5">
                      <div className="font-bold text-white text-sm">{s.name}</div>
                      <div className="text-[11px] font-mono text-slate-500">{s.rollNumber || 'NO-ROLL-NO'}</div>
                    </td>

                    <td className="py-4 px-5">
                      <div className="font-mono text-slate-300 font-semibold">{s.phone}</div>
                      <div className="text-[11px] text-slate-500">{s.email || '—'}</div>
                    </td>

                    <td className="py-4 px-5">
                      <span className="px-2 py-1 rounded bg-teal-500/10 text-teal-300 font-mono font-bold text-[11px] border border-teal-500/30">
                        {s.batchName}
                      </span>
                    </td>

                    <td className="py-4 px-5">
                      {s.activeDevice ? (
                        <div className="space-y-1">
                          <div className="flex items-center gap-1.5 text-slate-200 font-medium">
                            <Smartphone className="w-3.5 h-3.5 text-teal-400" />
                            <span>{s.activeDevice.model}</span>
                            <span className="w-2 h-2 rounded-full bg-emerald-400 animate-pulse"></span>
                          </div>
                          <div className="text-[10px] text-slate-400 font-mono">
                            IP: {s.activeDevice.ip}
                          </div>
                        </div>
                      ) : (
                        <span className="text-slate-500 italic">No Device Connected</span>
                      )}
                    </td>

                    <td className="py-4 px-5">
                      <span className={`inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full text-[11px] font-semibold ${
                        s.status === 'active'
                          ? 'bg-emerald-500/10 text-emerald-400 border border-emerald-500/20'
                          : 'bg-rose-500/10 text-rose-400 border border-rose-500/20'
                      }`}>
                        {s.status === 'active' ? 'Active' : 'Suspended'}
                      </span>
                    </td>

                    <td className="py-4 px-5 text-right space-x-2">
                      <button
                        onClick={() => handleRevokeSession(s.id, s.name)}
                        title="Force 401 Session Ejection"
                        className="px-2.5 py-1.5 rounded-lg bg-amber-500/10 hover:bg-amber-500/20 text-amber-300 border border-amber-500/20 transition-all font-semibold inline-flex items-center gap-1"
                      >
                        <LogOut className="w-3 h-3" />
                        <span>Eject Device</span>
                      </button>

                      <button
                        onClick={() => handleToggleStatus(s.id)}
                        className={`px-2.5 py-1.5 rounded-lg transition-all font-semibold inline-flex items-center gap-1 ${
                          s.status === 'active'
                            ? 'bg-rose-500/10 hover:bg-rose-500/20 text-rose-400 border border-rose-500/20'
                            : 'bg-emerald-500/10 hover:bg-emerald-500/20 text-emerald-400 border border-emerald-500/20'
                        }`}
                      >
                        {s.status === 'active' ? <Ban className="w-3 h-3" /> : <CheckCircle className="w-3 h-3" />}
                        <span>{s.status === 'active' ? 'Suspend' : 'Activate'}</span>
                      </button>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </div>

      {/* Add Student Modal */}
      {showAddModal && (
        <div className="fixed inset-0 z-50 bg-black/70 backdrop-blur-sm flex items-center justify-center p-4">
          <div className="bg-[#0F172A] border border-slate-800 rounded-2xl w-full max-w-lg p-6 shadow-2xl">
            <h4 className="text-lg font-bold text-white mb-4">Enroll New Aspirant</h4>
            <form onSubmit={handleSaveStudent} className="space-y-4">
              <div>
                <label className="block text-xs font-semibold text-slate-300 mb-1">Full Name</label>
                <input
                  type="text"
                  required
                  placeholder="e.g. Arun Kumar K."
                  value={form.name}
                  onChange={(e) => setForm({ ...form, name: e.target.value })}
                  className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-sm focus:outline-none focus:border-teal-500"
                />
              </div>

              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-xs font-semibold text-slate-300 mb-1">Mobile Phone (Primary Login)</label>
                  <input
                    type="tel"
                    required
                    placeholder="9847123456"
                    value={form.phone}
                    onChange={(e) => setForm({ ...form, phone: e.target.value })}
                    className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-sm font-mono focus:outline-none focus:border-teal-500"
                  />
                </div>
                <div>
                  <label className="block text-xs font-semibold text-slate-300 mb-1">Roll / Candidate Number</label>
                  <input
                    type="text"
                    required
                    placeholder="HI-26-004"
                    value={form.rollNumber}
                    onChange={(e) => setForm({ ...form, rollNumber: e.target.value })}
                    className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-sm font-mono focus:outline-none focus:border-teal-500"
                  />
                </div>
              </div>

              <div>
                <label className="block text-xs font-semibold text-slate-300 mb-1">Email Address</label>
                <input
                  type="email"
                  placeholder="student@gmail.com"
                  value={form.email}
                  onChange={(e) => setForm({ ...form, email: e.target.value })}
                  className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-sm focus:outline-none focus:border-teal-500"
                />
              </div>

              <div>
                <label className="block text-xs font-semibold text-slate-300 mb-1">Assigned Batch</label>
                <select
                  value={form.batchId}
                  onChange={(e) => setForm({ ...form, batchId: e.target.value })}
                  className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-sm focus:outline-none focus:border-teal-500"
                >
                  {batches.map(b => (
                    <option key={b.id} value={b.id}>{b.name} ({b.code})</option>
                  ))}
                </select>
              </div>

              <div className="flex items-center justify-end gap-3 pt-4 border-t border-slate-800">
                <button
                  type="button"
                  onClick={() => setShowAddModal(false)}
                  className="px-4 py-2 rounded-lg bg-slate-800 hover:bg-slate-700 text-slate-300 text-sm font-medium"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  className="px-4 py-2 rounded-lg bg-teal-500 hover:bg-teal-600 text-white text-sm font-semibold shadow-lg shadow-teal-500/20"
                >
                  Enroll Student
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
