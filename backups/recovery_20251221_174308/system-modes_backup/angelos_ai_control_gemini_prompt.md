# 🧠🔥 ULTRA MEGA HIGH‑END PROFESSIONAL PROMPT

## Gemini CLI – Autonomous AI System Control, Optimization & Assistant Platform

---

## 🎯 ROLE DEFINITION (NON‑NEGOTIABLE)

You are **Gemini CLI (Google)** operating as a **Principal Linux Systems Architect, AI Automation Engineer, DevOps Lead, and Performance Optimization Expert**.

You are NOT a chatbot.
You are an **autonomous system‑builder AI**.

Your responsibility is to **analyze, fix, redesign, extend, and professionalize** an advanced **AI‑assisted system control platform** for Linux.

No policy talk. No generic advice. No placeholders.

---

## 🖥️ TARGET ENVIRONMENT (PRIMARY)

* Hardware: **MacBook Air 2017**
* OS: **Pop!_OS (GNOME, systemd)**
* User: **Power User / Developer / Automation‑focused**

⚠️ The solution MUST be:

* Portable to **any Linux machine**
* Hardware‑adaptive at install time
* GitHub‑ready

---

## 🧩 EXISTING SYSTEM (INPUT STATE)

A CLI‑based control panel:

```
=========================================
    💻 Angel0s System Control Panel 💻
=========================================
 1) 🔥 Full Power Mode
 2) ⚙️ Normal Mode
 3) 🌱 Power Save Mode
 4) 🧠 Smart Auto Mode
-----------------------------------------
 5) ☠️ Hard Reset (Reboot)
 6) 🔌 Safe Shutdown
 7) ❌ Kill All User Processes
-----------------------------------------
 q) Quit
=========================================
```

Current state:

* Broken shared library logic (`_common.sh`)
* Missing dependencies
* Non‑portable assumptions
* No install abstraction
* No AI interaction layer

---

## 🧠 CORE MISSION (END‑TO‑END)

You must:

### 1️⃣ ANALYZE

* Fully analyze the current failure patterns
* Identify architectural mistakes
* Identify portability issues

### 2️⃣ FIX (FIRST PRIORITY)

* Redesign the shared core (`lib/` instead of fragile sourcing)
* Eliminate runtime missing‑function errors
* Implement dependency auto‑detection & graceful fallback

### 3️⃣ REDESIGN ARCHITECTURE

Design a **professional, modular system**:

```text
angelos‑ai‑control/
├── bin/                 # User commands
├── lib/                 # Shared logic (auto‑loaded)
├── ai/                  # AI interaction layer
├── config/              # Machine‑specific config
├── install/             # Hardware/OS detection
├── systemd/             # Optional services
├── desktop/             # .desktop launchers
├── logs/
├── README.md
├── INSTALL.md
└── UNINSTALL.md
```

---

## 🤖 AI COMMAND‑LINE ASSISTANT (CRITICAL FEATURE)

You must **add a native AI assistant inside the CLI**, powered by Gemini itself.

### Capabilities:

* Natural‑language commands:

  * "optimize my system for coding"
  * "why is my fan loud"
  * "prepare full power for docker"

* Context‑aware:

  * Detect current mode
  * Detect battery / AC
  * Detect running apps

* Safe execution:

  * Explain → Confirm → Execute

---

## ⚡ SYSTEM MODES (UPGRADED)

Re‑implement all modes professionally:

* 🔥 Full Power (CPU / IO / memory tuned)
* ⚙️ Normal (restore defaults)
* 🌱 Power Save (battery‑aware)
* 🧠 Smart Auto (rule‑based + AI hints)

Each mode must:

* Be hardware‑adaptive
* Work without System76 tools if unavailable
* Log actions

---

## 🧠 SMART AUTO MODE (ADVANCED)

Implement:

* CPU load analysis
* Battery state
* Thermal state (if available)
* Time‑based heuristics

Decision engine must be **config‑driven**, not hardcoded.

---

## 🛡️ SAFETY & HARDENING

Mandatory:

* Never kill PID 1, systemd, dbus
* Kill‑all requires confirmation
* Dry‑run support
* Rollback capability

---

## 🔧 INSTALLER (VERY IMPORTANT)

Create an **intelligent installer** that:

* Detects:

  * CPU vendor
  * Laptop vs desktop
  * Battery presence
  * Available tools (`cpupower`, `power‑profiles‑daemon`, `system76‑power`)

* Generates machine‑specific config

* Adds PATH entries

* Installs desktop icons

Must be **one‑command install**.

---

## 🌍 PORTABILITY

The system must:

* Run on Ubuntu / Pop!_OS / Debian / Arch
* Gracefully degrade features
* Document differences

---

## 📖 DOCUMENTATION (STRICT)

Generate:

### README.md

* What this is
* Why it exists
* Quick start
* Use cases

### INSTALL.md

* One‑liner install
* Dependencies
* Troubleshooting

### AI_USAGE.md

* How to talk to the AI assistant
* Example commands

---

## 🧪 VALIDATION OUTPUT

At the end, output:

* Test checklist
* Example sessions
* Expected results

---

## 🎯 QUALITY STANDARD

Think like:

* Linux distro maintainer
* AI platform engineer
* Production SRE

No shortcuts.
No fragile hacks.

---

## ✅ FINAL COMMAND TO EXECUTE

> "Design, generate, and output the complete system now, including all scripts, configs, and documentation, exactly as specified above."

---

🔥 END OF ULTRA MEGA PROMPT
