import React, { useState, useEffect } from 'react';
import { Video, Plus, FileText, Clock, PlayCircle, Trash2, Edit3, ExternalLink, AlertCircle, Copy, Check } from 'lucide-react';
import { DataService } from '../services/dataService';

export default function ClassesPage({ batches, onUpdate }) {
  const [selectedBatchId, setSelectedBatchId] = useState(batches[0]?.id || '');
  const [modules, setModules] = useState([]);
  const [selectedModuleId, setSelectedModuleId] = useState('');
  const [lectures, setLectures] = useState([]);
  const [isLoading, setIsLoading] = useState(false);

  const [showLectureModal, setShowLectureModal] = useState(false);
  const [showModuleModal, setShowModuleModal] = useState(false);
  const [editingLecture, setEditingLecture] = useState(null);
  const [editingModule, setEditingModule] = useState(null);

  // Dynamic Module Insertion & Placement State
  const [modulePlacement, setModulePlacement] = useState('end'); // 'start' | 'end' | string unitNumber
  const [moduleForm, setModuleForm] = useState({
    title: '',
    titleMl: '',
    description: ''
  });
  const [isSavingModule, setIsSavingModule] = useState(false);
  const [moduleError, setModuleError] = useState(null);
  const [copiedSql, setCopiedSql] = useState(false);

  const [lectureForm, setLectureForm] = useState({
    title: '',
    titleMl: '',
    durationSeconds: 2700,
    videoUrl: '',
    videoType: 'mp4',
    pdfUrl: '',
    isFreePreview: false
  });

  useEffect(() => {
    if (batches.length > 0 && !selectedBatchId) {
      setSelectedBatchId(batches[0].id);
    }
  }, [batches]);

  useEffect(() => {
    if (selectedBatchId) {
      loadModules(selectedBatchId);
    }
  }, [selectedBatchId]);

  useEffect(() => {
    if (selectedModuleId) {
      loadLectures(selectedModuleId);
    }
  }, [selectedModuleId]);

  const loadModules = async (batchId) => {
    setIsLoading(true);
    const mods = await DataService.getModules(batchId);
    setModules(mods);
    if (mods.length > 0) {
      // Keep existing selection if valid, otherwise pick first
      const stillExists = mods.find(m => m.id === selectedModuleId);
      const activeId = stillExists ? stillExists.id : mods[0].id;
      setSelectedModuleId(activeId);
      loadLectures(activeId);
    } else {
      setSelectedModuleId('');
      setLectures([]);
    }
    setIsLoading(false);
  };

  const loadLectures = async (moduleId) => {
    const lecs = await DataService.getLectures(moduleId);
    setLectures(lecs);
  };

  const getCalculatedUnitNumber = (placement) => {
    if (modules.length === 0) return 1;
    if (placement === 'start') return 1;
    if (placement === 'end') {
      const maxUnit = modules.reduce((max, m) => Math.max(max, m.unitNumber || 0), 0);
      return maxUnit + 1;
    }
    const parsed = parseInt(placement, 10);
    return (isNaN(parsed) ? 1 : parsed) + 1;
  };

  const calculatedUnitNumber = editingModule ? editingModule.unitNumber : getCalculatedUnitNumber(modulePlacement);

  const handleOpenAddModule = () => {
    setEditingModule(null);
    setModuleError(null);
    // If a module is currently selected, default to inserting NEXT to it!
    const activeModule = modules.find(m => m.id === selectedModuleId);
    const initialPlacement = activeModule 
      ? String(activeModule.unitNumber) 
      : (modules.length > 0 ? String(modules[modules.length - 1].unitNumber) : 'start');

    setModulePlacement(initialPlacement);
    const nextUnit = getCalculatedUnitNumber(initialPlacement);
    setModuleForm({
      title: `Unit ${nextUnit}: `,
      titleMl: '',
      description: ''
    });
    setShowModuleModal(true);
  };

  const handleOpenEditModule = (mod) => {
    setEditingModule(mod);
    setModuleError(null);
    setModuleForm({
      title: mod.title,
      titleMl: mod.titleMl || '',
      description: mod.description || ''
    });
    setShowModuleModal(true);
  };

  const handlePlacementChange = (newPlacement) => {
    setModulePlacement(newPlacement);
    const nextUnit = getCalculatedUnitNumber(newPlacement);
    setModuleForm(prev => {
      let updatedTitle = prev.title;
      if (!updatedTitle || /^Unit\s+\d+:\s*$/i.test(updatedTitle)) {
        updatedTitle = `Unit ${nextUnit}: `;
      } else if (/^Unit\s+\d+:\s*(.+)/i.test(updatedTitle)) {
        updatedTitle = updatedTitle.replace(/^Unit\s+\d+:\s*/i, `Unit ${nextUnit}: `);
      }
      return {
        ...prev,
        title: updatedTitle
      };
    });
  };

  const handleSaveModule = async (e) => {
    e.preventDefault();
    if (!moduleForm.title.trim()) return;
    setIsSavingModule(true);
    setModuleError(null);

    try {
      if (editingModule) {
        await DataService.saveModule({
          id: editingModule.id,
          batchId: selectedBatchId,
          unitNumber: editingModule.unitNumber,
          title: moduleForm.title.trim(),
          titleMl: moduleForm.titleMl.trim(),
          description: moduleForm.description.trim()
        });
        await loadModules(selectedBatchId);
      } else {
        const updatedMods = await DataService.insertModule({
          batchId: selectedBatchId,
          afterUnitNumber: modulePlacement,
          title: moduleForm.title.trim(),
          titleMl: moduleForm.titleMl.trim(),
          description: moduleForm.description.trim()
        });
        setModules(updatedMods);
        // Find newly inserted module and select it
        const newMod = updatedMods.find(m => m.unitNumber === calculatedUnitNumber);
        if (newMod) {
          setSelectedModuleId(newMod.id);
        }
      }
      setShowModuleModal(false);
      if (onUpdate) await onUpdate();
    } catch (err) {
      console.error('Save module error:', err);
      const errMsg = err.message || String(err);
      if (errMsg.includes('modules_unit_number_check') || errMsg.includes('check constraint')) {
        setModuleError(
          'Supabase 5-Unit Limit: The database currently has a check constraint limiting units to 1–5. To allow 6 or more units, run this SQL in your Supabase SQL Editor: ALTER TABLE modules DROP CONSTRAINT IF EXISTS modules_unit_number_check;'
        );
      } else {
        setModuleError(errMsg);
      }
    } finally {
      setIsSavingModule(false);
    }
  };

  const handleDeleteModule = async (mod) => {
    if (confirm(`Delete "Unit ${mod.unitNumber}: ${mod.title}" and all its lectures? Remaining units will automatically be renumbered consecutively.`)) {
      try {
        setIsLoading(true);
        await DataService.deleteModule(mod.id, selectedBatchId);
        await loadModules(selectedBatchId);
        if (onUpdate) await onUpdate();
      } catch (err) {
        alert(`Failed to delete module: ${err.message || String(err)}`);
      } finally {
        setIsLoading(false);
      }
    }
  };

  const handleOpenLectureModal = (lecture = null) => {
    if (lecture) {
      setEditingLecture(lecture);
      setLectureForm({ ...lecture });
    } else {
      setEditingLecture(null);
      setLectureForm({
        title: '',
        titleMl: '',
        durationSeconds: 2700,
        videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
        videoType: 'mp4',
        pdfUrl: '',
        isFreePreview: false
      });
    }
    setShowLectureModal(true);
  };

  const handleSaveLecture = async (e) => {
    e.preventDefault();
    if (!lectureForm.title || !lectureForm.videoUrl) return;
    await DataService.saveLecture({
      ...(editingLecture ? { id: editingLecture.id } : {}),
      moduleId: selectedModuleId,
      ...lectureForm,
      durationSeconds: parseInt(lectureForm.durationSeconds) || 1800
    });
    setShowLectureModal(false);
    loadLectures(selectedModuleId);
  };

  const handleDeleteLecture = async (id) => {
    if (confirm('Delete this recorded lecture from Supabase?')) {
      await DataService.deleteLecture(id);
      loadLectures(selectedModuleId);
    }
  };

  const formatDuration = (seconds) => {
    const mins = Math.floor(seconds / 60);
    return `${mins} mins`;
  };

  const selectedModule = modules.find(m => m.id === selectedModuleId);

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 bg-slate-900/60 p-6 rounded-2xl border border-slate-800">
        <div>
          <h3 className="text-xl font-bold text-white flex items-center gap-2">
            <Video className="w-5 h-5 text-teal-400" />
            Curriculum & Video Classes (Live Supabase)
          </h3>
          <p className="text-sm text-slate-400 mt-1">
            Organize lectures into syllabus units with video streams and attached notes.
          </p>
        </div>

        <div className="flex items-center gap-3">
          <select
            value={selectedBatchId}
            onChange={(e) => setSelectedBatchId(e.target.value)}
            className="px-3.5 py-2.5 rounded-xl bg-slate-800 border border-slate-700 text-white text-sm font-medium focus:outline-none focus:border-teal-500"
          >
            {batches.map(b => (
              <option key={b.id} value={b.id}>{b.name} ({b.code})</option>
            ))}
          </select>

          <button
            onClick={handleOpenAddModule}
            className="px-3.5 py-2.5 rounded-xl bg-slate-800 hover:bg-slate-700 text-slate-200 border border-slate-700 font-medium text-sm flex items-center gap-1.5 transition-all"
          >
            <Plus className="w-4 h-4 text-teal-400" />
            <span>Add Module</span>
          </button>

          <button
            onClick={() => handleOpenLectureModal()}
            disabled={!selectedModuleId}
            className="px-4 py-2.5 rounded-xl bg-gradient-to-r from-teal-500 to-emerald-600 hover:from-teal-600 hover:to-emerald-700 disabled:opacity-50 text-white font-semibold text-sm shadow-lg shadow-teal-500/20 flex items-center gap-2 transition-all"
          >
            <Plus className="w-4 h-4" />
            <span>New Class / Lecture</span>
          </button>
        </div>
      </div>

      {/* Modules Horizontal List */}
      <div className="flex gap-3 overflow-x-auto pb-2">
        {modules.map((m) => {
          const isSelected = m.id === selectedModuleId;
          return (
            <button
              key={m.id}
              onClick={() => setSelectedModuleId(m.id)}
              className={`px-4 py-3 rounded-xl border text-left shrink-0 transition-all ${
                isSelected
                  ? 'bg-teal-500/10 border-teal-500/40 text-teal-300 shadow-md ring-1 ring-teal-500/30'
                  : 'bg-[#0F172A] border-slate-800 text-slate-400 hover:text-slate-200 hover:border-slate-700'
              }`}
            >
              <div className="flex items-center gap-2 mb-1">
                <span className={`text-[10px] px-1.5 py-0.5 rounded font-bold uppercase ${
                  isSelected ? 'bg-teal-500/20 text-teal-300' : 'bg-slate-800 text-slate-500'
                }`}>
                  Unit {m.unitNumber}
                </span>
                <span className="text-xs font-semibold">{m.title.replace(/^Unit\s+\d+:\s*/i, '') || m.title}</span>
              </div>
              {m.titleMl && (
                <p className="text-[11px] font-normal opacity-80 truncate max-w-[240px] font-['Noto_Sans_Malayalam']">
                  {m.titleMl}
                </p>
              )}
            </button>
          );
        })}
      </div>

      {/* Lectures List Card */}
      <div className="bg-[#0F172A] border border-slate-800 rounded-2xl overflow-hidden">
        <div className="px-6 py-4 border-b border-slate-800/80 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
          <div>
            <div className="flex items-center gap-2">
              <span className="px-2 py-0.5 rounded bg-teal-500/20 text-teal-300 font-mono font-bold text-xs">
                Unit {selectedModule?.unitNumber || 1}
              </span>
              <h4 className="text-sm font-bold text-white tracking-wide">
                {selectedModule?.title ? selectedModule.title.replace(/^Unit\s+\d+:\s*/i, '') : 'Selected Unit'}
              </h4>
            </div>
            {selectedModule?.titleMl && (
              <p className="text-xs text-slate-400 mt-0.5 font-['Noto_Sans_Malayalam']">
                {selectedModule.titleMl}
              </p>
            )}
          </div>

          <div className="flex items-center gap-2">
            {selectedModule && (
              <>
                <button
                  onClick={() => handleOpenEditModule(selectedModule)}
                  title="Edit Module Title"
                  className="px-2.5 py-1.5 rounded-lg bg-slate-800 hover:bg-slate-700 text-slate-300 hover:text-white text-xs flex items-center gap-1.5 transition-all"
                >
                  <Edit3 className="w-3.5 h-3.5 text-teal-400" />
                  <span>Edit Unit</span>
                </button>
                <button
                  onClick={() => handleDeleteModule(selectedModule)}
                  title="Delete Module & Renumber Units"
                  className="px-2.5 py-1.5 rounded-lg bg-rose-500/10 hover:bg-rose-500/20 text-rose-400 hover:text-rose-300 border border-rose-500/20 text-xs flex items-center gap-1.5 transition-all"
                >
                  <Trash2 className="w-3.5 h-3.5" />
                  <span>Delete Unit</span>
                </button>
                <span className="text-slate-700 mx-1">|</span>
              </>
            )}
            <span className="text-xs text-slate-400 font-medium">
              {lectures.length} {lectures.length === 1 ? 'Lecture' : 'Lectures'}
            </span>
          </div>
        </div>

        {lectures.length === 0 ? (
          <div className="p-12 text-center">
            <Video className="w-12 h-12 text-slate-700 mx-auto mb-3" />
            <p className="text-sm text-slate-400 font-medium">No recorded lectures in this unit yet.</p>
            <p className="text-xs text-slate-500 mt-1 mb-4">Click "New Class / Lecture" to attach HLS/MP4 videos and study notes.</p>
            <button
              onClick={() => handleOpenLectureModal()}
              disabled={!selectedModuleId}
              className="px-4 py-2 rounded-xl bg-teal-500/20 hover:bg-teal-500/30 text-teal-300 border border-teal-500/30 text-xs font-semibold inline-flex items-center gap-1.5 transition-all"
            >
              <Plus className="w-3.5 h-3.5" />
              <span>Add First Lecture</span>
            </button>
          </div>
        ) : (
          <div className="divide-y divide-slate-800/80">
            {lectures.map((lec, idx) => (
              <div key={lec.id} className="p-5 flex items-start justify-between gap-4 hover:bg-slate-900/50 transition-all">
                <div className="flex items-start gap-4">
                  <div className="w-10 h-10 rounded-xl bg-teal-500/10 border border-teal-500/30 flex items-center justify-center text-teal-400 font-bold text-sm shrink-0">
                    {idx + 1}
                  </div>
                  <div>
                    <div className="flex items-center gap-2 mb-1">
                      <h5 className="text-sm font-bold text-white">{lec.title}</h5>
                      {lec.isFreePreview && (
                        <span className="px-2 py-0.5 rounded text-[10px] font-bold uppercase bg-emerald-500/15 text-emerald-400 border border-emerald-500/30">
                          Free Demo
                        </span>
                      )}
                    </div>
                    {lec.titleMl && (
                      <p className="text-xs text-slate-400 font-['Noto_Sans_Malayalam'] mb-2">
                        {lec.titleMl}
                      </p>
                    )}
                    <div className="flex items-center gap-4 text-xs text-slate-400 font-mono">
                      <span className="flex items-center gap-1">
                        <Clock className="w-3.5 h-3.5 text-slate-500" />
                        {formatDuration(lec.durationSeconds)}
                      </span>
                      <span className="flex items-center gap-1 text-slate-500 truncate max-w-xs">
                        <PlayCircle className="w-3.5 h-3.5 text-slate-600" />
                        {lec.videoType?.toUpperCase() || 'MP4'} Direct Link
                      </span>
                      {lec.pdfUrl && (
                        <span className="flex items-center gap-1 text-teal-400/80">
                          <FileText className="w-3.5 h-3.5" />
                          Notes Attached
                        </span>
                      )}
                    </div>
                  </div>
                </div>

                <div className="flex items-center gap-2">
                  <button
                    onClick={() => handleOpenLectureModal(lec)}
                    className="p-2 rounded-lg bg-slate-800 hover:bg-slate-700 text-slate-300 hover:text-white transition-all text-xs"
                    title="Edit Lecture"
                  >
                    <Edit3 className="w-3.5 h-3.5" />
                  </button>
                  <button
                    onClick={() => handleDeleteLecture(lec.id)}
                    className="p-2 rounded-lg bg-rose-500/10 hover:bg-rose-500/20 text-rose-400 hover:text-rose-300 border border-rose-500/20 transition-all text-xs"
                    title="Delete Lecture"
                  >
                    <Trash2 className="w-3.5 h-3.5" />
                  </button>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>

      {/* Modal: Add / Edit Lecture */}
      {showLectureModal && (
        <div className="fixed inset-0 z-50 bg-black/70 backdrop-blur-sm flex items-center justify-center p-4">
          <div className="bg-[#0F172A] border border-slate-800 rounded-2xl w-full max-w-lg p-6 shadow-2xl">
            <h4 className="text-lg font-bold text-white mb-4">
              {editingLecture ? 'Edit Lecture' : 'New Video Lecture / Class'}
            </h4>
            <form onSubmit={handleSaveLecture} className="space-y-4">
              <div>
                <label className="block text-xs font-semibold text-slate-300 mb-1">Lecture Title (English)</label>
                <input
                  type="text"
                  required
                  placeholder="e.g. Kerala Public Health Act 2023 - Deep Dive"
                  value={lectureForm.title}
                  onChange={(e) => setLectureForm({ ...lectureForm, title: e.target.value })}
                  className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-sm focus:outline-none focus:border-teal-500"
                />
              </div>

              <div>
                <label className="block text-xs font-semibold text-slate-300 mb-1">Lecture Title (Malayalam)</label>
                <input
                  type="text"
                  placeholder="e.g. കേരള പബ്ലിക് ഹെൽത്ത് ആക്ട് 2023 - വിശദീകരണം"
                  value={lectureForm.titleMl}
                  onChange={(e) => setLectureForm({ ...lectureForm, titleMl: e.target.value })}
                  className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-sm font-['Noto_Sans_Malayalam'] focus:outline-none focus:border-teal-500"
                />
              </div>

              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-xs font-semibold text-slate-300 mb-1">Duration (Seconds)</label>
                  <input
                    type="number"
                    required
                    placeholder="2700"
                    value={lectureForm.durationSeconds}
                    onChange={(e) => setLectureForm({ ...lectureForm, durationSeconds: e.target.value })}
                    className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-sm focus:outline-none focus:border-teal-500"
                  />
                </div>
                <div>
                  <label className="block text-xs font-semibold text-slate-300 mb-1">Free Demo Access?</label>
                  <select
                    value={lectureForm.isFreePreview ? 'yes' : 'no'}
                    onChange={(e) => setLectureForm({ ...lectureForm, isFreePreview: e.target.value === 'yes' })}
                    className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-sm focus:outline-none focus:border-teal-500"
                  >
                    <option value="no">Locked (Enrolled Only)</option>
                    <option value="yes">Free Preview</option>
                  </select>
                </div>
              </div>

              <div>
                <label className="block text-xs font-semibold text-slate-300 mb-1">Video Stream URL (HLS / MP4)</label>
                <input
                  type="url"
                  required
                  placeholder="https://.../video.mp4 or .m3u8"
                  value={lectureForm.videoUrl}
                  onChange={(e) => setLectureForm({ ...lectureForm, videoUrl: e.target.value })}
                  className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-xs font-mono focus:outline-none focus:border-teal-500"
                />
              </div>

              <div>
                <label className="block text-xs font-semibold text-slate-300 mb-1">Attached PDF Study Notes URL</label>
                <input
                  type="url"
                  placeholder="https://aspiron.app/notes/unit1_lecture.pdf"
                  value={lectureForm.pdfUrl}
                  onChange={(e) => setLectureForm({ ...lectureForm, pdfUrl: e.target.value })}
                  className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-xs font-mono focus:outline-none focus:border-teal-500"
                />
              </div>

              <div className="flex items-center justify-end gap-3 pt-4 border-t border-slate-800">
                <button
                  type="button"
                  onClick={() => setShowLectureModal(false)}
                  className="px-4 py-2 rounded-lg bg-slate-800 hover:bg-slate-700 text-slate-300 text-sm font-medium"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  className="px-4 py-2 rounded-lg bg-teal-500 hover:bg-teal-600 text-white text-sm font-semibold shadow-lg shadow-teal-500/20"
                >
                  {editingLecture ? 'Update Lecture' : 'Save to Supabase'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* Modal: Add / Edit Module with Dynamic PSC Unit Placement */}
      {showModuleModal && (
        <div className="fixed inset-0 z-50 bg-black/70 backdrop-blur-sm flex items-center justify-center p-4">
          <div className="bg-[#0F172A] border border-slate-800 rounded-2xl w-full max-w-lg p-6 shadow-2xl">
            <h4 className="text-lg font-bold text-white mb-1">
              {editingModule ? `Edit Unit ${editingModule.unitNumber}` : 'Add Curriculum Module'}
            </h4>
            <p className="text-xs text-slate-400 mb-4">
              {editingModule 
                ? 'Update syllabus title and Malayalam translation.' 
                : 'Select where to place this new module relative to existing PSC units. Unit numbers will be arranged automatically.'}
            </p>

            <form onSubmit={handleSaveModule} className="space-y-4">
              {/* If not editing, show dynamic placement selector */}
              {!editingModule && (
                <div>
                  <label className="block text-xs font-semibold text-slate-300 mb-1">
                    Insert Position (Relative to PSC Units)
                  </label>
                  <select
                    value={modulePlacement}
                    onChange={(e) => handlePlacementChange(e.target.value)}
                    className="w-full px-3 py-2.5 rounded-lg bg-slate-900 border border-slate-700 text-white text-sm focus:outline-none focus:border-teal-500"
                  >
                    <option value="start">At the Beginning → (Will become Unit 1)</option>
                    {modules.map((m) => (
                      <option key={m.id} value={m.unitNumber}>
                        Next to Unit {m.unitNumber}: {m.title} → (Will become Unit {m.unitNumber + 1})
                      </option>
                    ))}
                    <option value="end">
                      At the End → (Will become Unit {modules.length + 1})
                    </option>
                  </select>

                  {/* Live Position & Renumbering Indicator */}
                  <div className="mt-2.5 p-3 rounded-xl bg-slate-900 border border-teal-500/30 flex items-center justify-between text-xs">
                    <div className="flex items-center gap-2">
                      <span className="px-2 py-0.5 rounded bg-teal-500/20 text-teal-300 font-mono font-bold">
                        Unit {calculatedUnitNumber}
                      </span>
                      <span className="text-slate-300 font-medium">Assigned PSC Unit Number</span>
                    </div>
                    <span className="text-[11px] text-teal-400 font-mono">
                      {calculatedUnitNumber <= modules.length 
                        ? `Units ${calculatedUnitNumber}–${modules.length} shift by +1` 
                        : 'New highest unit'}
                    </span>
                  </div>
                </div>
              )}

              <div>
                <label className="block text-xs font-semibold text-slate-300 mb-1">Module Title (English)</label>
                <input
                  type="text"
                  required
                  placeholder={`e.g. Unit ${calculatedUnitNumber}: Vector Biology & Disease Control`}
                  value={moduleForm.title}
                  onChange={(e) => setModuleForm({ ...moduleForm, title: e.target.value })}
                  className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-sm focus:outline-none focus:border-teal-500"
                />
              </div>

              <div>
                <label className="block text-xs font-semibold text-slate-300 mb-1">Module Title (Malayalam)</label>
                <input
                  type="text"
                  placeholder="e.g. വെക്ടർ ബയോളജിയും രോഗ നിയന്ത്രണവും"
                  value={moduleForm.titleMl}
                  onChange={(e) => setModuleForm({ ...moduleForm, titleMl: e.target.value })}
                  className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-sm font-['Noto_Sans_Malayalam'] focus:outline-none focus:border-teal-500"
                />
              </div>

              <div>
                <label className="block text-xs font-semibold text-slate-300 mb-1">Syllabus Overview / Description</label>
                <textarea
                  rows="2"
                  placeholder="Topics, Kerala PSC circulars, acts covered in this unit..."
                  value={moduleForm.description}
                  onChange={(e) => setModuleForm({ ...moduleForm, description: e.target.value })}
                  className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-xs focus:outline-none focus:border-teal-500 resize-none"
                />
              </div>

              {moduleError && (
                <div className="p-3.5 rounded-xl bg-rose-500/10 border border-rose-500/30 text-xs text-rose-300 space-y-2">
                  <div className="flex items-start gap-2">
                    <AlertCircle className="w-4 h-4 text-rose-400 shrink-0 mt-0.5" />
                    <span>{moduleError}</span>
                  </div>
                  <div className="pt-2 border-t border-rose-500/20 flex flex-col sm:flex-row sm:items-center justify-between gap-2">
                    <span className="font-mono text-[10px] text-slate-400 select-all">
                      ALTER TABLE modules DROP CONSTRAINT IF EXISTS modules_unit_number_check;
                    </span>
                    <button
                      type="button"
                      onClick={() => {
                        navigator.clipboard.writeText('ALTER TABLE modules DROP CONSTRAINT IF EXISTS modules_unit_number_check; ALTER TABLE modules ADD CONSTRAINT modules_unit_number_check CHECK (unit_number >= 1);');
                        setCopiedSql(true);
                        setTimeout(() => setCopiedSql(false), 2000);
                      }}
                      className="px-2 py-1 rounded bg-rose-500/20 hover:bg-rose-500/30 text-rose-300 text-[11px] font-semibold flex items-center gap-1 self-start sm:self-auto"
                    >
                      {copiedSql ? <Check className="w-3 h-3 text-emerald-400" /> : <Copy className="w-3 h-3" />}
                      <span>{copiedSql ? 'Copied' : 'Copy SQL'}</span>
                    </button>
                  </div>
                </div>
              )}

              <div className="flex items-center justify-end gap-3 pt-4 border-t border-slate-800">
                <button
                  type="button"
                  onClick={() => setShowModuleModal(false)}
                  className="px-4 py-2 rounded-lg bg-slate-800 hover:bg-slate-700 text-slate-300 text-sm font-medium"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  disabled={isSavingModule}
                  className="px-4 py-2 rounded-lg bg-teal-500 hover:bg-teal-600 disabled:opacity-50 text-white text-sm font-semibold shadow-lg shadow-teal-500/20 flex items-center gap-2"
                >
                  {isSavingModule && <span className="w-3.5 h-3.5 border-2 border-white border-t-transparent rounded-full animate-spin"></span>}
                  <span>{editingModule ? 'Update Unit' : 'Insert Module'}</span>
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
