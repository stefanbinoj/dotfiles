# Dotfiles

Personal dotfiles managed with `stow`.

<img width="2880" height="1748" alt="Screenshot 2026-06-21 at 08-32-54" src="https://github.com/user-attachments/assets/350c7d87-70c6-42a9-a2cd-ecdbccf14200" />



\
![stow](https://img.shields.io/badge/managed%20with-stow-8d1cdc?style=flat-square)
![platform](https://img.shields.io/badge/platform-macOS-blue?style=flat-square)

## Layout

```
dotfiles/
├── aerospace/   # Aerospace tiling WM
├── ghostty/     # Ghostty terminal
├── git/         # Global git config
├── karabiner/   # Karabiner-Elements
├── lazydocker/  # Lazydocker TUI
├── lazygit/     # Lazygit TUI
├── nvim/        # Neovim (see nvim/.config/nvim/README.md)
├── packages/    # Homebrew bundle
├── pi/          # pi coding agent
├── raycast/     # Raycast settings (import, not stowed)
├── scripts/     # standalone scripts (not a stow package, run directly)
├── shell/       # zsh + vimrc
├── ssh/         # SSH client config
├── tmux/        # tmux + tmux-sessionizer + project session layout
└── zed/         # Zed editor
```

## Quick Start

```sh
brew install stow
git clone <repo> ~/dotfiles
cd ~/dotfiles
```

Apply individual packages:

```sh
stow --target=$HOME nvim
stow --target=$HOME tmux
stow --target=$HOME aerospace
```


Useful flags:

| Flag | Purpose |
| --- | --- |
| `--restow` | Re-link after editing tracked files |
| `--adopt` | Move conflicting existing files into the repo, then symlink |
| `--simulate` / `-n` | Dry run; show what would happen |
| `--delete` | Remove symlinks for a package |
| `--no-folding` | Symlink individual files, never whole directories (see [Folding](#folding-directory-vs-file-symlinks)) |
| `--verbose` / `-v` | Print every link created or removed |

## Managing packages with stow

> Written for humans **and coding agents**. Follow it step by step when adding or syncing a package.

### How stow maps files

Each top-level folder is a **package**. Inside a package, the folders match the path relative to `$HOME`. `stow` creates symlinks from `$HOME` to the files in the repo:

```
dotfiles/nvim/.config/nvim/init.lua   →   ~/.config/nvim/init.lua
dotfiles/tmux/.tmux.conf              →   ~/.tmux.conf
dotfiles/lazygit/Library/Application Support/lazygit/config.yml
                                      →   ~/Library/Application Support/lazygit/config.yml
```

Rule: **path inside the package = path under `~`.** The package name (`nvim`, `tmux`) is only a label and never appears in `$HOME`.

Always run stow from the repo root with an explicit target, or pass `-d`:

```sh
cd ~/dotfiles && stow -t ~ <package>
stow -d ~/dotfiles -t ~ <package>     # from anywhere
```

### Add a new package (local config → repo)

Example: move `~/.config/btop/btop.conf` into the repo.

```sh
cd ~/dotfiles

# 1. Create the package, mirroring the path under $HOME
mkdir -p btop/.config/btop

# 2. Move the real file(s) into the repo (the originals leave $HOME)
mv ~/.config/btop/btop.conf btop/.config/btop/

# 3. Dry run, then link
stow -n -v -t ~ btop
stow -v -t ~ btop

# 4. Verify: the file in $HOME is now a symlink into ~/dotfiles
ls -la ~/.config/btop/
```

Shortcut with `--adopt`: create the same folder structure with an empty file of the same name, then run `stow --adopt -t ~ btop`. Stow moves the existing file from `$HOME` into the repo, overwriting the placeholder, and links it. **`--adopt` overwrites repo files with the local versions.** Run `git diff` afterwards, and `git checkout -- <file>` for anything you meant to keep from the repo.

A file in the home directory itself (for example `~/.wgetrc`) goes at the package root: `wget/.wgetrc`.

### Add a root dot-directory (`~/.claude`, `~/.agents`, …)

App directories in `$HOME` mix **config** (worth tracking) with **runtime data** (sessions, history, caches, credentials) that must never be committed. Rules:

1. **Track only the config files.** Never move the whole directory.
2. **Always use `--no-folding`** for these packages. Otherwise stow may replace `~/.claude` with a single symlink, and everything the app writes later (sessions, tokens) lands inside the repo.
3. **Add a `.gitignore` entry** for every runtime path, as a safety net.

Example: `~/.claude` (Claude Code):

```sh
cd ~/dotfiles
mkdir -p claude/.claude

# Config only — pick what applies
mv ~/.claude/settings.json      claude/.claude/
mv ~/.claude/keybindings.json   claude/.claude/
mv ~/.claude/CLAUDE.md          claude/.claude/    # if present
mv ~/.claude/skills             claude/.claude/    # your own skills
# never: projects/ sessions/ history.jsonl file-history/ shell-snapshots/
#        session-env/ paste-cache/ cache/ state/ telemetry/ backups/ downloads/
#        plugins/ (installed plugin code) .credentials.json

stow -n -v --no-folding -t ~ claude
stow -v --no-folding -t ~ claude
```

Example: `~/.agents` (shared agent skills and `AGENTS.md`):

```sh
# ~/.agents already contains its own .git. Decide first:
#   either keep it as its own repo (don't stow it), or remove ~/.agents/.git
#   so the files can be tracked here. A nested .git would make git treat the
#   folder as an embedded repo instead of tracking its files.
mkdir -p agents/.agents
mv ~/.agents/AGENTS.md agents/.agents/
mv ~/.agents/skills    agents/.agents/
stow -v --no-folding -t ~ agents
```

Add the runtime paths to `.gitignore`:

```gitignore
claude/.claude/projects/
claude/.claude/sessions/
claude/.claude/history.jsonl
claude/.claude/.credentials.json
```

`pi/` is an existing example of the same pattern. It tracks `settings.json`, `extensions/` and `prompts/`, and `.gitignore` excludes `auth.json`, `sessions/`, `models-store.json` and so on.

### Folding (directory vs. file symlinks)

If a target directory doesn't exist yet, stow links **the whole directory** instead of each file ("tree folding"):

```
~/.config/nvim -> ../dotfiles/nvim/.config/nvim     # folded: one directory link
~/.pi          -> dotfiles/pi/.pi                    # folded: the app writes into the repo
```

- **Folded** is fine for config-only directories (nvim, ghostty, zed). New files added in the repo show up immediately.
- **Not folded** (`--no-folding`) is required when the app also writes runtime data into that directory. `~/.pi` is folded today, so its sessions and auth live in `pi/.pi/` and only `.gitignore` keeps them out of git.
- To switch a package to unfolded: `stow -D -t ~ pkg && stow --no-folding -t ~ pkg`.

### Apps that replace symlinks

Some apps overwrite their config with a regular file (atomic save), which breaks the link. **Karabiner-Elements** is one, and it also keeps two variants (`karabiner.json`, `karabiner-mac-mini.json`). It is **not stowed**. Copy the right file into place instead:

```sh
cp ~/dotfiles/karabiner/.config/karabiner/karabiner.json          ~/.config/karabiner/karabiner.json   # MacBook
cp ~/dotfiles/karabiner/.config/karabiner/karabiner-mac-mini.json ~/.config/karabiner/karabiner.json   # Mac mini
```

After changing settings in the Karabiner UI, copy the file back the other way before committing. Raycast (`raycast.rayconfig`) also works by export/import, not stow.

### Sync repo → local system

**New machine:**

```sh
xcode-select --install
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
brew install stow git
git clone <repo> ~/dotfiles && cd ~/dotfiles
brew bundle --file=packages/bundle

# Dry-run every stowable package first, then link
for pkg in aerospace ghostty git lazydocker lazygit nvim pi shell ssh tmux zed; do
  stow -n -v -t ~ "$pkg"
done
for pkg in aerospace ghostty git lazydocker lazygit nvim pi shell ssh tmux zed; do
  stow -v -t ~ "$pkg"
done

# Not stowed: copy Karabiner, import Raycast (see above)
```

Before stowing onto a machine that already has config, compare the files first. Example: `diff ~/.ssh/config ssh/.ssh/config`. On the current MacBook, `ssh`, `lazygit` and `lazydocker` exist as regular files that differ from the repo, so they aren't linked yet.

If stow reports `existing target is neither a link nor a directory`, a real file is in the way. Either back it up (`mv ~/.zshrc ~/.zshrc.bak`) and run stow again, or use `--adopt` and then `git checkout -- .` to keep the repo versions.

**Existing machine, after `git pull`:**

| Change pulled | What to do |
| --- | --- |
| Edited existing files | Nothing. The symlinks already point to the new content. |
| New files in a **folded** package dir | Nothing. They appear automatically. |
| New files in an **unfolded** package | `stow -R -t ~ <pkg>` |
| New package | `stow -t ~ <pkg>` |
| Files deleted or moved in the repo | `stow -R -t ~ <pkg>`, then check for broken links (below) |
| Karabiner changes | Copy the file again (see above) |

Find broken symlinks left behind after removing files:

```sh
find ~ ~/.config ~/.local/bin -maxdepth 2 -type l ! -exec test -e {} \; -print
```

### Remove a package

```sh
stow -D -t ~ <pkg>              # removes the symlinks only; repo files stay
# to return the files to $HOME as real files:
cp -R <pkg>/. ~/                # then delete the package folder if you no longer want it tracked
```

### Checklist for adding a package

- [ ] Package folder mirrors the path under `$HOME`
- [ ] Only config is tracked. Secrets and runtime data are moved out or listed in `.gitignore`
- [ ] `stow -n -v` dry run is clean
- [ ] `--no-folding` used if the app writes runtime files into that directory
- [ ] `ls -la` confirms the files in `$HOME` are symlinks into `~/dotfiles`
- [ ] `git status` shows no secrets, sessions or caches
- [ ] Added to the **Layout** tree and the **Tools** section of this README

## Screenshots

<table>
<tr>
<td>
    <img width="2880" height="1748" alt="Screenshot 2026-06-21 at 08-30-40" src="https://github.com/user-attachments/assets/6376ecd5-6e31-41ce-acdf-5fb281a32f35" />



</td>
<td>

<img width="2880" height="1748" alt="Screenshot 2026-06-21 at 08-30-54" src="https://github.com/user-attachments/assets/db3c97e1-90c4-4689-b257-8b26d72dd6b4" />

</td>
</tr>
<tr>
<td>
<img width="2880" height="1748" alt="Screenshot 2026-06-21 at 08-11-03" src="https://github.com/user-attachments/assets/4051284f-5a5f-41ac-a2ed-5ead9e29422b" />


</td>
<td>

<img width="2880" height="1748" alt="Screenshot 2026-06-21 at 08-08-50" src="https://github.com/user-attachments/assets/1bd2da48-99ba-415f-8fdb-e937d21c8be7" />

</td>
</tr>

</table>

---


## Tools

### Aerospace — Tiling Window Manager

Config: [`aerospace.toml`](aerospace/.config/aerospace/aerospace.toml)

i3-style tiling window manager for macOS.

- Tiles windows across named workspaces
- Routes Ghostty to workspace 3 and Obsidian to workspace 9 on launch
- Floats System Preferences, Finder, and Preview

### Ghostty — Terminal

Config: [`config`](ghostty/.config/ghostty/config)

GPU-accelerated terminal emulator.

- GitHub Dark Dimmed theme, GeistMono NF font
- Wide-gamut (`display-p3`) colorspace
- Ligatures and cursor-jitter shell-integration disabled
- Reduced scroll multiplier for trackpad comfort

### Git

Config: [`config`](git/.config/git/config), [`work_config`](git/.config/git/work_config)

Global git configuration with a work-specific overlay.

- Base file holds shared aliases and tooling defaults
- `work_config` conditionally applies work identity, signing, and remotes

### Karabiner-Elements

Configs: [`karabiner.json`](karabiner/.config/karabiner/karabiner.json), [`karabiner-mac-mini.json`](karabiner/.config/karabiner/karabiner-mac-mini.json)

Complex key modifications on macOS. Copied into place, not stowed (see [Apps that replace symlinks](#apps-that-replace-symlinks)).

- Caps Lock: Control when held, Escape when tapped
- Left Control + `h`/`j`/`k`/`l` → arrow keys, except in Raycast, VS Code, Zed, Cursor, cmux and terminals (Ghostty, Terminal, iTerm2, kitty, Alacritty, WezTerm, Warp, Hyper, Tabby, Rex), so Vim's Ctrl keys still work there
- `karabiner-mac-mini.json` (Mac mini keyboard) adds Esc → backtick/tilde and Right Control → Right Option

### Lazydocker

Config: [`config.yml`](lazydocker/Library/Application%20Support/lazydocker/config.yml)

Custom TUI for Docker, themed to match the GitHub Dark Dimmed palette.

### Lazygit

Config: [`config.yml`](lazygit/Library/Application%20Support/lazygit/config.yml)

Custom TUI for git, themed to match the GitHub Dark Dimmed palette.

### Neovim

See [`nvim/.config/nvim/README.md`](nvim/.config/nvim/README.md) for the full plugin list, keybindings, and feature breakdown.

### Packages — Homebrew Bundle

[`bundle`](packages/bundle) — `brew bundle` descriptor listing CLIs, casks, and Mac App Store apps.

```sh
brew bundle --file=packages/bundle
```

### pi — Coding Agent

Configs: [`settings.json`](pi/.pi/agent/settings.json), [`extensions/`](pi/.pi/agent/extensions), [`prompts/`](pi/.pi/agent/prompts)

Custom pi coding agent setup.

- Extensions: cost tracking, git status widget, Firecrawl search, tps tracker, update checker, whimsical, yeet
- Prompt templates for code simplification and handoff
- Custom GitHub Dark theme

### Raycast

[`raycast.rayconfig`](raycast/raycast.rayconfig) — Raycast preferences and extension configuration.

### Shell — zsh

Configs: [`.zshrc`](shell/.zshrc), [`.zprofile`](shell/.zprofile), [`.vimrc`](shell/.vimrc)

zsh shell setup.

- [zinit](https://github.com/zdharma-continuum/zinit) plugin manager
- zsh-vi-mode, autosuggestions, syntax highlighting, defer
- robbyrussell prompt with async rendering
- fnm for Node version management, zoxide for smart `cd`

### tmux

Configs: [`.tmux.conf`](tmux/.tmux.conf), [`tmux-sessionizer`](tmux/.local/bin/tmux-sessionizer), [`tmux-sessionizer.conf`](tmux/.config/tmux-sessionizer/tmux-sessionizer.conf), [`.tmux-sessionizer` layout hook](tmux/.tmux-sessionizer)

Terminal multiplexer and fuzzy project/session picker.

- Vi-style pane navigation (`hjkl`) and arrow-key resizing
- `prefix + s` opens ThePrimeagen's `tmux-sessionizer` in a popup
- Picker searches `~/Developer` up to two directory levels deep and `~/dotfiles`
- Newly created project sessions open with a 60/40 left/right layout: terminal on the left, Neovim upper-right, OpenCode lower-right
- Clipboard integration via `xclip` in copy-mode

### Zed

Configs: [`keymap.json`](zed/.config/zed/keymap.json), [`settings.json`](zed/.config/zed/settings.json)

Zed editor keybindings and settings.
