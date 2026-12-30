# macOS terminal setup

The files in your home directory are the source of truth. Run `~/Dot-files/sync-dotfiles.sh` from anywhere to refresh this checkout. Review changes with `git status` and `git diff`. The script never stages, commits, pushes or deletes files. Remove retired files from the checkout manually.

## Restore on Apple Silicon

1. Install Homebrew under /opt/homebrew and run `brew bundle --file=Brewfile` from this checkout. The Brewfile installs current releases. See versions.txt for the tested machine's package versions and Git revisions.
2. Install Oh My Zsh in ~/.oh-my-zsh, zsh-users/zsh-autosuggestions under its custom/plugins directory, junegunn/fzf in ~/.fzf (run `~/.fzf/install --bin`), and LunarVim in ~/.local/share/lunarvim/lvim. Keep ~/.local/bin on PATH. The scripts use Python 3.9+ and macOS command line tools.
3. Back up existing settings. Run the following from this checkout to copy regular files. The commands overwrite corresponding files. Remove any old destination symlinks before copying.

```bash
mkdir -p ~/.config ~/.local/bin
cp zsh/.zshrc tmux/.tmux.conf fzf/.fzf.zsh ~/
cp starship/starship.toml ~/.config/
cp -R lvim lazygit yazi ~/.config/
cp -p bin/* ~/.local/bin/
```

4. If your home path changed, replace the old /Users/... prefix in ~/.local/bin/lvim and ~/.config/lazygit/config.yml with your absolute home path. Launch LunarVim to install plugins. The active plugin settings live in lua/user. The obsolete lua/plugins copy is intentionally excluded.
5. Optional for a fresh iTerm2 install only. Quit iTerm2, then use Apple Terminal to run `defaults import com.googlecode.iterm2 "$PWD/iterm2/com.googlecode.iterm2.plist"` from this checkout. This replaces preferences with the saved profiles, shortcuts and appearance subset. Open a new terminal and check the Main profile and dropdown shortcut.

The snapshot excludes credentials, personal Git identity and machine-managed Git hooks, history, caches, running sessions and application binaries. Work-specific tools such as kubectl, NVM and cloud SDKs are installed separately. Review aliases and local paths before publishing.
