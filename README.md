# myLinux Configuration & Environment Synchronization

A centralized dotfiles and configuration manager designed to keep diverse Linux distributions—specifically **CachyOS** (Arch-based / COSMIC / KDE) and **Lubuntu / Ubuntu** (Debian-based / LXQt / KDE)—visually identical and functionally aligned.

> [!TIP]
> **Quick Onboarding & Installation Guide:** See **[INSTALL.md](INSTALL.md)**.
> * **New machine setup:** `cd ~/Documents/GitHub/myLinux && ./install.sh`
> * **Sync existing machine:** `myLinux sync`
> * **Master command reference:** `myLinux -h`

---

## ⚡ Quickstart

### 1. New Machine Onboarding (CachyOS or Lubuntu)
To set up a fresh Linux installation with full environment parity, configurations, and desktop widgets:

```bash
# 1. Clone the repository into your GitHub directory:
mkdir -p ~/Documents/GitHub && cd ~/Documents/GitHub
git clone https://github.com/davegutz/myLinux.git   # or: git clone git@github.com:davegutz/myLinux.git
cd myLinux

# 2. Run the installer:
./install.sh
```

---

### 2. Refreshing & Synchronizing Existing Machines
Whenever you make configuration changes on one machine, publish them to GitHub and sync across your other installations:

* **`myLinux` Pre-Flight GitHub Guard & Clash Protection (`scripts/git_guard.sh`)**:
  * **Automatic Pre-Flight Check**: Every operational `myLinux` command (`secrets`, `finance`, `autostart`, `theme`, `camera`, `clean`, etc.) performs a fast, 4-second timeout check against GitHub before executing.
  * **Auto Fast-Forward**: If your machine is behind GitHub and has no local edits, `myLinux` automatically fast-forwards (`git merge --ff-only`) and re-stows before running your command.
  * **Benign `.gcm` Noise Cleanup**: If GnuCash modified `Gutz_joint.gnucash.gcm` window metadata locally while GitHub has newer commits, `git_guard.sh` automatically resets `.gcm` so it never blocks a pull.
  * **Safe Clash Resolution**: If both GitHub and the local machine have modified the same files (or both modified `SecretsVault`), `git_guard.sh` prevents broken rebases/corrupted binary merges, backs up your local changes to `~/.dotfiles_backup/clash_<timestamp>/`, and launches an interactive menu (`[1] Accept GitHub version`, `[2] Keep Local version`, `[3] Stash Local & Pull`, `[4] Show Diff & Abort`).
  * **One-Command Safe Publish (`myLinux push "message"`)**: Checks GitHub for clashes, ensures `SecretsVault` is locked, stages all changes, commits, and pushes.

#### Step 1: Push Updates to GitHub (`myLinux push` & Handling 2FA)
Because GitHub accounts with **Two-Factor Authentication (2FA)** reject plain account passwords over HTTPS, use one of the standard GitHub authentication methods:

* **Option A: SSH Key Authentication (Recommended for terminal `git push`)**
  Configure SSH once on each machine so `git push` works seamlessly without credential prompts:
  1. Generate an SSH key if you haven't already:
     ```bash
     ssh-keygen -t ed25519 -C "davegutz@alum.mit.edu"
     ```
  2. Copy your public key to clipboard or terminal output:
     ```bash
     cat ~/.ssh/id_ed25519.pub
     ```
  3. Add the key on GitHub: **Settings** → **SSH and GPG keys** → **New SSH key**.
  4. Ensure your repository uses the SSH remote URL:
     ```bash
     git -C ~/Documents/GitHub/myLinux remote set-url origin git@github.com:davegutz/myLinux.git
     ```
  5. Commit and push normally:
     ```bash
     git add -A && git commit -m "Describe your update"
     git push
     ```

* **Option B: Personal Access Token (PAT) with Git Credential Helper**
  1. On GitHub: navigate to **Settings** → **Developer Settings** → **Personal access tokens** → **Tokens (classic)**.
  2. Generate a new token with the `repo` scope.
  3. Enable credential storage so you only enter the token once:
     ```bash
     git config --global credential.helper store
     ```
  4. Run `git push`, enter your GitHub username, and paste the Personal Access Token into the password prompt.

