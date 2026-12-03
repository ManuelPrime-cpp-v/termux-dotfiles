# termux-dotfiles

Personal configuration, automation scripts, and Git safety hooks for `ManuelPrime-cpp-v/termux-dotfiles` running on rooted NewTermux (`v2.0.2`) with the Fish shell, Tide prompt, `micro` editor, and `ReSukiSU` root access.

## Repository Layout

- `install.sh` — Bootstraps directories, installs packages, sets `git config --global pull.rebase true`, copies configs, and supports `--dev` for C, C++, Python, and systems tools (`clang`, `cmake`, `ninja`, `gdb`, `python`, `ripgrep`).
- `sync.sh` (`dotsync`) — Runs inside `~/dotfiles`, stages all changes (`git add -A`), commits with an optional message (defaulting to `"Update dotfiles"`), rebases against remote (`git pull --rebase`), and pushes (`git push`).
- `config.fish` & `fish/conf.d/` — Modular Fish configuration:
  - `fish/conf.d/termux.fish` — Ensures `~/storage` is set up in NewTermux, defines `dotsync`, `rsu` (`su -c "PATH=$PREFIX/bin:\$PATH ..."`), wraps `pkg` (`install`, `upgrade`, `up`) to snapshot `pkg list-installed > ~/dotfiles/packages/pkglist.txt`, and prints a startup drift notice if `~/dotfiles` has uncommitted changes or unpushed commits.
  - `fish/conf.d/dev.fish` — Adds `py` (`python3`) and `ccr` (compiles `.c` with `clang -std=c17` or `.cpp` with `clang++ -std=c++20` to `$PREFIX/tmp/ccr_out` and runs the binary).
- `.ssh/config.template` — Template SSH config routing `github.com` to `ssh.github.com` on port `443` with `IdentityFile ~/.ssh/id_ed25519` and `IdentitiesOnly yes` (useful when port `22` is blocked on a network).
- `scripts/backup-root.sh` — Root backup script that archives `/data/data/com.termux/files/home` and `usr` into `/sdcard/NewTermuxBackups/newtermux-root-YYYYMMDD-HHMMSS.tar.gz`, excludes Unix socket files (`-type s`) so `tar` does not fail on live sockets, prunes older archives to keep the 3 newest, and prints the full restore command (`chown` + `restorecon -RF`).
- `.githooks/pre-commit` — Pre-commit guard enabled via `git config core.hooksPath .githooks` that blocks commits containing private key headers (`-----BEGIN ... PRIVATE KEY-----`) or staged files larger than 5 MB.

## Network & SSH Notes (Port 443 and DNS)

- If port `22` is unreachable (`No route to host`), keep `Hostname ssh.github.com` and `Port 443` in `~/.ssh/config` (and `~/.ssh/config.template`).
- Note that `ssh -T git@github.com` returns exit status `1` even when authentication succeeds; run `dotsync` as its own command rather than chaining `ssh -T ... && dotsync ...`.
- If `ssh.github.com` fails to resolve (`Could not resolve hostname`), verify connectivity and set DNS servers in `$PREFIX/etc/resolv.conf` (`nameserver 1.1.1.1` and `nameserver 8.8.8.8`).

## New Device Migration Guide

1. **Install NewTermux & Grant Root:** Install NewTermux (`v2.0.2`), open it once, grant root access in `ReSukiSU`, and ensure storage access (`termux-setup-storage`).
2. **Set Up SSH Key & Port 443 Config:** Generate an `ed25519` key (`ssh-keygen -t ed25519`), add `~/.ssh/id_ed25519.pub` to your GitHub account under **Settings -> SSH and GPG keys**, and copy `.ssh/config.template` to `~/.ssh/config` (`chmod 700 ~/.ssh && chmod 600 ~/.ssh/config`).
3. **Clone & Run Installer:** Clone `git@github.com:ManuelPrime-cpp-v/termux-dotfiles.git` into `~/dotfiles`, run `bash ~/dotfiles/install.sh --dev`, and enable the hook path inside `~/dotfiles` with `git -C ~/dotfiles config core.hooksPath .githooks`.
4. **Restore Full Root Backup (Optional):** After opening NewTermux once and force-stopping it, run the restore command printed by `scripts/backup-root.sh` from root to unpack `home` and `usr` from `/sdcard/NewTermuxBackups`, reset UID/GID ownership (`stat -c "%u:%g" /data/data/com.termux`), and run `restorecon -RF /data/data/com.termux/files`.

## Daily Commands

```fish
dotsync "Describe your change"
rsu
ccr main.cpp
bash ~/dotfiles/scripts/backup-root.sh
```
