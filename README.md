# My dotfiles

These are my personal dotfiles: the shell, editor, terminal and tool settings for my development environment.

I use them mainly on macOS, and they have some Linux support: tmux gets an OS-specific config file, `bin/dotfiles-check` suggests Linux package manager commands, and `bin/ubuntu_remote_dev_env` sets up an Ubuntu machine.

They're set up for my own machines, so they aren't meant for anyone else to run, but feel free to browse them for ideas.

## Install

My steps for setting up a new machine, in order:

1. Install [Homebrew](https://brew.sh).
2. Clone the repo to `~/dev/dotfiles`. The path matters: `claude/settings.json` runs its status line from `~/dev/dotfiles/bin/claude-statusline`, and the launchd plist hardcodes a script path under `/Users/oliver.lorton/dev/dotfiles`.
3. Run `brew bundle` from the repo folder to install the packages in the `Brewfile`.
4. Run `bin/dotfiles-symlink` to link the dotfiles into my home folder.
5. Run `pyenv install "$(cat ~/.python-version)"` to install the pinned Python version.
6. Run `source ~/.zshrc`, or open a new shell.

```bash
git clone git@github.com:olorton/dotfiles.git ~/dev/dotfiles
cd ~/dev/dotfiles
brew bundle
bin/dotfiles-symlink
pyenv install "$(cat ~/.python-version)"
source ~/.zshrc
```

On Linux, I install the tools with the system package manager instead of steps 1 and 3; `bin/dotfiles-check` prints a suggested install command for each missing tool.

### What `bin/dotfiles-symlink` does

- Existing files and folders at a link target are moved to `<name>.backup`. Existing symlinks are replaced.
- An existing `~/.config/nvim` folder and `~/.oh-my-zsh` are deleted, not backed up.
- It sets this repo's local git `user.name`, `user.email` and `core.hooksPath` (to `.githooks`).
- It creates `zsh/local` if it is missing.
- cmus, Alacritty and Sublime Text are linked only on macOS. Sublime Text is linked only if its `~/Library/Application Support/Sublime Text` folder already exists.
- `bin/dotfiles-check` runs at the end to list missing CLI tools. I can also run it on its own at any time.

Once the shell is set up, `cdd` changes to the repo folder and `dedit` (or `dotedit`) opens this README in Neovim. Both are aliases in `zsh/aliases`.

## What's inside

Link targets are the ones `bin/dotfiles-symlink` creates. `~/.config` is `$XDG_CONFIG_HOME`, set in `zsh/vars`.

| Path | What it is | Where it ends up |
| --- | --- | --- |
| `zsh/` | Zsh config. `zshrc.symlink` sources `vars`, `aliases`, `zsh-features`, `3rd-party`, `path`, `local`, `ssh-agent` and `prompt`. | `zsh/zshrc.symlink` → `~/.zshrc`, `zsh/local` → `~/.zshrc-local` |
| `git/` | Global git config and ignore file, plus an older pre-commit hook template (`hooks/`, `fail_words`, `fail_branches`). | `git/gitconfig.symlink` → `~/.gitconfig`, `git/gitignore_global` → `~/.gitignore_global` |
| `tmux/` | tmux config, plus one OS-specific file each for macOS and Linux. | `tmux/tmux.conf.symlink` → `~/.tmux.conf`; `tmux/tmux-macosx.conf.symlink` (macOS) or `tmux/tmux-linux.conf.symlink` (Linux) → `~/.tmux.os.conf` |
| `nvim/` | Neovim config, written in Lua. | `nvim/` → `~/.config/nvim` |
| `vim/` | Vim config. `vimrc.symlink` sources `~/.vimrc_basic`. | `vim/vimrc.symlink` → `~/.vimrc`, `vim/vimrc_basic.symlink` → `~/.vimrc_basic` |
| `alacritty/` | Alacritty terminal config. `alacritty.toml` imports `main.toml`, the Everforest theme and `local.toml`. | `alacritty/` → `~/.config/alacritty` (macOS only) |
| `tig/` | tig config. | `tig/tigrc.symlink` → `~/.tigrc` |
| `direnv/` | direnv `layout_poetry` helper, with `resolve_python_version.py` to pick a Python version for a Poetry project. | `direnv/direnvrc.symlink` → `~/.direnvrc` |
| `pyenv/` | The pinned global Python version. | `pyenv/python-version` → `~/.python-version` |
| `cmus/` | cmus music player settings, with F1 to F5 bound to `cmus-switch-library`. | `cmus/rc` → `~/.config/cmus/rc` (macOS only) |
| `sublime_text/` | Sublime Text user settings. | `sublime_text/User/` → `~/Library/Application Support/Sublime Text/Packages/User` (macOS only, and only if the Sublime Text folder already exists) |
| `aider/` | aider config, set up for a local LM Studio model. | `aider/aider.conf.yml` → `~/.aider.conf.yml` |
| `claude/` | Claude Code settings: status line, a sound on Stop, model and theme. | Not linked. The `claude()` wrapper in `zsh/aliases` passes it with `--settings "$DOTFILES/claude/settings.json"`. Its status line runs `~/dev/dotfiles/bin/claude-statusline`. |
| `launchd/` | A launchd agent that runs `bin/backup-llm-chats` every 6 hours. | Not linked. I install it by hand into `~/Library/LaunchAgents`. The plist hardcodes the script path (`/Users/oliver.lorton/dev/dotfiles/bin/backup-llm-chats`), so I check it first. |
| `bin/` | Scripts, see [Scripts](#scripts). | Not linked. `zsh/path` adds `$DOTFILES/bin` to `PATH`. |
| `.githooks/` | This repo's git hooks, see [Checks and hooks](#checks-and-hooks). | Not linked. `bin/dotfiles-symlink` sets this repo's `core.hooksPath` to it. |
| `Brewfile` | Homebrew packages: CLI tools, languages and services such as PostgreSQL, MariaDB and Redis. | Not linked. Used by `brew bundle`. `Brewfile.lock.json` is gitignored. |

## Local overrides

I keep per-machine settings in files that git does not track:

- `zsh/local` → `~/.zshrc-local`: gitignored, and created by `bin/dotfiles-symlink` if missing. `zsh/zshrc.symlink` sources it after `vars`, `aliases`, `zsh-features`, `3rd-party` and `path`, so it can override them (for example `CMUS_LIBRARY_DIR` from `zsh/vars`).
- `~/.gitconfig.local`: not part of the repo; I create it by hand. `git/gitconfig.symlink` includes it.
- `alacritty/local.toml`: gitignored. `alacritty/alacritty.toml` imports it last.

`~/.tmux.os.conf` is not a hand-edited override. It is the OS-specific tmux file (`tmux/tmux-macosx.conf.symlink` or `tmux/tmux-linux.conf.symlink`) that the setup script links, and `tmux/tmux.conf.symlink` sources it when it exists. Running the setup script again replaces it.

## Scripts

Everything in `bin/` is on my `PATH`.

Setup:

- `dotfiles-symlink`: links the dotfiles into place (see [Install](#install)).
- `dotfiles-check`: lists missing CLI tools and suggests how to install each one (Homebrew on macOS; apt, dnf or pacman on Linux).
- `ubuntu_remote_dev_env`: installs a set of dev tools on Ubuntu with apt, including Neovim from its PPA.
- `installgithooks`: legacy helper that symlinks the `git/hooks` template into the current repo's `.git/hooks`. It expects this repo at `~/.dotfiles`, not `~/dev/dotfiles`.
- `nuke-nvim-cached-data`: after asking, deletes Neovim's plugins, state and cache (`~/.local/share/nvim`, `~/.local/state/nvim`, `~/.cache/nvim`).

Git:

- `git-push-check`: lists the repos in `~/dev` that have uncommitted changes and a remote. `--status` prints a cached count; `--list` also shows each repo's changes.
- `prunebranches`: runs `git fetch --prune`, then, after asking, deletes local branches whose upstream is gone, removing their worktrees when they are clean.
- `slgitwt`: symlinks untracked `.envrc`, `.python-version`, `CLAUDE.local.md` and `settings.local.json` files from a `main` worktree into its sibling worktrees.
- `vcs-notifications`: prints how many open GitLab merge requests await my review and how many I have open, cached; configured in `~/.config/vcs-notifications/config.sh`.

tmux:

- `tmux-status-right`: renders the tmux status-right: Claude usage bars, the count of repos with uncommitted changes, and the current cmus track.
- `tmux-cycle-status-lines`: cycles the status bar between 1 and 5 lines tall, to move it clear of the MacBook notch.
- `tmux-move-window-to-session`: moves a window into a session, creating the session if needed.
- `tmux-toggle-pane-title`: sets the pane border colours (green for the active pane).

Claude and AI:

- `claude-statusline`: the Claude Code status line: directory, git branch, model, effort, and context and rate-limit usage.
- `claude-usage`: prints Claude's 5-hour and 7-day usage JSON from the OAuth usage endpoint, cached; used by `tmux-status-right`.
- `backup-llm-chats`: copies `~/.gemini` and `~/.claude` into `~/Backups/LLM-chats` with rsync; run by the launchd agent.

Media:

- `cmus-switch-library`: switches the cmus library to `all`, `main`, `classical`, `jazz` or `rock` under `$CMUS_LIBRARY_DIR`.
- `currentlyplaying`: prints the current cmus track (status, artist, track number, title).
- `flac2mp3`: converts every `.flac` file in the current folder to a 320 kbps MP3, keeping the tags (uses `flac`, `metaflac` and `lame`).

Network and dev tools:

- `decode-jwt`: prints the decoded header and payload of a JWT.
- `pdps`: `docker ps` as a compact table; `pdps unhealthy` shows only restarting, unhealthy or just-started containers.
- `pnmap`: a fast nmap scan of `192.168.2.0/24`.
- `portsinuse`: lists listening ports with `sudo lsof`.
- `sslcertdump`: prints the TLS certificate served by a host on port 443.

Misc:

- `remind_me`: adds an item to macOS Reminders, with the due time parsed by PHP (for example `remind_me "Call back" "tomorrow 8am"`).
- `todoparser`: reads `~/todo.txt` and prints its NEXT (numbered) and BACKLOG (`-`) items.
- `truecolour-test`: prints 16-colour, 256-colour and true-colour test patterns for the terminal.

## Checks and hooks

- `.githooks/post-commit` runs after each commit in this repo, because `bin/dotfiles-symlink` sets `core.hooksPath` to `.githooks`. It checks the files changed in the last commit: Black on Python files and ShellCheck (errors only) on shell scripts, skipping either tool if it isn't installed. It also adds a missing trailing newline to the files it checks, which leaves an uncommitted change. To check every tracked file instead, I run `.githooks/post-commit --all`.
- `bin/dotfiles-check` lists missing CLI tools and how to install them.
- `git/hooks/pre-commit` is an older hook template for other repos, installed with `bin/installgithooks`. It blocks commits on branches listed in `git/fail_branches` and commits whose diff contains a word from `git/fail_words`. It still refers to `~/.dotfiles`.

## Terminal Typefaces

A reference of fonts I've previously used:

- [DOSEGA](https://sourceforge.net/projects/dosega/)
- [M+1m console font](http://sourceforge.jp/projects/mplus-fonts/downloads/62344/mplus-TESTFLIGHT-059.tar.xz/)
- font-meslo-lg-nerd-font

## macOS fixes

### Speed up key repeat

```bash
defaults write NSGlobalDomain KeyRepeat -int 1           # normal minimum is 2 (30 ms)
defaults write NSGlobalDomain InitialKeyRepeat -int 10   # normal minimum is 15 (225 ms)
```

### Fix font rendering on 1080p screens

```bash
defaults -currentHost write -g AppleFontSmoothing -int 0
```

## TODO

- Configure local includes for `vim`, `nvim` and `bin`, as already exist for `zsh` and `alacritty`.
- Show the Python virtual environment in the shell prompt (for example from Poetry or `$VIRTUAL_ENV`).
