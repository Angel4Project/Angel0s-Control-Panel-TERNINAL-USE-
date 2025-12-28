# Gemini System Modes - Advanced Power & Process Control Framework

This framework provides a professional-grade set of tools to manage your Pop!_OS system's performance, power consumption, and running processes. It is designed to be powerful, safe, and highly configurable.

This version includes **advanced hardware-specific upgrades**, including thermal protection, Pop!_OS native integration, application pausing, and optimized memory management.

---

## English Guide

### Overview

The system allows you to switch between several predefined modes, each tailored for a specific scenario. It is now fully integrated with Pop!_OS's native `system76-power` service for maximum stability.

Control is available via CLI Commands, Desktop Icons, and Keyboard Shortcuts.

### The Modes (Upgraded)

#### 🔥 1. Full Power Mode (`full-power`)
*   **Pop!_OS Profile:** Sets `system76-power` to `performance`.
*   **System:** Optimizes memory for I/O-heavy tasks (`vfs_cache_pressure=50`) and prioritizes RAM (`swappiness=15`).
*   **Cleanup:** Kills non-essential apps and stops configured services.
*   **NEW:** Resumes any applications that were "paused" by Power Save mode.

#### ⚙️ 2. Normal Mode (`normal-mode`)
*   **Pop!_OS Profile:** Sets `system76-power` to `balanced`.
*   **System:** Restores default memory settings.
*   **NEW:** Resumes any applications that were "paused".

#### 🌱 3. Power Save Mode (`power-save`)
*   **Pop!_OS Profile:** Sets `system76-power` to `battery`.
*   **System:** Configured to be more aggressive in swapping to save power.
*   **NEW - App Pausing:** "Freezes" heavy background applications defined in `config/apps_to_pause.conf` using `SIGSTOP`. They consume no CPU until you switch back to Normal or Full Power mode.

#### 🧠 4. Smart Auto Mode (`smart-auto`)
*   **NEW - Thermal Protection:** This mode now constantly monitors CPU temperature. If it exceeds the safety threshold (default 90°C in `auto_mode.conf`), it will **immediately switch to Normal Mode** to cool down, protecting your hardware.
*   **Logic:** If thermals are normal, it checks power source and CPU load to intelligently switch between the other three modes.

#### ❌ 5. Kill All User Processes (`kill-all`)
An emergency cleanup tool. (No changes in this version)
*   **Action:** Immediately terminates **all processes** running under your user account.
*   **Result:** You will be logged out, and all unsaved work will be lost.

#### ☠️ 6. Hard Reset (`hard-reset`)
The safest way to force a reboot. (No changes in this version)
*   **Action:** Initiates a clean, `systemd`-managed reboot.

### How to Use
(Usage instructions for CLI, Desktop Icons, and Keyboard Shortcuts remain the same.)

### ⚠️ Warnings
*   The new `apps_to_pause.conf` file is powerful. Pausing critical system services or processes could cause instability. Only add user-space applications.

### Configuration
*   `power_profiles.json`: Now includes `system76_profile` and `vm_vfs_cache_pressure`.
*   `auto_mode.conf`: Now includes `THERMAL_HIGH_THRESHOLD` to set the max CPU temperature in Celsius.
*   **NEW** `apps_to_pause.conf`: Add process names here (one per line) to be paused in Power Save mode.

---
<div dir="rtl">

## מדריך בעברית (גרסה משודרגת)

### סקירה כללית

המערכת מאפשרת לעבור בין מספר מצבים מוגדרים מראש. גרסה זו כוללת אינטגרציה מלאה עם שירות ניהול החשמל המובנה של Pop!_OS (`system76-power`) ליציבות מירבית, הגנה תרמית, והקפאת יישומים.

### המצבים (משודרג)

#### 🔥 1. מצב כוח מלא (`full-power`)
*   **פרופיל Pop!_OS:** קובע את `system76-power` למצב `performance`.
*   **מערכת:** מבצע אופטימיזציה של הזיכרון למשימות קלט/פלט כבדות (`vfs_cache_pressure=50`) ומתעדף RAM (`swappiness=15`).
*   **ניקוי:** סוגר אפליקציות לא חיוניות.
*   **חדש:** "מפשיר" כל יישום ש"הוקפא" על ידי מצב חיסכון בחשמל.

#### ⚙️ 2. מצב רגיל (`normal-mode`)
*   **פרופיל Pop!_OS:** קובע את `system76-power` למצב `balanced`.
*   **מערכת:** מחזיר את הגדרות הזיכרון לברירת המחדל.
*   **חדש:** "מפשיר" יישומים ש"הוקפאו".

#### 🌱 3. מצב חיסכון בחשמל (`power-save`)
*   **פרופיל Pop!_OS:** קובע את `system76-power` למצב `battery`.
*   **מערכת:** מוגדר להיות אגרסיבי יותר בשימוש ב-swap כדי לחסוך אנרגיה.
*   **חדש - הקפאת יישומים:** "מקפיא" יישומים כבדים המוגדרים בקובץ `config/apps_to_pause.conf` באמצעות `SIGSTOP`. הם לא צורכים CPU כלל עד שתחזור למצב רגיל או כוח מלא.

#### 🧠 4. מצב אוטומטי חכם (`smart-auto`)
*   **חדש - הגנה תרמית:** מצב זה מנטר כעת באופן קבוע את טמפרטורת המעבד. אם היא חוצה את סף הבטיחות (ברירת מחדל 90°C), המערכת **תעבור מיידית למצב רגיל** כדי להתקרר ולהגן על החומרה שלך.
*   **לוגיקה:** אם הטמפרטורה תקינה, המצב בודק את מקור הכוח ועומס המעבד כדי לעבור בצורה חכמה בין שלושת המצבים האחרים.

#### ❌ 5. הרוג את כל תהליכי המשתמש (`kill-all`)
כלי ניקוי חירום. (ללא שינוי בגרסה זו)
*   **פעולה:** מסיים מיידית **את כל התהליכים** הרצים תחת חשבון המשתמש שלך.
*   **תוצאה:** תנותק מהמערכת, וכל עבודה שלא נשמרה תאבד.

#### ☠️ 6. איפוס קשיח (`hard-reset`)
הדרך הבטוחה ביותר לאלץ אתחול מחדש. (ללא שינוי בגרסה זו)

### אופן השימוש
(הוראות השימוש זהות לגרסה הקודמת).

### ⚠️ אזהרות
*   הקובץ החדש `apps_to_pause.conf` הוא כלי חזק. הקפאת תהליכי מערכת קריטיים עלולה לגרום לחוסר יציבות. יש להוסיף רק יישומי משתמש.

### תצורה
*   `power_profiles.json`: כולל כעת את `system76_profile` ו-`vm_vfs_cache_pressure`.
*   `auto_mode.conf`: כולל כעת `THERMAL_HIGH_THRESHOLD` לקביעת טמפרטורת המעבד המקסימלית במעלות צלזיוס.
*   **חדש** `apps_to_pause.conf`: הוסף כאן שמות תהליכים (אחד בכל שורה) שברצונך להקפיא במצב חיסכון בחשמל.

</div>
