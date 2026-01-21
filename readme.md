# Terminal Notify (Windows)

Plays an MP3 notification when long package manager installs finish. The PowerShell hook wraps `npm`, `yarn`, and `pnpm` so you get an audible ping only after a successful install. Playback is fire-and-forget via a small Node script (hidden window, no terminal blocking).

---

## What You Get
- Hooks `npm install|i|ci`, `yarn install|add`, `pnpm install|i|add`
- Only fires on exit code `0`
- Works across all PowerShell hosts for the current user
- Quick installer and clean uninstaller

---

## Requirements
- Windows with audio output
- PowerShell 5.1+ or PowerShell 7+
- Node.js available on `PATH`
- Repo located at `%USERPROFILE%\terminal-notify` (the hook expects this path)

---

## Quick Start (recommended)
1) Open PowerShell in `%USERPROFILE%` and clone/copy the repo to `terminal-notify/`.
2) Allow script execution for this session (optional if already enabled):
   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
   ```
3) Run the guided setup:
   ```powershell
   cd $env:USERPROFILE\terminal-notify
   .\setup.ps1
   ```
   The script checks Node, verifies the bundled MP3, plays a test sound, then installs the profile hook.
4) Restart your terminal (or run `. $PROFILE`) and try `npm install` in any project. You should hear the chime when it finishes successfully.

---

## What Gets Installed
- Hook is appended to your PowerShell profile at `$PROFILE.CurrentUserAllHosts`.
- Hook code lives in `hooks/install-profile-hook.ps1`.
- Sound playback uses `playSound.js` with the default MP3 in `sounds\notification.mp3`.

You can swap the MP3 with any file of your choice; keep the same name or update the path in the hook.

---

## Manual Operations
- Install (without the guided checks):
  ```powershell
  cd $env:USERPROFILE\terminal-notify
  .\hooks\install-profile-hook.ps1
  ```
- Uninstall:
  ```powershell
  cd $env:USERPROFILE\terminal-notify
  .\hooks\uninstall.ps1
  ```

---

## Direct Sound Test / CLI
- Default sound:
  ```powershell
  node .\playSound.js --test
  ```
- Custom file:
  ```powershell
  node .\playSound.js C:\path\to\your.mp3
  ```

---

## Troubleshooting
- No sound: confirm system volume, verify `node` exists on `PATH`, and ensure `sounds\notification.mp3` is present.
- Hook not firing: restart the terminal or reload the profile with `. $PROFILE`. Confirm your repo lives at `%USERPROFILE%\terminal-notify`.
- To inspect or tweak the hook, open `$PROFILE.CurrentUserAllHosts`; the injected section is labeled **Terminal Notify Hook**.

---

## License
MIT