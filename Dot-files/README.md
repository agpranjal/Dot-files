# Recreate my Mac terminal

Codex, install and configure the software below on the destination Mac. Reuse existing installations, back up files before replacing them and preserve unrelated settings. Never run sync-dotfiles.sh during setup. It copies in the opposite direction.

| Software | What this repo configures |
| --- | --- |
| iTerm2 and JetBrains Mono Nerd Font | Profiles, appearance, shortcuts and gestures |
| Zsh and Oh My Zsh | Shell startup, aliases, completions, autosuggestions and syntax highlighting |
| Starship | Shell prompt |
| tmux | Key bindings, popups and clipboard picker |
| fzf and fzf-tab | Fuzzy search and completion in Zsh, plus optional Bash integration |
| LunarVim on Neovim | Editor settings, colors, key mappings and plugins |
| LazyGit and Git Delta | Git interface and diff formatting |
| Yazi | File manager, key bindings and tmux integration |

Install only these tools and their required dependencies. The Brewfile includes bat, tree and ripgrep for previews and search. Use the built-in macOS shells. Skip optional development tools, cloud CLIs and language servers mentioned in aliases, completion plugins or editor settings. Report any optional features that remain unavailable.

## 1. Prepare the Mac

Use Zsh as the login shell. Install Xcode Command Line Tools, Homebrew and Python 3.9 or newer. Run the following from the checkout root.

```sh
brew bundle --file="$PWD/Brewfile"
brew --prefix
```

The same files work with different macOS usernames. Zsh discovers Homebrew using PATH or the usual Apple Silicon and Intel locations. For a custom installation, put brew on PATH in ~/.zprofile before starting Zsh. Helpers inherit PATH from the shell that starts tmux. The Brewfile includes iTerm2 and JetBrains Mono Nerd Font. It installs current releases. Consult versions.txt for the source versions if behavior differs.

## 2. Install the dependencies outside Homebrew

Clone these repositories into the indicated locations. For existing checkouts inspect local changes first. For fresh clones use the matching commit in versions.txt when available. Avoid installers that rewrite shell startup files.

| GitHub repository | Destination |
| --- | --- |
| ohmyzsh/ohmyzsh | ~/.oh-my-zsh |
| zsh-users/zsh-autosuggestions | ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions |
| junegunn/fzf | ~/.fzf |
| LunarVim/LunarVim | ~/.local/share/lunarvim/lvim |

Run `~/.fzf/install --bin`. The tmux popups call ~/.fzf/bin/fzf directly. Homebrew supplies fzf-tab and zsh-syntax-highlighting. The remaining enabled Oh My Zsh plugins come from the framework. Tmux uses its built-in bindings and the scripts in bin. No TPM setup is required by this configuration.

## 3. Install the files

Back up existing targets outside this checkout, including symlinks. Copy regular files, creating parents as needed. Merge the listed directories without deleting unrelated files. The visible shell filenames are the portable copies. The hidden originals are snapshots and can be ignored during installation.

| Checkout | Destination |
| --- | --- |
| zsh/zshrc | ~/.zshrc |
| tmux/tmux.conf | ~/.tmux.conf |
| fzf/fzf.zsh | ~/.fzf.zsh |
| fzf/fzf.bash | ~/.fzf.bash |
| bash/bashrc | ~/.bashrc (optional Bash integration) |
| starship/starship.toml | ~/.config/starship.toml |
| bin/* | ~/.local/bin/ |
| lazygit/ | ~/.config/lazygit/ |
| yazi/ | ~/.config/yazi/ |
| lvim/ | ~/.config/lvim/ |

No home directory substitutions are needed. LazyGit invokes its pager through sh so the home path is resolved at runtime. Keep the shell quoting intact. Restore executable permissions even when the download lost them.

```sh
chmod +x ~/.local/bin/{lvim,tmux-buffer-picker,yazi-popup} ~/.config/lazygit/delta-frame
```

LunarVim uses config.lua, colors/, lua/user/ and lazy-lock.json. Start lvim with ~/.local/bin on PATH, let the plugin manager initialize and use `:Lazy restore` to restore locked plugins. Use `:checkhealth` to identify missing dependencies for the configured editor.

## 4. Restore iTerm2

Quit iTerm2 completely. Use Apple Terminal from this checkout. If the destination already has preferences, export them first with `defaults export com.googlecode.iterm2 "$HOME/iterm-backup-$(date +%Y%m%d-%H%M%S).plist"`. For an existing customized installation merge the saved keys and profiles by GUID, preserving unrelated profiles and settings. For a fresh installation use this command, which replaces the preference domain.

```sh
defaults import com.googlecode.iterm2 "$PWD/iterm2/com.googlecode.iterm2.plist"
```

Reopen iTerm2. Check both profiles, the default selection, dropdown hotkey, JetBrainsMonoNFM-Regular at 14 pt, padding, spacing, pointer gestures, status bar and colors. Resolve any macOS shortcut conflicts. The plist contains portable preferences. It omits saved sessions, command history, arbitrary command macros, machine-specific directories and permission decisions.

## 5. Check the destination after setup

Open a new interactive iTerm2 window. Zsh starts tmux automatically. Check the Starship prompt, autosuggestions, syntax highlighting, Tab completion and Ctrl-R fuzzy history. Use Ctrl-A followed by G for LazyGit, T for a shell popup, F for the session picker and = for the clipboard picker. Check Yazi and lvim separately. Use `zsh -f` for troubleshooting startup without loading .zshrc.

## Refresh on the source Mac only

Run `bash sync-dotfiles.sh` from this checkout to take a new snapshot. The sync stops if a copied text file embeds the current absolute home path. Use $HOME in the source shell file before retrying. Review changes and retire obsolete files manually. The script does not delete files. It captures active terminal configuration, excluding old backups, unused LunarVim lua/plugins copies, credentials stores, Git identity and managed hooks, histories, caches, binaries and running sessions. Keep any new secrets out of files copied by the script.
