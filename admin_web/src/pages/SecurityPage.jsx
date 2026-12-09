import React, { useState } from 'react';
import { ShieldCheck, ShieldAlert, Smartphone, Eye, Activity, RefreshCw } from 'lucide-react';
import { DataService } from '../services/dataService';

export default function SecurityPage({ students }) {
  const [watermarkOpacity, setWatermarkOpacity] = useState(20);
  const [piracyEnforcement, setPiracyEnforcement] = useState(true);
  const [jumpInterval, setJumpInterval] = useState(5);

  const activeStreamingDevices = students.filter(s => s.activeDevice);

  const securityAlerts = [
    {
      id: 'alert_1',
      student: 'Adhnan M.',
      roll: 'HI-26-001',
      event: 'Heartbeat Ping 200 OK',
      details: 'Active streaming session at 1080p. Forensic overlay active.',
      time: '12 seconds ago',
      type: 'info'
    },
    {
      id: 'alert_2',
      student: 'Vipin Das K.P.',
      roll: 'HI-26-003',
      event: '401 CONCURRENT LOGIN EJECTION',
      details: 'Secondary login attempt from Redmi Note 12 (IP: 117.214.88.19). Previous session revoked.',
      time: '18 minutes ago',
      type: 'warning'
    },
    {
      id: 'alert_3',
      student: 'Anjali Ramesh',
      roll: 'HI-26-002',
      event: 'EXAM PROCTORING BACKGROUND DETECTION',
      details: 'App sent to background for 4 seconds during Mock Exam #01. First warning issued.',
      time: '1 hour ago',
      type: 'danger'
    }
  ];

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="bg-slate-900/60 p-6 rounded-2xl border border-slate-800">
        <h3 className="text-xl font-bold text-white flex items-center gap-2">
          <ShieldCheck className="w-5 h-5 text-teal-400" />
          Forensic DRM & Session Surveillance Switchboard
        </h3>
        <p className="text-sm text-slate-400 mt-1">
          Monitor native anti-screen recording flags, live playback heartbeats, and dynamic forensic watermarking.
        </p>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* DRM Controls Card */}
        <div className="bg-[#0F172A] border border-slate-800 rounded-2xl p-6 space-y-6">
          <div className="flex items-center justify-between pb-3 border-b border-slate-800">
            <h4 className="text-sm font-bold text-white uppercase tracking-wider">
              Forensic Watermark Engine Settings
            </h4>
            <span className="text-xs px-2 py-0.5 rounded bg-teal-500/10 text-teal-300 font-mono font-bold">
              Realtime Sync
            </span>
          </div>

          {/* Opacity Slider */}
          <div className="space-y-2">
            <div className="flex items-center justify-between text-xs">
              <span className="font-semibold text-slate-300">Watermark Opacity:</span>
              <span className="font-mono text-teal-400 font-bold">{watermarkOpacity}%</span>
            </div>
            <input 
              type="range" 
              min="10" 
              max="40" 
              value={watermarkOpacity}
              onChange={(e) => setWatermarkOpacity(e.target.value)}
              className="w-full accent-teal-500 bg-slate-800 h-2 rounded-lg cursor-pointer"
            />
            <p className="text-[11px] text-slate-500">
              Optimal 18-22% remains readable on light and dark frames without distracting students.
            </p>
          </div>

          {/* Jump Interval */}
          <div className="space-y-2">
            <div className="flex items-center justify-between text-xs">
              <span className="font-semibold text-slate-300">Cartesian Jump Frequency:</span>
              <span className="font-mono text-teal-400 font-bold">Every {jumpInterval}s</span>
            </div>
            <select
              value={jumpInterval}
              onChange={(e) => setJumpInterval(e.target.value)}
              className="w-full px-3 py-2 rounded-lg bg-slate-900 border border-slate-700 text-white text-xs"
            >
              <option value="3">Every 3 Seconds (Aggressive)</option>
              <option value="5">Every 5 Seconds (Recommended Standard)</option>
              <option value="10">Every 10 Seconds (Relaxed)</option>
            </select>
          </div>

          {/* Watermark Preview Sandbox */}
          <div className="p-4 rounded-xl bg-slate-950 border border-slate-800 relative overflow-hidden h-28 flex items-center justify-center">
            <div className="absolute inset-0 bg-gradient-to-r from-slate-900 via-slate-800 to-slate-950 opacity-60"></div>
            <div 
              style={{ opacity: watermarkOpacity / 100 }}
              className="relative z-10 text-xs font-mono font-bold text-white tracking-widest text-center"
            >
              Adhnan M. | 98****1234 | HI-REG-2026
            </div>
            <span className="absolute bottom-1 right-2 text-[10px] text-slate-600 font-mono">
              Simulated Video Frame Preview
            </span>
          </div>

          {/* Anti-Screen Recording Toggles */}
          <div className="space-y-3 pt-2 border-t border-slate-800">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-xs font-bold text-white">Android FLAG_SECURE Enforcement</p>
                <p className="text-[11px] text-slate-400">Blocks screenshots & OS recordings (black screen)</p>
              </div>
              <input 
                type="checkbox" 
                checked={piracyEnforcement}
                onChange={() => setPiracyEnforcement(!piracyEnforcement)}
                className="w-4 h-4 rounded text-teal-500 focus:ring-teal-500 bg-slate-900 border-slate-700"
              />
            </div>

            <div className="flex items-center justify-between">
              <div>
                <p className="text-xs font-bold text-white">iOS AirPlay & Capture Observer</p>
                <p className="text-[11px] text-slate-400">Halts playback & covers UI if screen mirroring starts</p>
              </div>
              <input 
                type="checkbox" 
                checked={piracyEnforcement}
                onChange={() => setPiracyEnforcement(!piracyEnforcement)}
                className="w-4 h-4 rounded text-teal-500 focus:ring-teal-500 bg-slate-900 border-slate-700"
              />
            </div>
          </div>
        </div>

        {/* Live Device Heartbeats */}
        <div className="bg-[#0F172A] border border-slate-800 rounded-2xl p-6 space-y-6">
          <div className="flex items-center justify-between pb-3 border-b border-slate-800">
            <h4 className="text-sm font-bold text-white uppercase tracking-wider flex items-center gap-2">
              <Activity className="w-4 h-4 text-emerald-400" />
              Live Playback Heartbeats (60s)
            </h4>
            <span className="text-xs text-slate-400">
              {activeStreamingDevices.length} Connected
            </span>
          </div>

          <div className="space-y-3">
            {activeStreamingDevices.map(s => (
              <div 
                key={s.id} 
                className="p-3.5 rounded-xl bg-slate-900/80 border border-slate-800 flex items-center justify-between"
              >
                <div className="flex items-center gap-3">
                  <div className="w-8 h-8 rounded-lg bg-teal-500/10 border border-teal-500/30 flex items-center justify-center text-teal-300">
                    <Smartphone className="w-4 h-4" />
                  </div>
                  <div>
                    <p className="text-xs font-bold text-white">{s.name}</p>
                    <p className="text-[11px] text-slate-400 font-mono">
                      {s.activeDevice?.model} • IP: {s.activeDevice?.ip}
                    </p>
                  </div>
                </div>

                <div className="text-right">
                  <span className="inline-flex items-center gap-1 text-[11px] text-emerald-400 font-semibold">
                    <span className="w-1.5 h-1.5 rounded-full bg-emerald-400 animate-pulse"></span>
                    Heartbeat OK
                  </span>
                  <p className="text-[10px] text-slate-500 font-mono">
                    {s.batchName}
                  </p>
                </div>
              </div>
            ))}
          </div>

          {/* Recent Security Incidents */}
          <div className="pt-4 border-t border-slate-800 space-y-3">
            <h5 className="text-xs font-bold text-slate-300 uppercase tracking-wider">
              Recent Piracy & Proctoring Triggers
            </h5>
            <div className="space-y-2">
              {securityAlerts.map(alert => (
                <div 
                  key={alert.id}
                  className="p-3 rounded-xl bg-slate-950/60 border border-slate-800 text-xs space-y-1"
                >
                  <div className="flex items-center justify-between">
                    <span className="font-bold text-white">{alert.student} ({alert.roll})</span>
                    <span className="text-[10px] text-slate-500">{alert.time}</span>
                  </div>
                  <div className={`font-mono text-[11px] font-bold ${
                    alert.type === 'danger' ? 'text-rose-400' :
                    alert.type === 'warning' ? 'text-amber-400' : 'text-teal-400'
                  }`}>
                    {alert.event}
                  </div>
                  <p className="text-[11px] text-slate-400">{alert.details}</p>
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
