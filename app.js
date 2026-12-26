(() => {
  'use strict';

  const PATTERNS = [
    { id: 'steady',    name: 'Steady',    desc: 'Continuous beam',       key: '1', danger: false, icon: 'sun' },
    { id: 'strobe',    name: 'Strobe',    desc: 'Adjustable Hz flash',   key: '2', danger: true,  icon: 'zap' },
    { id: 'sos',       name: 'SOS',       desc: 'Morse ··· ─── ···',     key: '3', danger: false, icon: 'shield' },
    { id: 'beacon',    name: 'Beacon',    desc: 'Double marine pulse',   key: '4', danger: false, icon: 'radio' },
    { id: 'pulse',     name: 'Breathe',   desc: 'Smooth dimming wave',   key: '5', danger: false, icon: 'wave' },
    { id: 'candle',    name: 'Candle',    desc: 'Organic warm flicker',  key: '6', danger: false, icon: 'flame' },
    { id: 'emergency', name: 'Emergency', desc: 'Red / blue dual burst', key: '7', danger: true,  icon: 'siren' },
    { id: 'heartbeat', name: 'Heartbeat', desc: 'Lub-dub double pulse',  key: '8', danger: false, icon: 'heart' },
    { id: 'morse',     name: 'Morse',     desc: 'Custom text signal',    key: '9', danger: false, icon: 'code' },
    { id: 'custom',    name: 'Custom',    desc: '16-step beat sequence', key: '0', danger: false, icon: 'grid' },
  ];

  const LIGHT_MODES = [
    { id: 'white',  name: 'Pure White',  hex: '#f8fafc', desc: '6500K' },
    { id: 'warm',   name: 'Warm Lamp',   hex: '#ffd9a8', desc: '3200K' },
    { id: 'candle', name: 'Amber Glow',  hex: '#ff942e', desc: '2000K' },
    { id: 'red',    name: 'Night Red',   hex: '#dc2626', desc: 'Night vision' },
    { id: 'amber',  name: 'Hazard',      hex: '#f59e0b', desc: 'Fog signal' },
    { id: 'blue',   name: 'Ocean Blue',  hex: '#3b82f6', desc: 'Calm wash' },
    { id: 'green',  name: 'Trail Green', hex: '#22c55e', desc: 'Map reading' },
    { id: 'custom', name: 'Custom',      hex: '#ff7a33', desc: 'Any tint' },
  ];

  const MORSE_MAP = {
    A: '.-', B: '-...', C: '-.-.', D: '-..', E: '.', F: '..-.',
    G: '--.', H: '....', I: '..', J: '.---', K: '-.-', L: '.-..',
    M: '--', N: '-.', O: '---', P: '.--.', Q: '--.-', R: '.-.',
    S: '...', T: '-', U: '..-', V: '...-', W: '.--', X: '-..-',
    Y: '-.--', Z: '--..',
    '0': '-----', '1': '.----', '2': '..---', '3': '...--', '4': '....-',
    '5': '.....', '6': '-....', '7': '--...', '8': '---..', '9': '----.',
    '.': '.-.-.-', ',': '--..--', '?': '..--..', '/': '-..-.',
    '-': '-....-', '@': '.--.-.',
  };

  const SEQ_PRESETS = {
    double:  [1,0,1,0,0,0,0,0,1,0,1,0,0,0,0,0].map(Boolean),
    ramp:    [1,0,0,0,1,0,0,1,0,1,0,1,1,1,0,0].map(Boolean),
    beacon3: [1,0,1,0,1,0,0,0,0,0,0,0,0,0,0,0].map(Boolean),
  };

  const ICONS = {
    sun:    '<circle cx="12" cy="12" r="4"/><path d="M12 2v2"/><path d="M12 20v2"/><path d="m4.93 4.93 1.41 1.41"/><path d="m17.66 17.66 1.41 1.41"/><path d="M2 12h2"/><path d="M20 12h2"/>',
    zap:    '<polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"/>',
    shield: '<path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/><path d="M12 8v4"/><path d="M12 16h.01"/>',
    radio:  '<circle cx="12" cy="12" r="2"/><path d="M16.24 7.76a6 6 0 0 1 0 8.49"/><path d="M7.76 16.24a6 6 0 0 1 0-8.49"/><path d="M19.07 4.93a10 10 0 0 1 0 14.14"/><path d="M4.93 19.07a10 10 0 0 1 0-14.14"/>',
    wave:   '<path d="M2 12c2-6 5-6 7 0s5 6 7 0 4-6 6 0"/>',
    flame:  '<path d="M8.5 14.5A2.5 2.5 0 0 0 11 12c0-1.38-.5-2-1-3-1.072-2.143-.224-4.054 2-6 .5 2.5 2 4.9 4 6.5 2 1.6 3 3.5 3 5.5a7 7 0 1 1-14 0c0-1.153.433-2.294 1-3a2.5 2.5 0 0 0 2.5 2.5z"/>',
    siren:  '<path d="M7 12a5 5 0 0 1 10 0v6H7z"/><path d="M5 20a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2v1H5z"/><path d="M12 2v2"/><path d="m4.9 4.9 1.4 1.4"/><path d="m19.1 4.9-1.4 1.4"/>',
    heart:  '<path d="M19 14c1.49-1.46 3-3.21 3-5.5A5.5 5.5 0 0 0 16.5 3c-1.76 0-3 .5-4.5 2-1.5-1.5-2.74-2-4.5-2A5.5 5.5 0 0 0 2 8.5c0 2.3 1.5 4.05 3 5.5l7 7Z"/>',
    code:   '<circle cx="6" cy="12" r="2"/><line x1="11" y1="12" x2="17" y2="12"/><circle cx="20" cy="12" r="1.5"/>',
    grid:   '<rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/>',
  };

  function escapeHtml(str) {
    return String(str).replace(/[&<>"']/g, (ch) => (
      { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[ch]
    ));
  }

  const STORAGE_KEY = 'lumen_flashlight_v1';
  function loadSaved() {
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      return raw ? JSON.parse(raw) : {};
    } catch { return {}; }
  }
  function persistState() {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify({
        outputMode: state.outputMode,
        lightMode: state.lightMode,
        customHex: state.customHex,
        colorTemp: state.colorTemp,
        brightness: state.brightness,
        morseText: state.morseText,
        morseWpm: state.morseWpm,
        customSteps: state.customSteps,
        customStepMs: state.customStepMs,
        savedPresets: state.savedPresets,
        wakeLockEnabled: state.wakeLockEnabled,
      }));
    } catch { /* ignore */ }
  }

  const isIOS = /iPad|iPhone|iPod/.test(navigator.userAgent) ||
    (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1);

  const saved = loadSaved();
  const state = {
    isOn: false,
    isMomentary: false,
    outputMode: isIOS && (!saved.outputMode || saved.outputMode === 'auto')
      ? 'screen'
      : (saved.outputMode || 'auto'),
    pattern: 'steady',
    lightMode: saved.lightMode || 'white',
    customHex: saved.customHex || '#ff7a33',
    colorTemp: typeof saved.colorTemp === 'number' ? saved.colorTemp : 6500,
    brightness: typeof saved.brightness === 'number' ? saved.brightness : 0.85,
    strobeHz: 2.5,
    rateMultiplier: 1.0,
    morseText: saved.morseText || 'HELP',
    morseWpm: typeof saved.morseWpm === 'number' ? saved.morseWpm : 10,
    customSteps: Array.isArray(saved.customSteps) && saved.customSteps.length === 16
      ? saved.customSteps
      : [...SEQ_PRESETS.double],
    customStepMs: typeof saved.customStepMs === 'number' ? saved.customStepMs : 140,
    savedPresets: Array.isArray(saved.savedPresets) ? saved.savedPresets : [],
    autoOffMinutes: 0,
    autoOffDeadline: 0,
    audioEnabled: false,
    wakeLockEnabled: saved.wakeLockEnabled !== false,
    highFreqAllowed: false,
    activeTab: 'patterns',
    fullscreenOpen: false,
    hudVisible: true,
  };

  let mediaStream = null;
  let videoTrack = null;
  let torchSupported = isIOS ? false : null;
  let torchBusy = false;
  let desiredLedOn = false;
  let appliedLedOn = false;
  let lastTorchToggleAt = 0;
  let wakeLockSentinel = null;
  let noticeDismissed = false;
  let deferredInstallPrompt = null;

  let runStartMs = performance.now();
  let rafId = null;
  let audioCtx = null;
  let audioOsc = null;
  let audioGain = null;
  let audioIsSounding = false;
  let lastSamplePushAt = 0;
  let lastMorseActiveChar = -1;
  let lastPlayheadStep = -1;
  const waveBuffer = new Array(120).fill({ level: 0, color: '#94a3b8' });

  const $ = (id) => document.getElementById(id);
  const els = {
    installBtn: $('installBtn'),
    screenLamp: $('screenLamp'),
    screenLampHud: $('screenLampHud'),
    lampStatusLabel: $('lampStatusLabel'),
    lampPatternBtn: $('lampPatternBtn'),
    lampPowerBtn: $('lampPowerBtn'),
    lampExitBtn: $('lampExitBtn'),
    lampSwatches: $('lampSwatches'),
    capabilityNotice: $('capabilityNotice'),
    capabilityText: $('capabilityText'),
    dismissNoticeBtn: $('dismissNoticeBtn'),
    safetyBanner: $('safetyBanner'),
    safetyText: $('safetyText'),
    safetyConfirmBtn: $('safetyConfirmBtn'),
    emitterBloom: $('emitterBloom'),
    emitterGlass: $('emitterGlass'),
    emitterLedDie: $('emitterLedDie'),
    emitterIconWrap: $('emitterIconWrap'),
    powerBtn: $('powerBtn'),
    powerBtnLabel: $('powerBtnLabel'),
    ledDot: $('ledDot'),
    ledChipText: $('ledChipText'),
    timerChip: $('timerChip'),
    activePatternReadout: $('activePatternReadout'),
    activeModeReadout: $('activeModeReadout'),
    momentaryBtn: $('momentaryBtn'),
    fullscreenBtn: $('fullscreenBtn'),
    sosQuickBtn: $('sosQuickBtn'),
    brightnessSlider: $('brightnessSlider'),
    brightnessVal: $('brightnessVal'),
    speedLabel: $('speedLabel'),
    speedSlider: $('speedSlider'),
    speedVal: $('speedVal'),
    speedHint: $('speedHint'),
    waveBadge: $('waveBadge'),
    waveCanvas: $('waveCanvas'),
    patternGrid: $('patternGrid'),
    modeGrid: $('modeGrid'),
    kelvinSlider: $('kelvinSlider'),
    kelvinVal: $('kelvinVal'),
    customColorInput: $('customColorInput'),
    customHexLabel: $('customHexLabel'),
    morseInput: $('morseInput'),
    morseClearBtn: $('morseClearBtn'),
    morseTransmitBtn: $('morseTransmitBtn'),
    morseWpmSlider: $('morseWpmSlider'),
    morseWpmVal: $('morseWpmVal'),
    morseRibbon: $('morseRibbon'),
    morseActiveReadout: $('morseActiveReadout'),
    seqGrid: $('seqGrid'),
    stepMsSlider: $('stepMsSlider'),
    stepMsVal: $('stepMsVal'),
    seqClearBtn: $('seqClearBtn'),
    customPlayBtn: $('customPlayBtn'),
    savePatternName: $('savePatternName'),
    savePatternBtn: $('savePatternBtn'),
    savedPatternsWrap: $('savedPatternsWrap'),
    savedPatternsList: $('savedPatternsList'),
    timerStatusText: $('timerStatusText'),
    audioToggleBtn: $('audioToggleBtn'),
    wakeLockToggleBtn: $('wakeLockToggleBtn'),
    compatTorch: $('compatTorch'),
    compatWake: $('compatWake'),
    compatAudio: $('compatAudio'),
  };

  function kelvinToHex(kelvin) {
    const temp = kelvin / 100;
    let r, g, b;
    if (temp <= 66) {
      r = 255;
      g = 99.4708025861 * Math.log(temp) - 161.1195681661;
      b = temp <= 19 ? 0 : 138.5177312231 * Math.log(temp - 10) - 305.0447927307;
    } else {
      r = 329.698727446 * Math.pow(temp - 60, -0.1332047592);
      g = 288.1221695283 * Math.pow(temp - 60, -0.0755148492);
      b = 255;
    }
    const clamp = (n) => Math.max(0, Math.min(255, Math.round(n)));
    return '#' + [clamp(r), clamp(g), clamp(b)].map((v) => v.toString(16).padStart(2, '0')).join('');
  }

  function hexToRgb(hex) {
    const clean = hex.replace('#', '');
    const n = parseInt(clean.length === 3 ? clean.replace(/(.)/g, '$1$1') : clean, 16);
    return { r: (n >> 16) & 255, g: (n >> 8) & 255, b: n & 255 };
  }

  function getBaseColorHex() {
    if (state.lightMode === 'white') return kelvinToHex(state.colorTemp);
    if (state.lightMode === 'custom') return state.customHex;
    const mode = LIGHT_MODES.find((m) => m.id === state.lightMode);
    return mode ? mode.hex : '#f8fafc';
  }

  function getActiveModeLabel() {
    if (state.lightMode === 'white') return `White ${state.colorTemp}K`;
    if (state.lightMode === 'custom') return `Custom ${state.customHex.toUpperCase()}`;
    const m = LIGHT_MODES.find((x) => x.id === state.lightMode);
    return m ? m.name : 'White';
  }

  function compileMorse(text) {
    const clean = (text || '').toUpperCase().replace(/[^A-Z0-9.,?/@\- ]/g, '').trim();
    if (!clean) return { events: [], totalUnits: 1, chars: [] };
    const events = [];
    const chars = [];
    let cursor = 0;

    for (let i = 0; i < clean.length; i++) {
      const ch = clean[i];
      if (ch === ' ') {
        chars.push({ ch: ' ', code: '', start: cursor, end: cursor + 4, idx: i });
        cursor += 4;
        continue;
      }
      const code = MORSE_MAP[ch];
      if (!code) continue;
      const start = cursor;
      for (let j = 0; j < code.length; j++) {
        const sym = code[j];
        const dur = sym === '-' ? 3 : 1;
        events.push({ start: cursor, end: cursor + dur, charIdx: i, ch, sym });
        cursor += dur;
        if (j < code.length - 1) cursor += 1;
      }
      chars.push({ ch, code, start, end: cursor, idx: i });
      cursor += 3;
    }
    cursor += 4;
    return { events, totalUnits: Math.max(1, cursor), chars };
  }

  let compiledMorse = compileMorse(state.morseText);
  const compiledSOS = compileMorse('SOS');

  function needsSafetyConfirm() {
    if (state.highFreqAllowed) return false;
    if (state.pattern === 'emergency') return true;
    if (state.pattern === 'strobe' && state.strobeHz >= 3) return true;
    return false;
  }

  function evaluateMorse(timeline, elapsedMs, wpm, prefix) {
    const unitMs = 1200 / Math.max(4, wpm);
    const totalMs = timeline.totalUnits * unitMs;
    const unitPos = (elapsedMs % totalMs) / unitMs;
    let hit = null;
    for (let i = 0; i < timeline.events.length; i++) {
      const ev = timeline.events[i];
      if (unitPos >= ev.start && unitPos < ev.end) { hit = ev; break; }
    }
    let activeCharIdx = -1;
    for (let i = 0; i < timeline.chars.length; i++) {
      const c = timeline.chars[i];
      if (unitPos >= c.start && unitPos < c.end) { activeCharIdx = i; break; }
    }
    return {
      level: hit ? 1 : 0,
      ledOn: Boolean(hit),
      color: null,
      label: hit ? `${prefix} · ${hit.ch} [${hit.sym === '-' ? '—' : '·'}]` : `${prefix} · GAP`,
      meta: { activeCharIdx, sym: hit ? hit.sym : '' },
    };
  }

  function sampleSignal(elapsedMs) {
    if (state.isMomentary) return { level: 1, ledOn: true, color: null, label: 'FLASH HOLD', meta: {} };
    if (!state.isOn) return { level: 0, ledOn: false, color: null, label: 'IDLE', meta: {} };

    switch (state.pattern) {
      case 'steady':
        return { level: 1, ledOn: true, color: null, label: 'STEADY ON', meta: {} };
      case 'strobe': {
        const period = 1000 / Math.max(0.5, state.strobeHz);
        const on = ((elapsedMs % period) / period) < 0.36;
        return { level: on ? 1 : 0, ledOn: on, color: null, label: `${state.strobeHz.toFixed(1)} Hz`, meta: {} };
      }
      case 'sos':
        return evaluateMorse(compiledSOS, elapsedMs, Math.round(10 * state.rateMultiplier), 'SOS');
      case 'morse':
        if (!compiledMorse.events.length) return { level: 0.25, ledOn: false, color: null, label: 'NO TEXT', meta: { activeCharIdx: -1 } };
        return evaluateMorse(compiledMorse, elapsedMs, state.morseWpm, 'MORSE');
      case 'beacon': {
        const period = 2200 / state.rateMultiplier;
        const t = elapsedMs % period;
        const on = (t < 110 / state.rateMultiplier) || (t >= 230 / state.rateMultiplier && t < 340 / state.rateMultiplier);
        return { level: on ? 1 : 0, ledOn: on, color: null, label: on ? 'BEACON PULSE' : 'BEACON REST', meta: {} };
      }
      case 'pulse': {
        const period = 2800 / state.rateMultiplier;
        const phase = (elapsedMs % period) / period;
        const level = 0.08 + 0.92 * Math.pow(0.5 - 0.5 * Math.cos(phase * Math.PI * 2), 1.35);
        return { level, ledOn: level > 0.52, color: null, label: `BREATHE ${Math.round(level * 100)}%`, meta: {} };
      }
      case 'candle': {
        const s = elapsedMs / 1000;
        const level = Math.max(0.35, Math.min(1,
          0.74 + 0.12 * Math.sin(s * 7.3) + 0.08 * Math.sin(s * 13.7 + 1.2) +
          0.05 * Math.sin(s * 23.1 + 0.4) + 0.04 * Math.cos(s * 31.4)
        ));
        const warmHex = level > 0.8 ? '#ffc266' : level > 0.62 ? '#ff9d3b' : '#ff7b1c';
        return {
          level,
          ledOn: level > 0.55,
          color: ['white', 'warm', 'candle'].includes(state.lightMode) ? warmHex : null,
          label: 'FLAME FLICKER',
          meta: {},
        };
      }
      case 'emergency': {
        const period = 920 / state.rateMultiplier;
        const t = (elapsedMs % period) / period;
        let on = false;
        let color = '#ef4444';
        let side = 'RED';
        if (t < 0.42) {
          const l = t / 0.42;
          on = l < 0.22 || (l >= 0.38 && l < 0.6) || (l >= 0.76 && l < 0.98);
        } else if (t >= 0.50 && t < 0.92) {
          const l = (t - 0.50) / 0.42;
          on = l < 0.22 || (l >= 0.38 && l < 0.6) || (l >= 0.76 && l < 0.98);
          color = '#3b82f6';
          side = 'BLUE';
        }
        return { level: on ? 1 : 0, ledOn: on, color, label: on ? `ALERT · ${side}` : 'ALERT · GAP', meta: {} };
      }
      case 'heartbeat': {
        const period = 1150 / state.rateMultiplier;
        const p = (elapsedMs % period) / period;
        let level = 0.04;
        if (p < 0.11) level = Math.sin((p / 0.11) * Math.PI);
        else if (p >= 0.19 && p < 0.31) level = 0.86 * Math.sin(((p - 0.19) / 0.12) * Math.PI);
        else if (p >= 0.31 && p < 0.55) level = 0.12 * Math.exp(-(p - 0.31) * 14);
        return { level, ledOn: level > 0.42, color: null, label: level > 0.42 ? 'PULSE' : 'REST', meta: {} };
      }
      case 'custom': {
        const step = Math.floor(elapsedMs / state.customStepMs) % 16;
        const on = Boolean(state.customSteps[step]);
        return { level: on ? 1 : 0, ledOn: on, color: null, label: `STEP ${String(step + 1).padStart(2, '0')}/16`, meta: { step } };
      }
      default:
        return { level: 1, ledOn: true, color: null, label: 'ON', meta: {} };
    }
  }

  function showNotice(msg) {
    if (noticeDismissed) return;
    els.capabilityText.textContent = msg;
    els.capabilityNotice.classList.remove('hidden');
  }

  function wantsHardwareTorch() {
    if (isIOS && state.outputMode === 'auto') return false;
    return state.outputMode === 'torch' || state.outputMode === 'both' || state.outputMode === 'auto';
  }

  async function acquireTorchStream() {
    if (videoTrack) return true;
    if (isIOS) {
      torchSupported = false;
      updateCompatLabels();
      if (state.outputMode === 'torch' || state.outputMode === 'both') {
        showNotice('iPhone Safari does not allow web apps to access the rear camera LED flash. Screen Lamp works with every color and pattern — turn up display brightness for max output.');
      }
      return false;
    }
    if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) {
      torchSupported = false;
      updateCompatLabels();
      if (state.outputMode === 'torch') {
        showNotice('Camera LED torch API is unavailable in this browser. Using Screen Lamp and optical emitter.');
      }
      return false;
    }
    try {
      mediaStream = await navigator.mediaDevices.getUserMedia({
        video: { facingMode: { ideal: 'environment' } },
        audio: false,
      });
      const track = mediaStream.getVideoTracks()[0];
      const caps = typeof track.getCapabilities === 'function' ? track.getCapabilities() : {};
      if (!caps || !caps.torch) {
        releaseTorchStream();
        torchSupported = false;
        updateCompatLabels();
        if (state.outputMode === 'torch' || state.outputMode === 'both') {
          showNotice('Rear hardware LED torch is not exposed on this device. Use Screen Lamp for full-screen illumination.');
        }
        return false;
      }
      videoTrack = track;
      torchSupported = true;
      updateCompatLabels();
      return true;
    } catch {
      torchSupported = false;
      updateCompatLabels();
      if (state.outputMode === 'torch') {
        showNotice('Camera permission declined or blocked. Running Screen Lamp and optical simulator instead.');
      }
      return false;
    }
  }

  function releaseTorchStream() {
    if (videoTrack && appliedLedOn) {
      try { videoTrack.applyConstraints({ advanced: [{ torch: false }] }).catch(() => {}); } catch {}
    }
    if (mediaStream) {
      mediaStream.getTracks().forEach((t) => t.stop());
      mediaStream = null;
    }
    videoTrack = null;
    appliedLedOn = false;
    desiredLedOn = false;
  }

  function syncHardwareTorch(targetOn) {
    desiredLedOn = Boolean(targetOn && wantsHardwareTorch());
    if (!videoTrack || torchBusy) return;
    const now = performance.now();
    if (desiredLedOn === appliedLedOn || now - lastTorchToggleAt < 45) return;
    torchBusy = true;
    lastTorchToggleAt = now;
    const nextVal = desiredLedOn;
    videoTrack.applyConstraints({ advanced: [{ torch: nextVal }] })
      .then(() => { appliedLedOn = nextVal; })
      .catch(() => {})
      .finally(() => { torchBusy = false; });
  }

  async function syncWakeLock() {
    const shouldHold = (state.isOn || state.fullscreenOpen) && state.wakeLockEnabled;
    if (!('wakeLock' in navigator)) return;
    if (shouldHold && !wakeLockSentinel) {
      try {
        wakeLockSentinel = await navigator.wakeLock.request('screen');
        wakeLockSentinel.addEventListener('release', () => { wakeLockSentinel = null; });
      } catch {}
    } else if (!shouldHold && wakeLockSentinel) {
      try { await wakeLockSentinel.release(); } catch {}
      wakeLockSentinel = null;
    }
  }

  function ensureAudio() {
    // Allow playback tone even with iPhone Silent switch flipped (iOS 17+)
    try {
      if (navigator.audioSession && navigator.audioSession.type !== 'playback') {
        navigator.audioSession.type = 'playback';
      }
    } catch {}
    if (audioCtx) {
      if (audioCtx.state === 'suspended') audioCtx.resume().catch(() => {});
      return true;
    }
    const AC = window.AudioContext || window.webkitAudioContext;
    if (!AC) return false;
    try {
      audioCtx = new AC();
      audioOsc = audioCtx.createOscillator();
      audioGain = audioCtx.createGain();
      audioOsc.type = 'sine';
      audioOsc.frequency.value = 680;
      audioGain.gain.value = 0;
      audioOsc.connect(audioGain);
      audioGain.connect(audioCtx.destination);
      audioOsc.start();
      if (audioCtx.state === 'suspended') audioCtx.resume().catch(() => {});
      return true;
    } catch { return false; }
  }

  function syncAudio(shouldSound) {
    if (!state.audioEnabled || !audioCtx || !audioGain) {
      if (audioIsSounding && audioCtx && audioGain) {
        audioGain.gain.setTargetAtTime(0, audioCtx.currentTime, 0.008);
        audioIsSounding = false;
      }
      return;
    }
    const active = shouldSound && (state.isOn || state.isMomentary);
    if (active !== audioIsSounding) {
      if (audioCtx.state === 'suspended') audioCtx.resume().catch(() => {});
      audioGain.gain.setTargetAtTime(active ? 0.08 : 0, audioCtx.currentTime, 0.006);
      audioIsSounding = active;
    }
  }

  function armAutoOff() {
    state.autoOffDeadline = (state.isOn && state.autoOffMinutes > 0)
      ? Date.now() + state.autoOffMinutes * 60 * 1000
      : 0;
    updateTimerUI();
  }

  function updateTimerUI() {
    if (state.autoOffMinutes === 0) {
      els.timerStatusText.textContent = 'Disabled';
      if (!state.isOn && !state.isMomentary) els.timerChip.textContent = 'READY';
      return;
    }
    if (!state.isOn || !state.autoOffDeadline) {
      els.timerStatusText.textContent = `Armed: ${state.autoOffMinutes}m`;
      els.timerChip.textContent = `${state.autoOffMinutes}m TIMER`;
      return;
    }
    const remMs = Math.max(0, state.autoOffDeadline - Date.now());
    if (remMs === 0) { setPower(false); return; }
    const sec = Math.ceil(remMs / 1000);
    const label = `${String(Math.floor(sec / 60)).padStart(2, '0')}:${String(sec % 60).padStart(2, '0')}`;
    els.timerStatusText.textContent = `${label} left`;
    els.timerChip.textContent = label;
  }

  function setPower(nextOn) {
    if (nextOn && needsSafetyConfirm()) {
      renderSafetyBanner();
      return;
    }
    state.isOn = nextOn;
    runStartMs = performance.now();
    if (nextOn) {
      if (state.audioEnabled) ensureAudio();
      if (wantsHardwareTorch() && state.outputMode !== 'screen') acquireTorchStream();
      armAutoOff();
    } else {
      state.autoOffDeadline = 0;
      syncHardwareTorch(false);
      if (!state.fullscreenOpen) releaseTorchStream();
    }
    syncWakeLock();
    renderControls();
    updateTimerUI();
  }

  function selectPattern(patternId) {
    state.pattern = patternId;
    runStartMs = performance.now();
    lastMorseActiveChar = -1;
    lastPlayheadStep = -1;
    updateSpeedControls();
    renderPatternCards();
    renderSafetyBanner();
    if (state.isOn && needsSafetyConfirm()) setPower(false);
    renderReadouts();
  }

  function setOutputMode(mode) {
    state.outputMode = mode;
    noticeDismissed = false;
    els.capabilityNotice.classList.add('hidden');
    if (isIOS && (mode === 'torch' || mode === 'both')) {
      showNotice('iPhone Safari blocks web apps from controlling the rear LED flash. Using Screen Lamp for full-screen color & patterns instead.');
    }
    if (mode === 'screen' || isIOS) releaseTorchStream();
    else if (state.isOn) acquireTorchStream();
    persistState();
    renderOutputTabs();
  }

  function renderEmitter(sig) {
    const baseHex = sig.color || getBaseColorHex();
    const { r, g, b } = hexToRgb(baseHex);
    const effLevel = Math.max(0, Math.min(1, sig.level * state.brightness));
    const active = state.isOn || state.isMomentary;

    els.emitterBloom.style.opacity = active ? (effLevel * 0.62).toFixed(3) : '0';
    els.emitterBloom.style.background = `radial-gradient(circle at 50% 44%, rgba(${r},${g},${b},0.86) 0%, rgba(${r},${g},${b},0.22) 34%, transparent 66%)`;
    els.emitterLedDie.style.opacity = active ? (0.14 + effLevel * 0.86).toFixed(3) : '0';
    els.emitterLedDie.style.background = `radial-gradient(circle at 50% 48%, #ffffff 0%, rgb(${r},${g},${b}) 48%, rgba(${r},${g},${b},0.65) 100%)`;
    els.emitterGlass.style.boxShadow = active && effLevel > 0.05
      ? `0 0 ${Math.round(18 + effLevel * 44)}px rgba(${r},${g},${b},${(0.32 + effLevel * 0.55).toFixed(2)}), inset 0 0 18px rgba(255,255,255,${(effLevel * 0.45).toFixed(2)})`
      : 'inset 0 3px 12px rgba(0, 0, 0, 0.8), 0 0 0 3px rgba(0, 0, 0, 0.45)';

    const luminance = (0.299 * r + 0.587 * g + 0.114 * b) / 255;
    els.emitterIconWrap.style.color = (active && effLevel > 0.45 && luminance > 0.45) ? '#0f172a' : 'rgba(248, 250, 252, 0.92)';

    if (state.fullscreenOpen) {
      els.screenLamp.style.backgroundColor = active
        ? `rgb(${Math.round(r * effLevel)}, ${Math.round(g * effLevel)}, ${Math.round(b * effLevel)})`
        : '#050608';
      const patObj = PATTERNS.find((p) => p.id === state.pattern);
      els.lampStatusLabel.textContent = `${active ? patObj.name : 'Off'} · ${getActiveModeLabel()} · ${Math.round(effLevel * 100)}%`;
    }

    if (active) {
      els.ledDot.style.backgroundColor = sig.ledOn ? '#22c55e' : '#eab308';
      els.ledChipText.textContent = videoTrack
        ? (appliedLedOn ? 'LED ON' : 'LED PULSE')
        : (state.outputMode === 'screen' ? 'SCREEN' : 'SIMULATOR');
      if (state.autoOffMinutes === 0) els.timerChip.textContent = sig.label;
    } else {
      els.ledDot.style.backgroundColor = '#64748b';
      els.ledChipText.textContent = videoTrack ? 'LED READY' : 'Standby';
      if (state.autoOffMinutes === 0) els.timerChip.textContent = 'READY';
    }

    els.waveBadge.textContent = `${Math.round(effLevel * 100)}% · ${sig.label}`;

    if (state.pattern === 'morse' && active) {
      const idx = sig.meta.activeCharIdx;
      if (idx !== lastMorseActiveChar) {
        lastMorseActiveChar = idx;
        els.morseRibbon.querySelectorAll('.morse-char').forEach((n, i) => n.classList.toggle('active-char', i === idx));
        const info = compiledMorse.chars[idx];
        els.morseActiveReadout.textContent = info
          ? (info.ch === ' ' ? 'WORD GAP' : `${info.ch} (${info.code})`)
          : 'Loop gap';
      }
    }

    if (state.pattern === 'custom' && active) {
      const step = sig.meta.step;
      if (step !== lastPlayheadStep) {
        lastPlayheadStep = step;
        els.seqGrid.querySelectorAll('.seq-pad').forEach((p, i) => p.classList.toggle('playhead', i === step));
      }
    } else if (lastPlayheadStep !== -1) {
      lastPlayheadStep = -1;
      els.seqGrid.querySelectorAll('.seq-pad').forEach((p) => p.classList.remove('playhead'));
    }
  }

  function drawWaveform() {
    const canvas = els.waveCanvas;
    const rect = canvas.getBoundingClientRect();
    if (!rect.width || !rect.height) return;
    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    const targetW = Math.round(rect.width * dpr);
    const targetH = Math.round(rect.height * dpr);
    if (canvas.width !== targetW || canvas.height !== targetH) {
      canvas.width = targetW;
      canvas.height = targetH;
    }
    const ctx = canvas.getContext('2d');
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);

    const cs = getComputedStyle(document.documentElement);
    const bg = cs.getPropertyValue('--surface-sunken').trim() || '#0f1117';
    const border = cs.getPropertyValue('--border').trim() || 'rgba(255,255,255,0.1)';
    const muted = cs.getPropertyValue('--text-muted').trim() || '#9aa3b2';

    const w = rect.width;
    const h = rect.height;
    ctx.fillStyle = bg;
    ctx.fillRect(0, 0, w, h);

    ctx.strokeStyle = border;
    ctx.lineWidth = 1;
    ctx.setLineDash([3, 4]);
    for (const f of [0.25, 0.5, 0.75]) {
      const y = Math.round(h * f) + 0.5;
      ctx.beginPath();
      ctx.moveTo(0, y);
      ctx.lineTo(w, y);
      ctx.stroke();
    }
    ctx.setLineDash([]);

    const pad = 10;
    const plotH = h - pad * 2;
    const stepX = w / (waveBuffer.length - 1);
    ctx.lineWidth = 2;
    ctx.lineJoin = 'round';
    ctx.lineCap = 'round';

    for (let i = 1; i < waveBuffer.length; i++) {
      const prev = waveBuffer[i - 1];
      const curr = waveBuffer[i];
      const x1 = (i - 1) * stepX;
      const y1 = pad + plotH * (1 - prev.level);
      const x2 = i * stepX;
      const y2 = pad + plotH * (1 - curr.level);

      if (curr.level > 0.01) {
        const { r, g, b } = hexToRgb(curr.color);
        ctx.fillStyle = `rgba(${r},${g},${b},0.18)`;
        ctx.beginPath();
        ctx.moveTo(x1, h - pad);
        ctx.lineTo(x1, y1);
        ctx.lineTo(x2, y2);
        ctx.lineTo(x2, h - pad);
        ctx.closePath();
        ctx.fill();
      }
      ctx.strokeStyle = curr.level > 0.02 ? curr.color : muted;
      ctx.beginPath();
      ctx.moveTo(x1, y1);
      ctx.lineTo(x2, y2);
      ctx.stroke();
    }
  }

  function tick(now) {
    const sig = sampleSignal(now - runStartMs);
    if (state.isOn || state.isMomentary) {
      syncHardwareTorch(sig.ledOn);
      syncAudio(sig.ledOn || (state.pattern === 'pulse' && sig.level > 0.65));
    } else {
      syncHardwareTorch(false);
      syncAudio(false);
    }
    renderEmitter(sig);

    if (now - lastSamplePushAt >= 33) {
      lastSamplePushAt = now;
      const activeColor = sig.color || getBaseColorHex();
      const prefersLight = window.matchMedia && window.matchMedia('(prefers-color-scheme: light)').matches;
      const plotColor = (activeColor.toLowerCase() === '#f8fafc' || activeColor.toLowerCase() === '#ffffff') && prefersLight
        ? '#d97706'
        : activeColor;
      waveBuffer.shift();
      waveBuffer.push({
        level: (state.isOn || state.isMomentary) ? sig.level * state.brightness : 0,
        color: plotColor,
      });
      drawWaveform();
      if (state.autoOffDeadline > 0) updateTimerUI();
    }
    rafId = requestAnimationFrame(tick);
  }

  function renderOutputTabs() {
    document.querySelectorAll('.output-tab').forEach((btn) => {
      const active = btn.dataset.output === state.outputMode;
      btn.setAttribute('aria-selected', String(active));
      btn.classList.toggle('active', active);
    });
  }

  function renderDeckTabs() {
    document.querySelectorAll('.deck-tab').forEach((btn) => {
      const active = btn.dataset.tab === state.activeTab;
      btn.setAttribute('aria-selected', String(active));
      btn.classList.toggle('active', active);
    });
    document.querySelectorAll('.deck-panel').forEach((p) => {
      p.classList.toggle('hidden', p.id !== `tab-${state.activeTab}`);
    });
  }

  function renderPatternCards() {
    els.patternGrid.innerHTML = PATTERNS.map((p) => {
      const active = state.pattern === p.id;
      const badge = p.danger
        ? `<span class="pattern-badge">Flash${p.key ? ` · ${p.key}` : ''}</span>`
        : (p.key ? `<span class="mono muted">${p.key}</span>` : '');
      if (p.id === 'custom') {
        return `
          <button type="button" data-pattern="${p.id}" class="pattern-card span-full ${active ? 'active' : ''}">
            <div class="pattern-meta">
              <div class="pattern-icon">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${ICONS[p.icon]}</svg>
              </div>
              <div>
                <div class="pattern-name">${p.name} Pattern</div>
                <div class="pattern-desc">${p.desc} — tap pads in Custom Beat to edit</div>
              </div>
            </div>
            <span class="mono muted" style="flex-shrink:0;">0</span>
          </button>
        `;
      }
      return `
        <button type="button" data-pattern="${p.id}" class="pattern-card ${active ? 'active' : ''}">
          <div class="pattern-top">
            <div class="pattern-icon">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${ICONS[p.icon]}</svg>
            </div>
            ${badge}
          </div>
          <div class="pattern-name">${p.name}</div>
          <div class="pattern-desc">${p.desc}</div>
        </button>
      `;
    }).join('');
    els.patternGrid.querySelectorAll('.pattern-card').forEach((c) => {
      c.addEventListener('click', () => selectPattern(c.dataset.pattern));
    });
  }

  function renderModeCards() {
    els.modeGrid.innerHTML = LIGHT_MODES.map((m) => {
      const swatch = m.id === 'custom' ? state.customHex : (m.id === 'white' ? kelvinToHex(state.colorTemp) : m.hex);
      return `
        <button type="button" data-mode="${m.id}" class="mode-card ${state.lightMode === m.id ? 'active' : ''}">
          <div class="swatch" style="background:${swatch}"></div>
          <div style="font-size:12px;font-weight:650;">${m.name}</div>
          <div class="muted">${m.desc}</div>
        </button>
      `;
    }).join('');
    els.modeGrid.querySelectorAll('.mode-card').forEach((c) => {
      c.addEventListener('click', () => {
        state.lightMode = c.dataset.mode;
        persistState();
        renderModeCards();
        renderReadouts();
      });
    });
  }

  function renderMorseRibbon() {
    if (!compiledMorse.chars.length) {
      els.morseRibbon.innerHTML = '<span class="muted" style="align-self:center;">Enter letters or numbers to generate Morse code timing.</span>';
      els.morseActiveReadout.textContent = 'Empty';
      return;
    }
    els.morseRibbon.innerHTML = compiledMorse.chars.map((c) => {
      if (c.ch === ' ') return '<div class="morse-char mono muted" style="border-style:dashed;justify-content:center;">␣</div>';
      return `
        <div class="morse-char">
          <span class="mono" style="font-weight:700;font-size:12px;">${escapeHtml(c.ch)}</span>
          <span class="mono sym">${c.code.replace(/\./g, '·').replace(/-/g, '—')}</span>
        </div>
      `;
    }).join('');
  }

  function renderSeqGrid() {
    els.seqGrid.innerHTML = state.customSteps.map((on, i) => `
      <button type="button" data-step="${i}" aria-pressed="${on}" class="seq-pad mono ${on ? 'on' : ''}">
        <span>${String(i + 1).padStart(2, '0')}</span>
        <span class="seq-dot"></span>
      </button>
    `).join('');
    els.seqGrid.querySelectorAll('.seq-pad').forEach((pad) => {
      pad.addEventListener('click', () => {
        const idx = Number(pad.dataset.step);
        state.customSteps[idx] = !state.customSteps[idx];
        persistState();
        renderSeqGrid();
      });
    });
  }

  function renderSavedPresets() {
    if (!state.savedPresets.length) {
      els.savedPatternsWrap.classList.add('hidden');
      return;
    }
    els.savedPatternsWrap.classList.remove('hidden');
    els.savedPatternsList.innerHTML = state.savedPresets.map((p, idx) => `
      <div class="saved-pill">
        <button type="button" data-load-preset="${idx}">${escapeHtml(p.name)}</button>
        <button type="button" data-del-preset="${idx}" aria-label="Delete ${escapeHtml(p.name)}">×</button>
      </div>
    `).join('');
    els.savedPatternsList.querySelectorAll('[data-load-preset]').forEach((b) => {
      b.addEventListener('click', () => {
        const preset = state.savedPresets[Number(b.dataset.loadPreset)];
        if (!preset) return;
        state.customSteps = [...preset.steps];
        state.customStepMs = preset.stepMs;
        els.stepMsSlider.value = String(preset.stepMs);
        renderSeqGrid();
        selectPattern('custom');
        persistState();
      });
    });
    els.savedPatternsList.querySelectorAll('[data-del-preset]').forEach((b) => {
      b.addEventListener('click', () => {
        state.savedPresets.splice(Number(b.dataset.delPreset), 1);
        persistState();
        renderSavedPresets();
      });
    });
  }

  function renderSafetyBanner() {
    if (needsSafetyConfirm()) {
      els.safetyText.textContent = state.pattern === 'emergency'
        ? 'Emergency alternates rapid red/blue flashes. Confirm if you are comfortable with flashing lights.'
        : `Strobe is set to ${state.strobeHz.toFixed(1)} Hz (rapid flashing). Confirm before starting.`;
      els.safetyBanner.classList.remove('hidden');
    } else {
      els.safetyBanner.classList.add('hidden');
    }
  }

  function updateSpeedControls() {
    if (state.pattern === 'steady') {
      els.speedLabel.textContent = 'Pattern Speed';
      els.speedSlider.disabled = true;
      els.speedVal.textContent = 'Steady';
      els.speedHint.textContent = 'Continuous beam output. Switch to Strobe, Beacon, Breathe, SOS, or Heartbeat to tune speed.';
    } else if (state.pattern === 'strobe') {
      els.speedLabel.textContent = 'Strobe Frequency';
      els.speedSlider.disabled = false;
      els.speedSlider.min = '0.5'; els.speedSlider.max = '12'; els.speedSlider.step = '0.5';
      els.speedSlider.value = String(state.strobeHz);
      els.speedVal.textContent = `${state.strobeHz.toFixed(1)} Hz (${Math.round(state.strobeHz * 60)} BPM)`;
      els.speedHint.textContent = state.strobeHz >= 3 ? 'Caution: frequencies ≥ 3 Hz flash rapidly.' : 'Gentle pulse below 3 Hz.';
    } else if (state.pattern === 'morse') {
      els.speedLabel.textContent = 'Morse Speed';
      els.speedSlider.disabled = false;
      els.speedSlider.min = '4'; els.speedSlider.max = '22'; els.speedSlider.step = '1';
      els.speedSlider.value = String(state.morseWpm);
      els.speedVal.textContent = `${state.morseWpm} WPM`;
      els.speedHint.textContent = `Each dot lasts ${Math.round(1200 / state.morseWpm)} ms (ITU 1:3:7 ratio).`;
    } else if (state.pattern === 'custom') {
      els.speedLabel.textContent = 'Step Tempo';
      els.speedSlider.disabled = false;
      els.speedSlider.min = '60'; els.speedSlider.max = '450'; els.speedSlider.step = '10';
      els.speedSlider.value = String(state.customStepMs);
      els.speedVal.textContent = `${state.customStepMs} ms / step`;
      els.speedHint.textContent = `${((16 * state.customStepMs) / 1000).toFixed(2)}s full 16-step loop.`;
    } else {
      els.speedLabel.textContent = 'Cycle Rate';
      els.speedSlider.disabled = false;
      els.speedSlider.min = '0.5'; els.speedSlider.max = '2.5'; els.speedSlider.step = '0.1';
      els.speedSlider.value = String(state.rateMultiplier);
      els.speedVal.textContent = `${state.rateMultiplier.toFixed(1)}× speed`;
      els.speedHint.textContent = 'Scales the timing cycle smoothly.';
    }
  }

  function renderReadouts() {
    const pat = PATTERNS.find((p) => p.id === state.pattern);
    els.activePatternReadout.textContent = pat ? `${pat.name} Beam` : 'Flashlight';
    els.activeModeReadout.textContent = `${getActiveModeLabel()} · ${Math.round(state.brightness * 100)}% output`;
    els.powerBtn.setAttribute('aria-pressed', String(state.isOn));
    els.powerBtnLabel.textContent = state.isOn ? 'On' : 'Off';
    els.lampPowerBtn.textContent = state.isOn ? 'Turn Off' : 'Turn On';
    els.sosQuickBtn.classList.toggle('sos-active', state.pattern === 'sos' && state.isOn);
    els.brightnessVal.textContent = `${Math.round(state.brightness * 100)}%`;
    els.kelvinVal.textContent = `${state.colorTemp}K · ${state.colorTemp < 3200 ? 'Warm' : state.colorTemp < 5000 ? 'Neutral' : 'Daylight'}`;
    els.customHexLabel.textContent = state.customHex.toUpperCase();
    els.morseWpmVal.textContent = `${state.morseWpm} WPM (${Math.round(1200 / state.morseWpm)}ms dot)`;
    els.stepMsVal.textContent = `${state.customStepMs} ms / step`;
  }

  function renderControls() {
    renderOutputTabs();
    renderDeckTabs();
    renderPatternCards();
    renderModeCards();
    renderMorseRibbon();
    renderSeqGrid();
    renderSavedPresets();
    updateSpeedControls();
    renderSafetyBanner();
    renderReadouts();

    document.querySelectorAll('.timer-btn').forEach((btn) => {
      btn.classList.toggle('primary', Number(btn.dataset.timer) === state.autoOffMinutes);
    });
    els.audioToggleBtn.setAttribute('aria-pressed', String(state.audioEnabled));
    els.audioToggleBtn.textContent = state.audioEnabled ? 'On' : 'Off';
    els.audioToggleBtn.classList.toggle('primary', state.audioEnabled);

    els.wakeLockToggleBtn.setAttribute('aria-pressed', String(state.wakeLockEnabled));
    els.wakeLockToggleBtn.textContent = state.wakeLockEnabled ? 'On' : 'Off';
    els.wakeLockToggleBtn.classList.toggle('primary', state.wakeLockEnabled);
  }

  function updateCompatLabels() {
    const hasMedia = Boolean(navigator.mediaDevices && navigator.mediaDevices.getUserMedia);
    if (isIOS) {
      els.compatTorch.textContent = 'iOS uses Screen Lamp';
    } else {
      els.compatTorch.textContent = torchSupported === true ? 'Available' : (torchSupported === false ? 'Fallback (Screen)' : (hasMedia ? 'Tap LED to test' : 'Not supported'));
    }
    els.compatWake.textContent = 'wakeLock' in navigator ? 'Available' : 'Not supported';
    els.compatAudio.textContent = (window.AudioContext || window.webkitAudioContext) ? 'Available' : 'Not supported';
  }

  const LAMP_QUICK_MODES = ['white', 'warm', 'red', 'amber', 'blue', 'green'];
  const LAMP_QUICK_PATTERNS = ['steady', 'pulse', 'candle', 'beacon', 'sos', 'heartbeat'];

  function renderLampSwatches() {
    if (!els.lampSwatches) return;
    els.lampSwatches.innerHTML = LAMP_QUICK_MODES.map((id) => {
      const m = LIGHT_MODES.find((x) => x.id === id);
      if (!m) return '';
      const active = state.lightMode === id;
      return `<button type="button" data-lamp-mode="${id}" class="lamp-swatch ${active ? 'active' : ''}" style="background:${m.hex}" aria-label="${m.name}"></button>`;
    }).join('');
    els.lampSwatches.querySelectorAll('.lamp-swatch').forEach((btn) => {
      btn.addEventListener('click', (e) => {
        e.stopPropagation();
        state.lightMode = btn.dataset.lampMode;
        persistState();
        renderModeCards();
        renderLampSwatches();
        renderReadouts();
      });
    });
  }

  function openScreenLamp() {
    state.fullscreenOpen = true;
    state.hudVisible = true;
    renderLampSwatches();
    els.screenLamp.classList.add('active');
    els.screenLamp.setAttribute('aria-hidden', 'false');
    els.screenLampHud.classList.remove('hidden-hud');
    if (!state.isOn) setPower(true);
    syncWakeLock();
  }

  function closeScreenLamp() {
    state.fullscreenOpen = false;
    els.screenLamp.classList.remove('active');
    els.screenLamp.setAttribute('aria-hidden', 'true');
    syncWakeLock();
  }

  let lastLampTap = 0;
  els.screenLamp.addEventListener('click', (e) => {
    if (e.target.closest('#screenLampHud')) return;
    const now = Date.now();
    if (now - lastLampTap < 300) { closeScreenLamp(); lastLampTap = 0; return; }
    lastLampTap = now;
    state.hudVisible = !state.hudVisible;
    els.screenLampHud.classList.toggle('hidden-hud', !state.hudVisible);
  });

  els.lampPatternBtn.addEventListener('click', (e) => {
    e.stopPropagation();
    const idx = LAMP_QUICK_PATTERNS.indexOf(state.pattern);
    const next = LAMP_QUICK_PATTERNS[(idx + 1) % LAMP_QUICK_PATTERNS.length];
    selectPattern(next);
  });
  els.lampExitBtn.addEventListener('click', (e) => { e.stopPropagation(); closeScreenLamp(); });
  els.lampPowerBtn.addEventListener('click', (e) => { e.stopPropagation(); setPower(!state.isOn); });
  els.powerBtn.addEventListener('click', () => setPower(!state.isOn));

  const startMomentary = (e) => {
    if (e && e.cancelable) e.preventDefault();
    if (state.isMomentary) return;
    state.isMomentary = true;
    if (wantsHardwareTorch() && state.outputMode !== 'screen') acquireTorchStream();
    if (state.audioEnabled) ensureAudio();
    els.momentaryBtn.classList.add('active');
  };
  const endMomentary = () => {
    if (!state.isMomentary) return;
    state.isMomentary = false;
    els.momentaryBtn.classList.remove('active');
    if (!state.isOn && !state.fullscreenOpen) { syncHardwareTorch(false); releaseTorchStream(); }
  };
  els.momentaryBtn.addEventListener('pointerdown', startMomentary);
  els.momentaryBtn.addEventListener('touchstart', startMomentary, { passive: false });
  window.addEventListener('pointerup', endMomentary);
  window.addEventListener('pointercancel', endMomentary);
  window.addEventListener('touchend', endMomentary);
  window.addEventListener('touchcancel', endMomentary);

  els.fullscreenBtn.addEventListener('click', openScreenLamp);
  els.sosQuickBtn.addEventListener('click', () => {
    if (state.pattern === 'sos' && state.isOn) setPower(false);
    else { selectPattern('sos'); setPower(true); }
  });

  document.querySelectorAll('.output-tab').forEach((b) => b.addEventListener('click', () => setOutputMode(b.dataset.output)));
  document.querySelectorAll('.deck-tab').forEach((b) => b.addEventListener('click', () => {
    state.activeTab = b.dataset.tab;
    renderDeckTabs();
  }));

  els.brightnessSlider.addEventListener('input', () => {
    state.brightness = Number(els.brightnessSlider.value) / 100;
    renderReadouts();
    persistState();
  });
  els.speedSlider.addEventListener('input', () => {
    const val = Number(els.speedSlider.value);
    if (state.pattern === 'strobe') {
      state.strobeHz = val;
      renderSafetyBanner();
      if (state.isOn && needsSafetyConfirm()) setPower(false);
    } else if (state.pattern === 'morse') {
      state.morseWpm = Math.round(val);
      els.morseWpmSlider.value = String(state.morseWpm);
      persistState();
    } else if (state.pattern === 'custom') {
      state.customStepMs = Math.round(val);
      els.stepMsSlider.value = String(state.customStepMs);
      persistState();
    } else {
      state.rateMultiplier = val;
    }
    updateSpeedControls();
    renderReadouts();
  });
  els.kelvinSlider.addEventListener('input', () => {
    state.colorTemp = Number(els.kelvinSlider.value);
    state.lightMode = 'white';
    renderModeCards();
    renderReadouts();
    persistState();
  });
  els.customColorInput.addEventListener('input', () => {
    state.customHex = els.customColorInput.value;
    state.lightMode = 'custom';
    renderModeCards();
    renderReadouts();
    persistState();
  });

  els.morseInput.addEventListener('input', () => {
    state.morseText = els.morseInput.value.toUpperCase();
    compiledMorse = compileMorse(state.morseText);
    lastMorseActiveChar = -1;
    runStartMs = performance.now();
    renderMorseRibbon();
    persistState();
  });
  els.morseClearBtn.addEventListener('click', () => {
    els.morseInput.value = '';
    state.morseText = '';
    compiledMorse = compileMorse('');
    renderMorseRibbon();
    persistState();
  });
  document.querySelectorAll('.morse-preset').forEach((b) => b.addEventListener('click', () => {
    const word = b.dataset.morsePreset;
    els.morseInput.value = word;
    state.morseText = word;
    compiledMorse = compileMorse(word);
    lastMorseActiveChar = -1;
    runStartMs = performance.now();
    renderMorseRibbon();
    persistState();
  }));
  els.morseWpmSlider.addEventListener('input', () => {
    state.morseWpm = Number(els.morseWpmSlider.value);
    updateSpeedControls();
    renderReadouts();
    persistState();
  });
  els.morseTransmitBtn.addEventListener('click', () => { selectPattern('morse'); setPower(true); });

  els.stepMsSlider.addEventListener('input', () => {
    state.customStepMs = Number(els.stepMsSlider.value);
    updateSpeedControls();
    renderReadouts();
    persistState();
  });
  document.querySelectorAll('.seq-preset').forEach((b) => b.addEventListener('click', () => {
    const preset = SEQ_PRESETS[b.dataset.seqPreset];
    if (!preset) return;
    state.customSteps = [...preset];
    renderSeqGrid();
    persistState();
  }));
  els.seqClearBtn.addEventListener('click', () => {
    state.customSteps = new Array(16).fill(false);
    renderSeqGrid();
    persistState();
  });
  els.customPlayBtn.addEventListener('click', () => { selectPattern('custom'); setPower(true); });
  els.savePatternBtn.addEventListener('click', () => {
    const name = (els.savePatternName.value.trim() || `Pattern ${state.savedPresets.length + 1}`).slice(0, 16);
    state.savedPresets.unshift({ name, steps: [...state.customSteps], stepMs: state.customStepMs });
    state.savedPresets = state.savedPresets.slice(0, 6);
    els.savePatternName.value = '';
    persistState();
    renderSavedPresets();
  });

  document.querySelectorAll('.timer-btn').forEach((b) => b.addEventListener('click', () => {
    state.autoOffMinutes = Number(b.dataset.timer);
    armAutoOff();
    renderControls();
  }));
  els.audioToggleBtn.addEventListener('click', () => {
    state.audioEnabled = !state.audioEnabled;
    if (state.audioEnabled) ensureAudio();
    renderControls();
  });
  els.wakeLockToggleBtn.addEventListener('click', () => {
    state.wakeLockEnabled = !state.wakeLockEnabled;
    syncWakeLock();
    persistState();
    renderControls();
  });
  els.dismissNoticeBtn.addEventListener('click', () => {
    noticeDismissed = true;
    els.capabilityNotice.classList.add('hidden');
  });
  els.safetyConfirmBtn.addEventListener('click', () => {
    state.highFreqAllowed = true;
    renderSafetyBanner();
    setPower(true);
  });

  window.addEventListener('keydown', (e) => {
    const tag = (e.target && e.target.tagName) ? e.target.tagName.toLowerCase() : '';
    if (tag === 'input' || tag === 'textarea') return;
    if (e.code === 'Space') { e.preventDefault(); setPower(!state.isOn); }
    else if (e.key === 'm' || e.key === 'M') {
      if (!state.isMomentary) { state.isMomentary = true; if (state.audioEnabled) ensureAudio(); }
    } else if (e.key === 'f' || e.key === 'F') {
      if (state.fullscreenOpen) closeScreenLamp(); else openScreenLamp();
    } else if (e.key === 'Escape') {
      if (state.fullscreenOpen) closeScreenLamp(); else if (state.isOn) setPower(false);
    } else if (/^[0-9]$/.test(e.key)) {
      const p = PATTERNS.find((x) => x.key === e.key);
      if (p) selectPattern(p.id);
    }
  });
  window.addEventListener('keyup', (e) => { if (e.key === 'm' || e.key === 'M') endMomentary(); });
  window.addEventListener('resize', drawWaveform);
  const cleanupSession = () => {
    if (rafId) { cancelAnimationFrame(rafId); rafId = null; }
    syncAudio(false);
    releaseTorchStream();
  };
  window.addEventListener('beforeunload', cleanupSession);
  window.addEventListener('pagehide', cleanupSession);
  window.addEventListener('pageshow', () => {
    if (!rafId) rafId = requestAnimationFrame(tick);
  });
  document.addEventListener('visibilitychange', () => {
    if (document.hidden && state.isOn) {
      syncHardwareTorch(false);
      syncAudio(false);
    } else if (!document.hidden) {
      if (!rafId) rafId = requestAnimationFrame(tick);
      syncWakeLock();
    }
  });

  // PWA install prompt & offline Service Worker
  window.addEventListener('beforeinstallprompt', (e) => {
    e.preventDefault();
    deferredInstallPrompt = e;
    els.installBtn.classList.remove('hidden');
  });
  els.installBtn.addEventListener('click', async () => {
    if (!deferredInstallPrompt) return;
    deferredInstallPrompt.prompt();
    await deferredInstallPrompt.userChoice;
    deferredInstallPrompt = null;
    els.installBtn.classList.add('hidden');
  });
  if ('serviceWorker' in navigator && (location.protocol === 'https:' || location.hostname === 'localhost')) {
    navigator.serviceWorker.register('./sw.js').catch(() => {});
  }

  els.brightnessSlider.value = String(Math.round(state.brightness * 100));
  els.kelvinSlider.value = String(state.colorTemp);
  els.customColorInput.value = state.customHex;
  els.morseInput.value = state.morseText;
  els.morseWpmSlider.value = String(state.morseWpm);
  els.stepMsSlider.value = String(state.customStepMs);

  renderControls();
  updateCompatLabels();
  drawWaveform();
  rafId = requestAnimationFrame(tick);
})();
