import React from 'react';
import { 
  Layers, 
  Video, 
  Users, 
  HelpCircle, 
  Award, 
  BarChart3,
  ShieldCheck, 
  Database,
  GraduationCap
} from 'lucide-react';

export default function Sidebar({ activeTab, setActiveTab }) {
  const navItems = [
    { id: 'batches', label: 'Batches & Courses', icon: Layers, badge: null },
    { id: 'classes', label: 'Classes & Lectures', icon: Video, badge: 'Video/PDF' },
    { id: 'students', label: 'Students & Devices', icon: Users, badge: 'Live' },
    { id: 'questions', label: 'Question Bank', icon: HelpCircle, badge: 'Bilingual' },
    { id: 'exams', label: 'PSC Mock Exams', icon: Award, badge: null },
    { id: 'results', label: 'Exam Results', icon: BarChart3, badge: 'Live' },
    { id: 'security', label: 'DRM & Sessions', icon: ShieldCheck, badge: null },
    { id: 'settings', label: 'Database & Sync', icon: Database, badge: null },
  ];

  return (
    <aside className="w-64 bg-[#0F172A] border-r border-slate-800 flex flex-col justify-between shrink-0">
      <div>
        {/* Logo / Brand Header */}
        <div className="h-16 px-6 flex items-center gap-3 border-b border-slate-800/80 bg-[#0B1120]">
          <div className="w-9 h-9 rounded-lg bg-gradient-to-tr from-teal-600 to-emerald-400 flex items-center justify-center text-white shadow-lg shadow-teal-500/20">
            <GraduationCap className="w-5 h-5" />
          </div>
          <div>
            <h1 className="font-extrabold text-base tracking-wider text-white flex items-center gap-1.5">
              ASPIRON <span className="text-[10px] px-1.5 py-0.5 rounded bg-teal-500/20 text-teal-300 font-semibold border border-teal-500/30">ADMIN</span>
            </h1>
            <p className="text-[11px] text-slate-400 font-medium">Kerala PSC Health Inspector</p>
          </div>
        </div>

        {/* Navigation Links */}
        <nav className="p-3 space-y-1">
          {navItems.map((item) => {
            const Icon = item.icon;
            const isActive = activeTab === item.id;
            return (
              <button
                key={item.id}
                onClick={() => setActiveTab(item.id)}
                className={`w-full flex items-center justify-between px-3.5 py-2.5 rounded-lg text-sm font-medium transition-all ${
                  isActive
                    ? 'bg-gradient-to-r from-teal-500/20 to-emerald-500/10 text-teal-300 border border-teal-500/30 shadow-sm'
                    : 'text-slate-400 hover:text-slate-200 hover:bg-slate-800/60'
                }`}
              >
                <div className="flex items-center gap-3">
                  <Icon className={`w-4 h-4 ${isActive ? 'text-teal-400' : 'text-slate-400'}`} />
                  <span>{item.label}</span>
                </div>
                {item.badge && (
                  <span className={`text-[10px] px-1.5 py-0.5 rounded-full font-bold uppercase ${
                    item.badge === 'Live' 
                      ? 'bg-emerald-500/20 text-emerald-400 border border-emerald-500/30 animate-pulse' 
                      : 'bg-slate-800 text-slate-400'
                  }`}>
                    {item.badge}
                  </span>
                )}
              </button>
            );
          })}
        </nav>
      </div>

      {/* System Status Footer */}
      <div className="p-4 border-t border-slate-800/80 bg-[#0B1120]/60 m-3 rounded-xl border">
        <div className="flex items-center justify-between mb-2">
          <span className="text-xs font-semibold text-slate-300">Sync Status</span>
          <span className="flex items-center gap-1 text-[11px] text-emerald-400 font-bold">
            <span className="w-2 h-2 rounded-full bg-emerald-400 animate-ping"></span>
            Online
          </span>
        </div>
        <p className="text-[11px] text-slate-400">
          Connected to Flutter client endpoints & active session monitor.
        </p>
      </div>
    </aside>
  );
}