* **Option C: GitHub Web UI (Quick edits without terminal auth)**
  For quick script or config tweaks, edit the file directly on [github.com/davegutz/myLinux](https://github.com/davegutz/myLinux) in your browser and click **Commit changes**.

#### Step 2: Pull and Apply Updates on Other Machines
On any of your other computers, pull the latest commits and automatically re-stow all configurations:

```bash
dotfiles sync         # (or 'mylinux-sync')
reload                # (or: 'source ~/.bashrc' to reload your shell)
```

> [!TIP]
> **What `dotfiles sync` does automatically:**
> * Pulls latest commits (`git pull --rebase`).
> * Pre-creates any required directories (`~/.config/gnucash`, `~/Desktop`, `~/.local/share/applications`).
> * Re-stows configurations and desktop shortcuts cleanly via GNU Stow.
> * Preserves permissions (`chmod +x` on scripts and desktop launchers).
> * Runs `update-desktop-database` so application menus and desktop icons refresh immediately without requiring a logout or reboot.

```bash
# Useful inspection commands on any machine:
dotfiles check            # See if remote GitHub updates are waiting without pulling
gnucash-refresh --status  # Check GnuCash book & spreadsheet sync states and cloud locks
```

---

### 3. GnuCash Joint Desktop Widget & Process Monitor
The desktop launcher (`~/Desktop/GnuCash-Joint.desktop`) manages bidirectional synchronization with Google Drive (`gdrive:Finance remote/Gutz_joint_gnucash`):

* **Launch**: Double-click **GnuCash (Joint)** on your desktop or run `gnucash-refresh` in any terminal.
* **Integrated Process Monitor**: Automatically opens inside your terminal emulator (`konsole` on CachyOS, `qterminal` on Lubuntu) with live PID display and timestamped save logs.
* **Minimize**: You can minimize the monitor window to your taskbar/panel while working; desktop notifications keep you informed on every save.
* **Auto-Sync on Save (Ctrl+S)**: Every local save is debounced (5s) and pushed to Google Drive in the background.
* **Closing**: Closing the monitor window (or GnuCash) triggers a final exit sync, releases the cloud `.session_lock`, and leaves zero zombie processes.
* **Right-Click Desktop Menu**:
  * *Launch Silently (No Terminal)*
  * *Refresh from Google Drive Only*
  * *Open GnuCash Folder*
  * *Open Budget Spreadsheets (.ods)*
  * *Release Cloud Lock*

---

### 4. Google Drive & Rclone Setup (`rclone.conf` in Cryptomator `SecretsVault`)
The `~/bin/Rclone` mount and daily backup rely on an active `gdrive:` remote configured in `~/.config/rclone/rclone.conf`.

> [!IMPORTANT]
> **Encrypted `SecretsVault` in Git & GitHub:**
> Plaintext `rclone.conf` contains sensitive OAuth tokens and client secrets that GitHub's secret scanner blocks and must never be committed unencrypted. Instead, `myLinux` stores `rclone/rclone.conf` inside an encrypted Cryptomator vault (`~/Documents/GitHub/myLinux/SecretsVault`).
> * Because Cryptomator encrypts both file contents and filenames (`vault.cryptomator`, `masterkey.cryptomator`, `d/.../*.c9r`), **Git and GitHub safely accept and version-control `SecretsVault/`** with zero plaintext secret exposure.
> * During `./install.sh` (`scripts/bootstrap.sh`) and `myLinux sync` (`scripts/sync.sh`), `myLinux` ensures the `cryptomator` package is installed, launches Cryptomator, and waits up to **120 seconds** for you to unlock `SecretsVault`.
> * If unlocked within 120 seconds, `SecretsVault/rclone/rclone.conf` is synced to `~/.config/rclone/rclone.conf` (`chmod 600`) and Google Drive is mounted automatically. If the 120-second timeout expires (or Cryptomator is closed), installation/sync moves on cleanly without the secure folder files.

#### First-Time Setup (Creating `SecretsVault` on a Machine that Has `rclone.conf`):
1. Run:
   ```bash
   myLinux secrets setup
   ```
2. In the Cryptomator window that opens:
   * Click **+ Add Vault** $\rightarrow$ **Create New Vault**.
   * Name it **`SecretsVault`** and select custom location **`~/Documents/GitHub/myLinux`** (creating `~/Documents/GitHub/myLinux/SecretsVault`).
   * Set your vault password and **Unlock** the vault.
3. Within 120s of unlocking, `myLinux secrets setup` automatically copies `~/.config/rclone/rclone.conf` into `SecretsVault/rclone/rclone.conf`.
4. Commit and push the encrypted vault to GitHub:
   ```bash
   git -C ~/Documents/GitHub/myLinux add SecretsVault
   git -C ~/Documents/GitHub/myLinux commit -m "Add encrypted SecretsVault with rclone.conf"
   git -C ~/Documents/GitHub/myLinux push
   ```

#### SecretsVault CLI Commands:
```bash
myLinux secrets sync     # Open Cryptomator (120s timeout), sync rclone.conf & SSH keys, and auto-lock
myLinux secrets ssh      # Generate GitHub Ed25519 SSH key, switch remote to SSH, & save in SecretsVault
myLinux secrets push     # Copy local rclone.conf, ~/.ssh/id_ed25519, & .git-credentials into SecretsVault
myLinux secrets pull     # Restore rclone.conf, ~/.ssh/id_ed25519, & .git-credentials from SecretsVault
myLinux secrets status   # Check SecretsVault, local rclone.conf, and GitHub SSH status
myLinux secrets lock     # Unmount and lock SecretsVault
```

#### Keeping vs. Updating `token =` in `rclone.conf`:
* **Default Setup (No Custom Client ID)**: **Keep** `token = ...`. It holds your Google OAuth login session and refresh token. Without it, Rclone cannot authenticate.
* **Custom Google Cloud Client ID (Recommended to avoid 403 Rate Limits)**: You **cannot reuse the old token**, as Google OAuth tokens are strictly bound to the specific Client ID that created them.
  1. Add your custom credentials to `~/.config/rclone/rclone.conf`:
     ```ini
     [gdrive]
     type = drive
     scope = drive
     client_id = your_client_id.apps.googleusercontent.com
     client_secret = your_client_secret
     ```
  2. Run the reconnect command (note the trailing colon `:`):
     ```bash
     rclone config reconnect gdrive:
     ```
     *(Omitting the trailing `:` treats `gdrive` as a local path and triggers `Error: backend doesn't support reconnect or authorize`)*.
  3. Complete authorization in your browser. Rclone will **automatically overwrite `token = ...`** with a new, valid token linked to your Client ID.
  4. Restart your active mount so it loads the new token:
     ```bash
     fusermount3 -u ~/gdrive && Rclone
     ```
     *(Rclone does not reload tokens while actively mounted. If you skip restarting the mount, existing file operations like `ls` or `rm` will fail with `Input/output error` / HTTP 401)*.

#### Thunar File Manager Quick Fixes (Sluggish or Freezing Mounts):
If browsing `~/gdrive` in Thunar is slow or hangs:
* **Disable Thumbnails in Thunar**: Thunar's thumbnail daemon (`tumblerd`) attempts to download pieces of remote video/image files across FUSE to render previews, which blocks the UI.
  * In Thunar: go to **Edit** → **Preferences** → **Display** tab.
  * Set **Show thumbnails** to **Never** (or **Local files only**).
* **Tune Rclone Mount Options (`~/bin/Rclone`)**:
  * Once a personal Google Client ID is configured, remove `--tpslimit 5` and `--tpslimit-burst 5` (which bottlenecks requests to 5 per second).
  * Use `--attr-timeout 1s` and `--no-checksum` for quick directory responsiveness while keeping file updates/locks synchronized across machines.
* **Alternative File Managers**:
  * On KDE Plasma, **Dolphin** (`sudo apt install dolphin`) handles remote network I/O asynchronously in worker threads and will not lock the window.
  * **PCManFM-Qt** (`pcmanfm-qt ~/gdrive`) is already installed on the system and is significantly lighter.

---

## Key Objectives

1. **Visual Parity**: Maintain an identical look and feel (terminal colors, fonts, prompt, window padding, GTK/Qt dark themes) across all laptops, workstations, and dual-boot instances.
2. **Workflow Consistency**: Share aliases, git shortcuts, custom scripts (`gg`, `suspend`, `movmov`), tmux profiles, and CLI tools across machines.
3. **Distribution Independence**: Automatically adapt package installation and system maintenance commands to Arch (`pacman`/`paru`) or Debian/Ubuntu (`apt`).
4. **Safety & Non-Destructive Deployment**: Pre-backup any existing dotfiles before symlinking so no configuration is ever clobbered.

---

## Repository Architecture

```text
myLinux/
├── common/                               # Configurations shared across all builds (stowed to $HOME)
│   ├── .bashrc                           # Unified interactive bash setup (git-aware prompt, colors, paths)
│   ├── .bash_aliases                     # Global aliases, shortcuts, and repo quick-jumps
│   ├── .msmtprc.example                  # Template configuration for msmtp Gmail alerts
│   ├── .tmux.conf                        # Unified tmux multiplexer theme and configuration
│   ├── bin/                              # User binaries stowed to ~/bin (in PATH)
│   │   ├── encodeLinux.sh                # DVD transcode automation (outputs to ~/Videos/encodeLinux)
│   │   ├── Fast 480p30.json              # HandBrakeCLI encoding preset
│   │   ├── fetch_subtitles.py            # Automated English subtitle fetcher
│   │   ├── jobStat.sh                    # Transcode progress status reporter
│   │   ├── Rclone                        # Google Drive mount and VFS cache refresh automation
│   │   ├── run_time.sh                   # Video duration / ffprobe inspector
│   │   ├── stripit.sh                    # Video filename sanitization tool
│   │   └── weather_clock.sh              # Console clock and wttr.in weather fetcher
│   ├── Desktop/
│   │   └── GnuCash-Joint.desktop         # Desktop launcher/widget for GnuCash Joint with cloud refresh
│   ├── .config/
│   │   ├── alacritty/
│   │   │   └── alacritty.toml            # Alacritty terminal settings (Catppuccin Mocha, JetBrains Mono)
│   │   ├── autostart/
│   │   │   └── rclone.desktop            # Universal Google Drive mount on login (~/bin/Rclone)
│   │   ├── fastfetch/
│   │   │   └── config.jsonc              # Fastfetch system information card
│   │   ├── gnucash/
│   │   │   └── refresh-joint.conf        # Configuration for GnuCash Joint Google Drive sync
│   │   ├── gtk-3.0/
│   │   │   └── settings.ini              # GTK-3 dark mode enforcement
│   │   ├── gtk-4.0/
│   │   │   └── settings.ini              # GTK-4 dark mode enforcement
│   │   └── systemd/
│   │       └── user/
│   │           ├── finance-sleep-lock.service # Auto-lock vaults on suspend/sleep
│   │           ├── security-scan.service     # System & antivirus audit service
│   │           └── security-scan.timer       # Weekly periodic scan timer
│   └── .local/
│       ├── bin/
│       │   ├── gg                        # Launcher for Dave G's custom git_gui from myComputer
│       │   ├── gnucash-refresh           # Safe cloud refresh engine & launcher for GnuCash & budget ODS
│       │   ├── sys-security-scan         # Cross-distro antivirus, rootkit & system audit scanner
│       │   ├── sys-update                # Universal package & flatpak updater (Arch + Ubuntu)
│       │   └── dotfiles                  # myLinux repository management CLI (sync, daemon, autostart)
│       └── share/
│           ├── applications/
│           │   └── GnuCash-Joint.desktop # App menu launcher & pinned panel widget
│           └── gnucash/                  # GnuCash shared book settings
│               └── books/
│                   └── Gutz_joint.gnucash.gcm
├── autostart-cosmic/                     # CachyOS COSMIC desktop startup files (stowed to $HOME)
│   └── .config/
│       └── autostart/
│           └── caffeine.desktop          # Idle sleep / screensaver prevention for COSMIC
├── autostart-gnome/                      # Lubuntu / Ubuntu GNOME startup files (stowed to $HOME)
│   └── .config/
│       └── autostart/
│           └── gnome-session-init.desktop # GNOME-specific session autostart hooks
├── autostart-plasma/                     # Lubuntu KDE Plasma startup files (stowed to $HOME)
│   └── .config/
│       └── autostart/
│           ├── firefox.desktop           # Firefox autostart for Plasma session
│           └── thunar.desktop            # File manager autostart for Plasma session
├── rclone-backup/                        # Daily automated rclone copy daemon (stowed to $HOME)
│   ├── .config/
│   │   ├── rclone/
│   │   │   └── daily-copy.conf           # Config file for daily copy sources, destination, and flags
│   │   └── systemd/
│   │       └── user/
│   │           ├── rclone-daily-backup.service # Oneshot systemd user service executing copy
│   │           └── rclone-daily-backup.timer   # Systemd user timer triggering daily (Persistent=true)
│   └── .local/
│       └── bin/
│           └── rclone-daily-backup       # Safe copy runner with flock, timeout, logs, & notifications
├── scripts/
│   ├── bootstrap.sh                      # Main idempotent onboarding & setup script
│   ├── sync.sh                           # Sync changes from Git, re-stow, and optional package upgrade
│   ├── backup.sh                         # Safety backup engine for existing non-symlink dotfiles
│   ├── clean_root.sh                     # Root (/) & systemd-homed loopback cleanup + fstrim utility
│   ├── tune_homed_encryption.sh          # Reversible systemd-homed LUKS & eMMC I/O performance tuner
│   ├── install_fonts.sh                  # Installs JetBrains Mono Nerd Font cross-platform
│   ├── install_secure_cam.sh             # Automated security camera (motion + motionEye) installer
│   ├── setup_appearance.sh               # Enforces dark mode (GTK, KDE Plasma, LXQt)
│   ├── security_scan.sh                  # Wrapper entrypoint for sys-security-scan
│   └── link_mycomputer.sh                # Verifies and links resources with the myComputer repo
└── README.md
```

---

## Initial Setup & Deployment

To configure a new Linux install (or align an existing one):

```bash
# 1. Clone the repository into your standard GitHub directory:
mkdir -p ~/Documents/GitHub
cd ~/Documents/GitHub
git clone https://github.com/davegutz/myLinux.git   # or: git clone git@github.com:davegutz/myLinux.git
cd myLinux

# 2. Run the bootstrap manager:
./scripts/bootstrap.sh
```

### What Bootstrap Automates:
1. **Package Discovery & Installation**: Installs `git`, `stow`, `alacritty`, `tmux`, `zoxide`, `curl`, build tools, `msmtp`, `rclone`, and `fuse3` using `pacman` on CachyOS/Arch or `apt` on Lubuntu/Ubuntu.
2. **Safe Dotfile Backup**: Detects any existing unmanaged files in `$HOME` (e.g. `.bashrc`, `.bash_aliases`) and backs them up to `~/.dotfiles_backup/backup_<timestamp>/`.
3. **Target Structure Creation**: Creates essential local directories (`~/.config/alacritty`, `~/.local/bin`, etc.) so GNU Stow symlinks individual configuration files rather than entire directory hierarchies.
4. **GNU Stow Symlinking**: Links `common/*` cleanly into `$HOME`.
5. **Font Installation**: Installs `JetBrains Mono Nerd Font` and rebuilds the font cache for consistent rendering and icon glyphs.
6. **Dark Theme Enforcement**: Applies dark mode settings across GTK (`gsettings` / `settings.ini`), KDE Plasma (`plasma-apply-colorscheme BreezeDark`), and LXQt.

---

## Daily Operations & Commands

Once deployed, the following utilities and aliases are available in any terminal:

| Command / Alias | Action |
|-----------------|--------|
| `encodeLinux.sh` | Transcodes DVD discs to `.m4v` and fetches `.en.srt` subtitles into `~/Videos/encodeLinux` |
| `weather_clock.sh` | Displays current time, date, and local temperature from wttr.in |
| `mylinux-sync` / `dotfiles sync` | Pulls latest Git commits and re-stows configurations & active autostart profile |
| `mylinux-update` / `dotfiles update` | Pulls Git changes, re-stows, and runs a full system update (`pacman`/`paru` or `apt` + `flatpaks`) |
| `dotfiles check` | Queries GitHub to see if remote commits or updates are available |
| `dotfiles autostart [DE]` | Stow or switch autostart profile (`cosmic`, `gnome`, `plasma`, `detect`, or `status`) |
| `dotfiles daemon [action]` | Control daily rclone copy daemon (`status`, `enable`, `disable`, `run`, `logs`) |
| `dotfiles security [action]` | Periodic security scanner & audit (`scan`, `timer`, `enable`, `disable`, `logs`) |
| `sys-security-scan` / `sec-scan` | Runs full antivirus (ClamAV), rootkit (rkhunter), package integrity, and network audit |
| `sys-update` | Runs the distribution-aware system updater directly |
| `gg` | Launches Dave G's custom `git_gui.py` GUI tool from `myComputer` |
| `reload` | Reloads `~/.bashrc` in the active shell |
| `suspend` | Calls `suspend_until 14:30` |
| `movmov` | Moves staged media to `/media/daveg/Lib/Movies` |
| `gnucash-refresh` / `gnucash-joint` | Refreshes `Gutz_joint.gnucash` and budget `.ods` files from Google Drive and opens GnuCash |
| `Rclone` | Mounts Google Drive (`gdrive:`) to `~/gdrive` with disk-aware VFS cache (`2G` on Lubuntu/small partitions, `50G` on large workstations) and warms directory tree |
| `cdmylinux` / `cdcomp` | Quickly changes directory to `myLinux` or `myComputer` |
| `gs`, `ga`, `gc`, `gp`, `gl`, `gd` | Standard Git shortcuts (`status`, `add`, `commit`, `push`, `pull`, `diff`) |

---

## Auto-Startup Management Across Desktop Environments

Linux desktop environments follow the [XDG Desktop Autostart Specification](https://specifications.freedesktop.org/autostart-spec/latest/). Files in `~/.config/autostart/*.desktop` are read and launched on user login.

GNU Stow manages autostart entries modularly so you can maintain common items across all machines while isolating DE-specific applications:

1. **Shared Autostart (`common/`)**:
   - `common/.config/autostart/rclone.desktop`: Mounts Google Drive (`~/bin/Rclone`) to `~/gdrive` across all systems.
2. **CachyOS COSMIC (`autostart-cosmic/`)**:
   - `autostart-cosmic/.config/autostart/caffeine.desktop`: Desktop idle lock / sleep inhibitor.
   - Restricted with `OnlyShowIn=COSMIC;`.
3. **Lubuntu GNOME (`autostart-gnome/`)**:
   - `autostart-gnome/.config/autostart/gnome-session-init.desktop`: GNOME session startup hooks.
   - Restricted with `OnlyShowIn=GNOME;`.
4. **Lubuntu KDE Plasma (`autostart-plasma/`)**:
   - `autostart-plasma/.config/autostart/firefox.desktop`: Auto-launches Firefox on session login.
   - `autostart-plasma/.config/autostart/thunar.desktop`: File manager helper.
   - Restricted with `OnlyShowIn=KDE;`.

### Stowing or Switching Autostart Profiles
- **Automatic**: `scripts/bootstrap.sh` and `scripts/sync.sh` automatically detect `$XDG_CURRENT_DESKTOP` or `$DESKTOP_SESSION` and stow the matching profile.
- **Manual CLI**:
  ```bash
  # Check current stowed autostart links:
  dotfiles autostart status

  # Switch or re-stow for a specific DE:
  dotfiles autostart plasma
  dotfiles autostart cosmic
  dotfiles autostart gnome
  ```

---

## Daily Rclone Copy Daemon (`rclone-backup`)

The repository includes a stowed systemd user daemon that performs an automated, optimized `rclone copy` once daily.

### How It Works:
- **Package**: `rclone-backup` is stowed directly into `$HOME`.
- **Systemd User Timer** (`~/.config/systemd/user/rclone-daily-backup.timer`): Triggers daily with `Persistent=true` (if the computer was suspended or powered down at the scheduled time, it triggers immediately upon the next wake/boot).
- **Systemd User Service** (`~/.config/systemd/user/rclone-daily-backup.service`): Runs the backup script at a low CPU/IO priority (`nice 15`, `best-effort 7`) so it never impacts desktop responsiveness.
- **Runner Script** (`~/.local/bin/rclone-daily-backup`):
  - Enforces a single-instance lock (`flock`) to prevent overlapping backup runs.
  - Verifies network connectivity to the rclone remote before starting.
  - Sends desktop notifications on completion or errors via `notify-send`.
  - Appends detailed timestamped logs to `~/.local/state/rclone/daily-backup.log`.

### Customizing Backup Sources and Targets:
Edit `~/.config/rclone/daily-copy.conf` (or create `~/.config/rclone/daily-copy.conf.local` for machine-specific overrides):
```bash
# Target remote and destination directory
RCLONE_REMOTE="gdrive"
RCLONE_DEST="gdrive:DailyBackup"

# Folders to copy daily
BACKUP_SOURCES=(
    "$HOME/Documents"
    # "$HOME/Pictures"
    # "/media/daveg/Lib/Movies"
)

# Tuned transfer parameters
RCLONE_FLAGS=(
    --drive-chunk-size 128M
    --transfers 4
    --checkers 8
    --retries 3
    --stats 30s
    --fast-list
)
```

### Daemon Management Commands:
```bash
# View timer schedule and service status:
dotfiles daemon status

# Run a backup immediately on demand:
dotfiles daemon run

# View live / recent backup execution logs:
dotfiles daemon logs

# Enable or disable the daily timer:
dotfiles daemon enable
dotfiles daemon disable
```

> [!TIP]
> If you want the daily timer to execute even when you are logged out of your graphical desktop session, enable systemd user lingering:
> ```bash
> loginctl enable-linger $USER
> ```

---

## Periodic Security & Antivirus Audit (`sys-security-scan`)

The repository includes a cross-distribution security scanner and system audit tool (`sys-security-scan`) designed to run on-demand or periodically on **CachyOS** (Arch-based) and **Lubuntu / Ubuntu** (Debian-based), with tailored diagnostics for **KDE Plasma** and **Lubuntu X11**.

### Audit Workflows Executed:
1. **Package Discovery & Prerequisites:**
   - **CachyOS**: Verifies and installs `clamav` and `rkhunter` via `sudo pacman -S --needed clamav rkhunter`.
   - **Lubuntu**: Verifies and installs `clamav`, `clamav-daemon`, and `rkhunter` via `sudo apt update && sudo apt install clamav clamav-daemon rkhunter -y`.
2. **Virus Signature Updates (`freshclam`):**
   - Automatically handles daemon file-locking (`clamav-freshclam.service`) on Debian/Ubuntu/Arch systems and runs `sudo freshclam`.
3. **Filesystem Antivirus Scan (`clamscan`):**
   - Runs `sudo clamscan -r --infected <target_directory>` (scans `/home/$USER/` by default, or `--dir <path>`).
   - Alerts if infected files or signatures are found.
4. **Rootkit Audit (`rkhunter`):**
   - Updates the known-good file properties database (`sudo rkhunter --propupd`).
   - Runs the non-interactive system check (`sudo rkhunter --check --sk`).
5. **Package Database & File Integrity:**
   - **CachyOS**: Runs `sudo pacman -Qk` to inspect missing or altered package files.
   - **Lubuntu**: Runs `sudo dpkg -V` (and `sudo debsums -c` if present) to audit Debian package checksums.
6. **Network Connections & Listening Sockets:**
   - Runs `sudo ss -tupn` to inspect active established TCP/UDP sockets and process owners.
   - Summarizes all open listening ports (`sudo ss -tulpn`).
7. **Desktop Environment & Display Server Checks:**
   - **KDE Plasma (`--plasma`)**: Audits screen locker active state (`qdbus org.freedesktop.ScreenSaver /ScreenSaver GetActive`), inspects Plasma autostart entries, and delivers passive notifications via `kdialog` / `notify-send`.
   - **Lubuntu X11 (`--x11`)**: Audits `xhost` access control (flags if access control is disabled) and checks if the X11 display server is exposing remote TCP ports (6000-6063).

### Usage & Commands:

```bash
# Run standard audit (auto-detects CachyOS vs Lubuntu, Plasma vs X11):
sys-security-scan        # or 'sec-scan' or 'dotfiles security scan'

# Run with explicit distro / desktop options:
sys-security-scan --cachyos --plasma
sys-security-scan --lubuntu --x11

# Scan a custom folder:
sys-security-scan --dir /home/daveg/Downloads

# Run without re-checking package manager installations (fast / cron mode):
sys-security-scan --skip-install

# View the latest audit log file:
dotfiles security logs   # or: cat $(sys-security-scan --log)
```

### Scheduling Periodic Scans:

* **Systemd User Timer (`security-scan.timer`):**
  A pre-configured systemd timer triggers a weekly background audit on Sundays at 03:30 AM with persistent catch-up if the machine was powered off.
  ```bash
  # Enable weekly timer:
  dotfiles security enable    # or: sys-security-scan --timer enable

  # Check timer status and next scheduled run:
  dotfiles security timer     # or: sys-security-scan --timer status

  # Disable timer:
  dotfiles security disable   # or: sys-security-scan --timer disable
  ```

* **System / Root Crontab (Optional for unattended full sudo runs):**
  To run fully automated without sudo password prompts, place an entry in `/etc/cron.weekly/security-scan`:
  ```bash
  sudo ln -sf /home/daveg/.local/bin/sys-security-scan /etc/cron.weekly/security-scan
  ```

---

## GnuCash Joint Auto-Refresh Desktop Widget

A desktop widget / launcher and bidirectional synchronization engine maintained via GNU Stow under `common/`. It manages local copies of the joint accounting book and budget spreadsheets from Google Drive before, during, and after GnuCash runs.

### Features:
- **Cloud Synchronization**: Pulls latest versions before launch and automatically pushes saves back to Google Drive (`gdrive:Finance remote/Gutz_joint_gnucash`).
- **Dedicated Remote Folder**: Directly targets `Finance remote/Gutz_joint_gnucash` with no searching or scanning across other cloud directories.
- **In-Session Save Watcher**: While GnuCash is running, a supervisor monitor watches for local saves (Ctrl+S) and automatically pushes changes to Google Drive after a 5-second write debounce.
- **Post-Session Exit Sync**: On closing GnuCash, a guaranteed final sync flushes any updated files to Google Drive.
- **Zombie-Free Process Lifecycle**: The watcher process is strictly bound to GnuCash's PID with signal traps (`SIGTERM`, `SIGINT`, `EXIT`), ensuring no orphaned daemons or zombie processes linger after closing.
- **Cloud Session Lock (`.session_lock`)**: Prevents conflicting edits between dual-boot or separate Linux distributions. Alerts the user if another machine currently has GnuCash open and offers override/cancel options.
- **Safety Pre-Backups**: Automatically creates timestamped copies of local files in `~/Documents/Gutz_joint_gnucash/.backups/` and cloud backups in `gdrive:.../.backups/` before applying changes (retaining 10 backups).
- **Concurrency & Stale Lock Protection**: Detects local running instances and cleans up stale `.LCK` files left by power loss or crashes.
- **Integrated Process Monitor**: Automatically launches inside your desktop's terminal emulator (`konsole` on CachyOS, `qterminal` on Lubuntu) with live PID display and timestamped save logs. Minimize anytime while working, or close the terminal to safely save and exit.
- **Desktop Widget & Actions**:
  - Direct launcher on the Desktop (`~/Desktop/GnuCash-Joint.desktop`).
  - System application menu launcher (`~/.local/share/applications/GnuCash-Joint.desktop`).
  - Right-click desktop actions:
    - **Launch Silently (No Terminal)** (runs background sync without a visible window)
    - **Refresh from Google Drive Only** (pull without launching)
    - **Open GnuCash Folder** (opens local directory in file manager)
    - **Open Budget Spreadsheets** (opens both `.ods` files in LibreOffice Calc)
    - **Release Cloud Lock** (1-click unlock for stale cloud tokens)

### Configuration (`~/.config/gnucash/refresh-joint.conf`):
```bash
# Target local directory and files
LOCAL_DIR="$HOME/Documents/Gutz_joint_gnucash"
GNUCASH_FILE="Gutz_joint.gnucash"
SPREADSHEET_FILES=(
    "budget avg less invest.ods"
    "categories_as_budget_20220101-20240301.ods"
)

# Dedicated remote folder on Google Drive
GDRIVE_MOUNT="$HOME/gdrive"
REMOTE_BASE_PATH="Finance remote"
REMOTE_FOLDER="Gutz_joint_gnucash"

# Safety backups & cloud tokens
CREATE_BACKUP=true
BACKUP_DIR="$LOCAL_DIR/.backups"
MAX_BACKUPS=10
REMOTE_BACKUP=true
REMOTE_LOCK_ENABLED=true
STALE_LOCK_HOURS=6

# Bidirectional sync settings
SYNC_ON_SAVE=true
DEBOUNCE_SECONDS=5
SYNC_ON_EXIT=true
NOTIFY=true

# Terminal process monitor settings
TERMINAL_MONITOR=true
HOLD_TERMINAL=true
HOLD_SECONDS=3
HOLD_ON_ERROR=true
```
Create `~/.config/gnucash/refresh-joint.conf.local` for machine-specific overrides.

### CLI Usage:
```bash
# Check current local vs remote synchronization & cloud lock status:
gnucash-refresh --status

# Launch with integrated process monitor:
gnucash-refresh

# Run silently in background without terminal window:
gnucash-refresh --no-terminal

# Simulate refresh without writing files:
gnucash-refresh --dry-run

# Refresh cloud files without opening GnuCash:
gnucash-refresh --refresh-only

# Force release any stale cloud session lock:
gnucash-refresh --unlock

# Open the two budget spreadsheets in LibreOffice Calc:
gnucash-refresh --open-ods

# Open the local documents directory:
gnucash-refresh --open-folder
```

---

## Disk Space Recovery & `systemd-homed` Encryption I/O Optimization

On compact eMMC laptops (such as the Lenovo Celeron N4120 running Lubuntu 24.04 on a 64 GB `/dev/mmcblk0p2` drive), `$HOME` (`/home/daveg`) is often mounted as a `systemd-homed` LUKS2 container (`/dev/mapper/home-daveg`) backed by a sparse loopback image file (`/home/daveg.home`) stored directly on the root (`/`) filesystem.

### 1. Reclaiming Root (`/`) & Loopback Disk Space (`scripts/clean_root.sh`)
When files are deleted inside `/home/daveg`, the backing file `/home/daveg.home` on `/` retains those allocated blocks until `fstrim` punches sparse holes back into the loopback image. Combined with `snapd` retaining old `.snap` revisions and `apt` caching `.deb` packages, `/` can hit 98%+ usage (`E: You don't have enough free space in /var/cache/apt/archives/`) even when `/home/daveg` shows plenty of free space.

Run the automated cleanup script at any time:
```bash
~/Documents/GitHub/myLinux/scripts/clean_root.sh
```
**What `clean_root.sh` does:**
1. Cleans `/var/cache/apt/archives` (`apt-get clean`) or `pacman` cache (`paccache`).
2. Purges orphaned packages and old kernels (`apt-get autoremove --purge -y`).
3. Vacuums systemd journal logs to `50M` and deletes rotated `/var/log/*.gz` and `/var/crash` files.
4. Purges `/var/lib/snapd/cache/*` and removes all `disabled` (superseded) Snap revisions while keeping active Snap versions untouched.
5. Clears `~/.cache/rclone`, `~/.cache/thumbnails`, and `~/.local/share/Trash`.
6. Runs `sudo fstrim -v "$HOME"` and `sudo fstrim -v /` to punch sparse holes in `/home/daveg.home` and immediately return freed `$HOME` blocks back to `/`.

---

### 2. `systemd-homed` LUKS & eMMC I/O Performance Tuning (`scripts/tune_homed_encryption.sh`)

#### Why Loopback Encryption Slows Down Small Random Writes (~15%–25%)
* **AES Cipher Overhead (~1%–3%):** Even low-power CPUs like the Intel Celeron N4120 include hardware **AES-NI** (`aes`) and **SHA-NI** (`sha_ni`) instructions capable of ~1.2–1.8 GB/s—far faster than eMMC flash storage.
* **Loopback + Double Filesystem Overhead (~10%–25%):** Because `/home/daveg` is a filesystem inside `/dev/mapper/home-daveg` $\rightarrow$ `dm-crypt` $\rightarrow$ `/dev/loop` $\rightarrow$ `/home/daveg.home` $\rightarrow$ `/` ext4, every random write or metadata update (IDE indexing, browser SQLite writes, `git`, Rclone cache) passes through two filesystem layers and `dm-crypt`'s asynchronous kernel workqueues.

#### What the Optimizer Changes (Fail-Safe & Non-Destructive)
`scripts/tune_homed_encryption.sh` **never** modifies LUKS keyslots or `systemd-homed`'s signed `.identity` record (so it cannot lock you out of your account). Instead, it installs a lightweight post-mount systemd unit (`/etc/systemd/system/homed-io-tune-daveg.service`, triggered `After=home-daveg.mount` with fail-safe `ExecStart=-...` directives) that applies two live kernel optimizations:
1. **`mount -o remount,noatime /home/daveg`**: Eliminates access-timestamp disk writes on every file read inside `/home/daveg`.
2. **`cryptsetup refresh --perf-no_read_workqueue --perf-no_write_workqueue --allow-discards home-daveg`**: Bypasses `dm-crypt`'s redundant read/write kernel workqueues so hardware AES-NI encryption runs inline on the calling CPU thread without context-switching latency, while keeping TRIM/discard active.

#### Usage & Recovery Commands
```bash
# 1. Apply the optimizations now and enable across reboots:
~/Documents/GitHub/myLinux/scripts/tune_homed_encryption.sh --apply

# 2. Check active mount flags and dm-crypt table flags:
~/Documents/GitHub/myLinux/scripts/tune_homed_encryption.sh --status

# 3. Revert back to stock defaults at any time (1 command, no reboot required):
~/Documents/GitHub/myLinux/scripts/tune_homed_encryption.sh --revert
```

#### Manual Emergency Recovery (Without the Script)
If you ever want to revert manually from any root shell or recovery terminal:
```bash
sudo systemctl disable --now homed-io-tune-daveg.service
sudo rm -f /etc/systemd/system/homed-io-tune-daveg.service
sudo systemctl daemon-reload
sudo mount -o remount,relatime /home/daveg
sudo cryptsetup refresh --allow-discards home-daveg
```

---

### 3. Prevent Hanging / Infinite-Spinning Shutdowns (`--auto-resize-mode=grow`) & SDDM Login Cleanup
By default, `systemd-homed` uses `shrink-and-grow` mode on BTRFS loopback containers, causing `systemd-homework` to shrink `/home/daveg.home` and relocate tens of thousands of BTRFS extents on every logout or shutdown. On eMMC storage, this causes shutdowns to spin for several minutes.

1. **Configure `systemd-homed` to only grow the container automatically** (and rely on `clean_root.sh` / `fstrim` to punch sparse holes back to `/`):
   ```bash
   sudo homectl update daveg --auto-resize-mode=grow
   ```

2. **Show `systemd-homed` users on SDDM while hiding `nobody` (UID 65534):**
   Because `systemd-homed` assigns UIDs in the `60001`–`60513` range (e.g., `60224`), raising `MaximumUid` to `65535` accidentally exposes the built-in `nobody` account (`65534`) on the login screen. Cap `MaximumUid` at `60513` and explicitly hide `nobody`:
   ```bash
   sudo nano /etc/sddm.conf
   ```
   ```ini
   [Users]
   MinimumUid=1000
   MaximumUid=60513
   HideUsers=nobody
   ```

3. **Remove temporary setup accounts (e.g., `tempadmin`):**
   After confirming `daveg` has working `sudo` privileges (`groups daveg && sudo -v`), remove unused setup accounts so lingering background sessions do not hit the 90s systemd stop timeout on shutdown:
   ```bash
   sudo loginctl terminate-user tempadmin
   sudo deluser --remove-home tempadmin
   ```

---

### 4. Lubuntu (LXQt) Wi-Fi Stability & Network Guard
On Lubuntu 24.04 laptops (e.g., Lenovo with Intel Wireless-AC 9560 / `iwlwifi`), intermittent Wi-Fi / DNS drops (`DNS_PROBE_FINISHED_NO_INTERNET`) are caused by three specific conflicts. `scripts/bootstrap.sh` automatically guards against the first two when running on Lubuntu/LXQt:

1. **Competing DHCP Clients (`dhcpcd5` vs. `NetworkManager`):**
   * **Issue:** Lubuntu uses `NetworkManager` by default. If `dhcpcd5` is installed (`sudo apt install -y dhcpcd5`), `dhcpcd.service` runs in parallel with `NetworkManager`, acquires a second IP on the same Wi-Fi interface, and repeatedly flushes the default gateway (`deleting default route via ...`) during lease checks.
   * **Automated Guard & Manual Fix:** `scripts/bootstrap.sh` automatically stops and disables `dhcpcd` on Lubuntu if `NetworkManager` is active. To purge manually:
     ```bash
     sudo systemctl stop dhcpcd
     sudo systemctl disable dhcpcd
     sudo apt purge -y dhcpcd5 dhcpcd
     ```
2. **Aggressive Wi-Fi Power Saving (`wifi.powersave = 3`):**
   * **Issue:** Default Wi-Fi power management (`3`) causes latency spikes and dropped beacon frames on Intel (`iwlwifi`) chipsets.
   * **Automated Guard & Manual Fix:** `scripts/bootstrap.sh` automatically updates `/etc/NetworkManager/conf.d/default-wifi-powersave-on.conf` on Lubuntu from `wifi.powersave = 3` to `wifi.powersave = 2` (disabled).
     ```bash
     sudo sed -i 's/wifi.powersave = 3/wifi.powersave = 2/' /etc/NetworkManager/conf.d/default-wifi-powersave-on.conf
     sudo systemctl restart NetworkManager
     ```
3. **Duplicate Wi-Fi Connection Profiles (`nm-tray`):**
   * **Issue:** Multiple saved profiles for the same SSID with auto-connect enabled can cause `nm-tray` to disconnect and switch between profiles.
   * **Fix:** List connection profiles and delete redundant UUIDs:
     ```bash
     nmcli connection show
     sudo nmcli connection delete <DUPLICATE_UUID>
     ```

---

## Machine-Specific Customization (`.bashrc.local`)

To add machine-specific exports, unique API tokens, or hardware-specific aliases without committing them to the shared repository:

1. Create a `~/.bashrc.local` file:
   ```bash
   nano ~/.bashrc.local
   ```
2. Add your machine-specific settings (e.g., custom environment variables, special monitor settings).
3. The shared `common/.bashrc` automatically detects and sources `~/.bashrc.local` if it exists.

---

## Adding New Dotfiles to `common/`

To add a new shared configuration (for example, `~/.nanorc` or `~/.config/htop/htoprc`):

1. Mirror the path inside `common/`:
   ```bash
   mkdir -p ~/Documents/GitHub/myLinux/common/.config/htop
   cp ~/.config/htop/htoprc ~/Documents/GitHub/myLinux/common/.config/htop/
   ```
2. Back up or remove the original file in `$HOME` so Stow can link it:
   ```bash
   rm ~/.config/htop/htoprc
   ```
3. Re-run Stow:
   ```bash
   cd ~/Documents/GitHub/myLinux
   stow -v -R -t "$HOME" common
   ```
4. Commit and push the changes:
   ```bash
   git add common/.config/htop/htoprc
   git commit -m "Add htop configuration to common dotfiles"
   git push
   ```

---

## Security Camera & NVR Automation (`scripts/install_secure_cam.sh`)

Automates the installation, configuration, and service management for a local USB/Wi-Fi security camera running **motion** and **motionEye** (as documented in [`myComputer/INSTALL_secure_cam.md`](../myComputer/INSTALL_secure_cam.md)).

### Automated Setup
Run the installer at any time:
```bash
~/Documents/GitHub/myLinux/scripts/install_secure_cam.sh
```
*(Or include during initial setup: `./scripts/bootstrap.sh --with-secure-cam`)*

### What the Script Automates:
1. **System Dependencies**: Installs `motion`, `ffmpeg`, `v4l-utils`, `feh`, and Python libraries across Debian/Ubuntu and Arch/CachyOS.
2. **Dedicated Environment**: Isolates motionEye inside a dedicated `/opt/motioneye` virtual environment and exposes `/usr/local/bin/meyectl`.
3. **Service Management**: Creates and enables `/etc/systemd/system/motioneye.service` running as the system `motion` user, granting group access to your user.
4. **Configuration Restore & Codec Hardening**: Restores `motioneye-config.tar.gz` from `myComputer` if available, and guarantees software `mp4` (H.264) encoding is set (preventing hardware `v4l2m2m`/`omx` encoder failures on x86_64 machines).
5. **Local Capture Fallbacks**: Pre-configures `~/camera_captures`, generates the motion privacy mask (`~/.local/mask.pgm`), and writes `~/.local/secure_cam.conf`.
6. **Tailscale Remote Mesh VPN**: Installs Tailscale via the official installer (`curl -fsSL https://tailscale.com/install.sh | sh`), activates `tailscaled`, and connects the node for remote access.
7. **Firewall Setup**: Automatically opens port `8765/tcp` in `ufw` if the firewall is active.

### Accessing the Web Dashboard
* **Local LAN**: `http://localhost:8765` or `http://<machine-ip>:8765`
* **Tailscale**: `http://<tailscale-ip>:8765` (or `http://omen-cachyos-x8664:8765`)
* **URL Parameter Auto-Login**: Navigating to `http://<host>:8765/?user=<username>&pass=<password>` automatically validates credentials, issues a 30-day session cookie, and opens the dashboard without any login dialog.
* **Guest Viewer Mode**: The web dashboard opens directly in viewer mode with no password prompt. To change settings or manage cameras, tap the Switch User icon in the top-left (or visit `?admin=1`) and log in as `admin`.

### Push Notifications (`ntfy.sh`)
* **Dedicated Topic**: `gutz_camera_alerts` (configured via `/etc/motioneye/ntfy_topic`).
* **Mobile Alerts**: In the free **ntfy** app (Android/iOS) or web browser at `https://ntfy.sh/gutz_camera_alerts`, subscribe to `gutz_camera_alerts`.
* **Instant Action**: Every motion alert fires an instant push notification containing a direct link that opens live surveillance and recordings.

### Mobile Setup (Phone via Tailscale)
1. Install Tailscale from Google Play Store or Apple App Store.
2. Sign in as the designated Tailscale user: `davegutz2006@gmail.com`.
3. Connect Tailscale VPN switch to Active.
4. In phone browser (Chrome/Safari), navigate to `http://<tailscale-ip>:8765` (or tap an alert from ntfy/Gmail).
5. The camera viewer loads automatically with no password required.
6. *(Optional)* Tap menu (⋮) -> **Add to Home screen** in Chrome to launch it like a native mobile app.

### Gmail Motion Notification Filters & App Token
* **Designated Sender & App Token**: motionEye sends email notifications via Gmail SMTP (`smtp.gmail.com:587`, TLS enabled) under `davegutz2006@gmail.com`. Google requires a 16-character App Password generated at [https://myaccount.google.com/apppasswords](https://myaccount.google.com/apppasswords) (2FA must be enabled).
* **Targeted Recipients**: Configured in `motioneye-config.tar.gz` for `davegutz2006@gmail.com` and `kpeanes@gmail.com`.
* **Inbox Filtering**: In Gmail for each targeted account:
  1. Open Settings -> **Filters and Blocked Addresses** -> **Create a new filter**.
  2. Set **From** to `davegutz2006@gmail.com` and/or **Subject** containing `motion_start` / `Camera1`.
  3. Action: **Apply the label** (e.g. `Camera-Alerts`), **Skip the Inbox (Archive it)**, and **Never send it to Spam**.

### Companion CLI Commands
The shared `common` dotfiles package includes helper utilities stowed into `~/.local/bin/`:
* **`camera-review`**:
  * `camera-review`: Launch `feh` interactive thumbnail sheet for today's captures.
  * `camera-review --slideshow`: Play captures as a 2 fps flipbook slideshow.
  * `camera-review --vlc`: Queue and play today's `.mp4` video recordings in VLC.
  * `camera-review --dir <path>`: Review a specific captures directory.
* **`camera-timelapse`**:
  * `camera-timelapse [dir] [output.mp4]`: Renders all `.jpg` snapshots into an accelerated 10 fps timelapse video using ffmpeg.
* **`replace`**:
  * `replace <search_string> <replace_string> <file_path...>`: Replaces all occurrences of `search_string` with `replace_string` in-place across specified files (supports `*` and `?` wildcards). Also callable via `myLinux replace ...`.

---

## Cross-Linking with `myComputer`

This repository works in tandem with [`myComputer`](../myComputer/README.md). While `myComputer` contains machine-level installation runbooks, hardware notes, and firmware settings, `myLinux` provides the living configuration state deployed onto each active Linux operating system.
