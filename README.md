# termux-dotfiles

Personal NewTermux, Fish shell, and root automation configuration for `ManuelPrime-cpp-v/termux-dotfiles`.

## Layout

- `install.sh` — Bootstraps directories, copies configs, sets Git `pull.rebase true`, and supports `--dev` (`clang`, `cmake`, `ninja`, `gdb`, `python`, `ripgrep`).
- `sync.sh` (`dotsync`) — Stages changes in `~/dotfiles`, commits with an optional message, rebases against remote, and pushes.
- `config.fish` & `fish/conf.d/` — Modular Fish configuration (`termux.fish` for `dotsync`, `rsu`, `pkg` tracking, and startup drift checks; `dev.fish` for `py` and `ccr`).
- `.ssh/config.template` — Template SSH config routing `github.com` (`ssh.github.com`) over port `443`.
- `scripts/backup-root.sh` — Root backup script archiving `home` and `usr` to `/sdcard/NewTermuxBackups` (excluding socket files) while keeping the latest 3 archives.

## Common Commands

```fish
bash ~/dotfiles/install.sh --dev
dotsync "commit message"
rsu
bash ~/dotfiles/scripts/backup-root.sh
```
