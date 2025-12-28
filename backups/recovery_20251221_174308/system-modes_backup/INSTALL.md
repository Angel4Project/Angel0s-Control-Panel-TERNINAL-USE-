# Installation Guide for Gemini System Modes

This guide provides all the necessary steps to install, configure, and verify the System Modes framework on your Pop!_OS system.

---

## 1. Dependencies

First, ensure your system has the required tools. Open a terminal and run the following command to install them:

```bash
sudo apt update && sudo apt install -y git jq cpufrequtils acpi policykit-1 gnome-terminal libnotify-bin
```

*   `git`: To clone the project repository.
*   `jq`: A command-line JSON processor used by the scripts to read configuration.
*   `cpufrequtils`: Provides the `cpupower` command to control CPU governor settings.
*   `acpi`: To check the battery status for Smart Auto Mode.
*   `policykit-1`: For graphical privilege escalation (`pkexec`).
*   `gnome-terminal`: Required for the terminal-based desktop launchers.

---

## 2. Installation Steps

The installation is handled by a single script.

### Step 2.1: Clone the Project

If you haven't already, get the project files. For this example, we'll assume you're cloning it into your home directory.

```bash
cd ~
git clone <repository_url> system-modes
cd system-modes
```
*(Note: Since this is generated locally, you can just `cd system-modes`)*

### Step 2.2: Run the Installer

The `install.sh` script will set up everything, including permissions, command-line access, and desktop icons.

**You must run it with `sudo`** because it needs to create system-wide links and configuration.

```bash
sudo ./install.sh
```

The script will:
1.  Ask for your username to configure `sudo` and `polkit` rules correctly.
2.  Make all control scripts in the `bin/` directory executable.
3.  Create a `sudoers.d` file to allow running the scripts with `sudo` without a password.
4.  Create a `polkit` rule to allow password-less execution from the GUI (desktop icons).
5.  Create symbolic links in `/usr/local/bin` for easy command-line access.
6.  Copy the `.desktop` files to `~/.local/share/applications/` for the user running the sudo command.
7.  Update the `.desktop` files with the correct installation path.

---

## 3. Post-Installation & Verification

After the script finishes, follow these steps.

### Step 3.1: Reload Shell

For the new commands to be available immediately, either close and reopen your terminal or run:

```bash
source ~/.bashrc
# or for Zsh users:
# source ~/.zshrc
```

### Step 3.2: Verify CLI Commands

Test a simple command. You should **not** be asked for a password.

```bash
sudo normal-mode
```

You should see output in your terminal (and in `system-modes/logs/system-modes.log`) indicating the switch to Normal Mode.

### Step 3.3: Verify Desktop Icons

Navigate to your application launcher (Activities menu in Pop!_OS). You should find new icons for "Full Power Mode", "Normal Mode", etc.

Click on one (e.g., "Power Save Mode"). It should run without asking for a password.

The "Kill All" and "Hard Reset" icons will open a terminal to show a countdown.

### Step 3.4: Place Icons on Desktop (Optional)

1.  Open the file manager and navigate to `~/.local/share/applications/`.
2.  Find the `.desktop` files (e.g., `full-power.desktop`).
3.  Right-click each one and select "Allow Launching".
4.  You can now copy these files to your `~/Desktop` folder to have them readily available.

---

## 4. Uninstallation

To remove the framework, an `uninstall.sh` script is also provided. Run it with `sudo`:

```bash
cd ~/system-modes
sudo ./uninstall.sh
```

This will remove the `sudoers` file, `polkit` rule, symbolic links, and desktop files. The project directory itself will not be deleted.
