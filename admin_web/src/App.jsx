import React, { useState, useEffect } from 'react';
import Sidebar from './components/Sidebar';
import Navbar from './components/Navbar';
import BatchesPage from './pages/BatchesPage';
import ClassesPage from './pages/ClassesPage';
import StudentsPage from './pages/StudentsPage';
import QuestionBankPage from './pages/QuestionBankPage';
import ExamsPage from './pages/ExamsPage';
import ResultsPage from './pages/ResultsPage';
import SecurityPage from './pages/SecurityPage';
import SettingsPage from './pages/SettingsPage';
import { DataService } from './services/dataService';

export default function App() {
  const [activeTab, setActiveTab] = useState('batches');
  const [batches, setBatches] = useState([]);
  const [students, setStudents] = useState([]);
  const [isLoading, setIsLoading] = useState(true);
  const [debugLog, setDebugLog] = useState('');

  const loadData = async () => {
    setIsLoading(true);
    setDebugLog('Starting loadData...');
    try {
      setDebugLog('Fetching batches...');
      const b = await DataService.getBatches();
      setDebugLog(`Batches fetched: ${b.length} items. Now fetching students...`);
      const s = await DataService.getStudents();
      setDebugLog(`Loaded ${b.length} batches and ${s.length} students successfully.`);
      setBatches(b);
      setStudents(s);
    } catch (e) {
      console.error('loadData error:', e);
      setDebugLog(`ERROR in loadData: ${e.message || String(e)}`);
    } finally {
      setIsLoading(false);
    }
  };

  useEffect(() => {
    loadData();
  }, []);

  const getPageMeta = () => {
    switch (activeTab) {
      case 'batches':
        return { title: 'Batches & Admissions', subtitle: 'Live Supabase Cohort Table' };
      case 'classes':
        return { title: 'Curriculum & Lectures', subtitle: 'Live PSC Modules & Recorded Video Streams' };
      case 'students':
        return { title: 'Student Directory & Single-Device Security', subtitle: 'Live Student Records with One-Click Ejection' };
      case 'questions':
        return { title: 'Bilingual Question Bank Studio', subtitle: 'Live Kerala PSC Malayalam & English Questions' };
      case 'exams':
        return { title: 'PSC Mock Examinations', subtitle: 'Live Timed Test Series with +1.0 / -0.33 Marking' };
      case 'results':
        return { title: 'Mock Test Results & Rank Ledger', subtitle: 'Batch-Wise & Test-Number-Wise Student Scores' };
      case 'security':
        return { title: 'DRM Surveillance & Heartbeats', subtitle: 'Live Playback Surveillance & Dynamic Watermarks' };
      case 'settings':
        return { title: 'Cloud Database Synchronization', subtitle: 'Connected to Supabase (qtymztdqupkcwjdeiivz.supabase.co)' };
      default:
        return { title: 'Admin Console', subtitle: 'Aspiron Management' };
    }
  };

  const meta = getPageMeta();

  return (
    <div className="flex h-screen w-screen overflow-hidden bg-[#0A0F1D]">
      <Sidebar activeTab={activeTab} setActiveTab={setActiveTab} />

      <div className="flex-1 flex flex-col min-w-0 overflow-hidden">
        <Navbar 
          onRefresh={loadData}
          title={meta.title}
          subtitle={meta.subtitle}
        />

        <main className="flex-1 overflow-y-auto p-8 max-w-7xl w-full mx-auto">
          {/* Supabase Cloud Live Connection Status Banner */}
          <div className="mb-6 px-4 py-2.5 rounded-xl bg-slate-900/90 border border-emerald-500/30 flex flex-col sm:flex-row sm:items-center justify-between gap-2 text-xs font-mono">
            <div className="flex items-center gap-2">
              <span className="w-2.5 h-2.5 rounded-full bg-emerald-400 animate-pulse"></span>
              <span className="font-semibold text-slate-200">Supabase Cloud Connected</span>
              <span className="text-slate-500">|</span>
              <span className="text-slate-400">qtymztdqupkcwjdeiivz.supabase.co</span>
            </div>
            <div className="flex items-center gap-2 text-slate-400">
              <span className="bg-slate-800 px-2.5 py-0.5 rounded text-teal-300 font-semibold">{batches.length} Batches</span>
              <span className="bg-slate-800 px-2.5 py-0.5 rounded text-emerald-300 font-semibold">{students.length} Students</span>
              {isLoading ? (
                <span className="text-teal-400 flex items-center gap-1 font-sans text-[11px]">
                  <span className="w-3 h-3 border border-teal-400 border-t-transparent rounded-full animate-spin"></span>
                  Syncing...
                </span>
              ) : (
                <span className="text-emerald-400 text-[11px] font-sans">Synced</span>
              )}
            </div>
          </div>

          {debugLog.startsWith('ERROR') && (
            <div className="mb-4 px-4 py-3 rounded-xl bg-rose-500/10 border border-rose-500/30 text-rose-300 text-xs font-mono flex items-center justify-between">
              <span>{debugLog}</span>
              <button onClick={loadData} className="px-3 py-1 rounded bg-rose-500/20 hover:bg-rose-500/30 text-white text-xs">Retry</button>
            </div>
          )}
          {isLoading && batches.length === 0 ? (
            <div className="h-64 flex flex-col items-center justify-center gap-3">
              <div className="w-8 h-8 border-2 border-teal-500 border-t-transparent rounded-full animate-spin"></div>
              <p className="text-xs text-slate-400 font-mono">Syncing with Supabase database...</p>
            </div>
          ) : (
            <>
              {activeTab === 'batches' && (
                <BatchesPage batches={batches} onUpdate={loadData} />
              )}

              {activeTab === 'classes' && (
                <ClassesPage batches={batches} onUpdate={loadData} />
              )}

              {activeTab === 'students' && (
                <StudentsPage batches={batches} onUpdate={loadData} />
              )}

              {activeTab === 'questions' && (
                <QuestionBankPage batches={batches} />
              )}

              {activeTab === 'exams' && (
                <ExamsPage batches={batches} />
              )}

              {activeTab === 'results' && (
                <ResultsPage batches={batches} />
              )}

              {activeTab === 'security' && (
                <SecurityPage students={students} />
              )}

              {activeTab === 'settings' && (
                <SettingsPage />
              )}
            </>
          )}
        </main>
      </div>
    </div>
  );
}
