# Linux Defensive Security Rule (Always-On)

> Mandatory security baseline for every Linux desktop application and privileged helper built under this workflow.

## 1. Flatpak `finish-args` Sandbox Discipline
- **Banned by Default:**
  - NEVER add `--filesystem=host`, `--filesystem=home`, or `--socket=fallback-x11` / `--socket=x11` unless a documented feature strictly cannot function without it and the user explicitly approves the exception.
  - NEVER expose `--socket=session-bus` or `--socket=system-bus` wholesale; grant only exact `--talk-name=` / `--own-name=` bus names required.
- **Required Minimum Privilege Pattern:**
  - Prefer `--socket=wayland` (add `--socket=fallback-x11` only if X11 legacy compatibility is explicitly requested).
  - Add `--device=dri` only when OpenGL/Vulkan hardware acceleration or GPU compute is needed.
  - Use **XDG Desktop Portals** (`ashpd` in Rust, `libportal` in C/GTK, `QDesktopServices` / portal D-Bus) for file open/save (`--filesystem=host` replacement), notifications, background execution, screenshots, secrets, and Wayland `GlobalShortcuts`.
- **Mandatory Validation:** Run `flatpak-builder-lint manifest <manifest>` and `flatpak-builder-lint repo <repo>` before release; fix all errors before shipping.

## 2. Polkit & Privilege Separation
- **NEVER run a GUI process as root** (`pkexec gui-app`, `sudo ./app`, or setuid GUI binaries are strictly forbidden — Wayland, X11, GTK, Qt, and Electron/WebKitGTK expose massive attack surface when elevated).
- Split any privileged system operation (network config, disk ops, `/etc` edits, `systemd` unit control) into a minimal, headless D-Bus system helper service or small helper binary.
- Authorize actions via explicit **Polkit `.policy`** files under `/usr/share/polkit-1/actions/`:
  - Default to `<allow_active>auth_admin</allow_active>` or `auth_admin_keep` (never `yes` for destructive or system-wide mutations; `<allow_any>no</allow_any>`, `<allow_inactive>no</allow_inactive>`).
  - Validate, canonicalize, and range-check every parameter received across D-Bus inside the privileged helper before executing syscalls or spawning commands (use `execve` / argv arrays, never shell strings).

## 3. Secrets & Credentials Storage
- **NEVER store API tokens, OAuth refresh tokens, passwords, or private keys in plaintext** inside `~/.config/`, `$XDG_DATA_HOME`, SQLite/JSON settings files, `.env` files, or `GSettings` / `KConfig` / `QSettings`.
- Store secrets exclusively via:
  - **FreeDesktop Secret Service API** (`org.freedesktop.secrets`): use **`oo7`** (Rust, supports both D-Bus keyring and Flatpak encrypted file backend) or **`libsecret`** (C / Python / Vala, or `QtKeychain` in Qt).
  - **XDG Secret Portal** (`org.freedesktop.portal.Secret`) inside Flatpak when per-app encrypted storage is needed without exposing host keyring items.
- Zeroize sensitive key material in memory after use where supported (see `zeroize-audit` skill).

## 4. Crash Triage (`coredumpctl`)
Every segmentation fault, abort (`SIGABRT`), or unexpected native termination MUST be triaged deterministically with `systemd-coredump` rather than guesswork:

1. **List recent dumps:**
   ```bash
   coredumpctl list --since "30 min ago"
   ```
2. **Inspect faulting signal, binary, build ID, and quick stack:**
   ```bash
   coredumpctl info <pid-or-comm>
   ```
3. **Open full multi-thread backtrace with symbols:**
   ```bash
   coredumpctl gdb <pid-or-comm>
   # Inside gdb:
   (gdb) set pagination off
   (gdb) thread apply all bt full
   (gdb) info registers
   ```
4. For C/C++ or `unsafe` Rust crashes, reproduce immediately under AddressSanitizer + UBSan (`-fsanitize=address,undefined`) or `gdb-cli` / `the-art-of-debugging` skills and add a regression test covering the crash trigger.
