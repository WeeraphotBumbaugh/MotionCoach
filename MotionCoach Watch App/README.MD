MotionCoach – Design & Tech Note

Metrics chosen and why
• Steps today and cadence (steps/min). Steps give clear daily progress; cadence gives real-time pacing so the coach can react within 1–5 seconds.

Feedback logic (thresholds)
• <40 spm → “Easy does it” or “Let’s get moving”
• 40–79 spm → “Warming up”
• 80–109 spm → “On track”
• ≥110 spm → “Great pace!”
• If no cadence yet but steps increased → “Nice start!”; else “Ready when you are”
All messages are ≤24 chars to avoid clipping on 41 mm.

Errors, denials, and state handling
• Not available → simulator or device without step counting.
• Not authorized → user denied Motion & Fitness permission.
• No data yet → app started but no pedometer events received.
• Error → any unexpected Core Motion error.
The app shows short status strings and keeps Start/Stop idempotent. A 1 Hz ticker blanks stale cadence (“--”) if no data for >5s.

Energy use and lifecycle
• Live updates pause when the app goes to background (scenePhase), and timers are invalidated.
• UI refresh is limited to 1 Hz.
• Demo mode runs only on Simulator to allow testing without sensors.

Accessibility
• VoiceOver labels/values set for Steps, Cadence, Coach, and Status.
• Short strings and monospaced-friendly numbers reduce truncation risk; verified to fit 41 mm and 45 mm.
• Main metrics grouped for combined announcement.

Privacy
• Uses Core Motion only. NSMotionUsageDescription is included with a clear, single-sentence rationale.
