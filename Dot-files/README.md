# Reproduce my Mac terminal and Rectangle

Work from this directory. Restore [manifest.json](manifest.json), then complete [VERIFICATION.md](VERIFICATION.md). **Never run sync-dotfiles.sh on a destination Mac.** It overwrites the reference with local settings.

## Before installing

Inspect the Mac and back up affected files, symlinks, Git work and app preferences outside the checkout. Preserve unrelated settings. Ask before closing live sessions or replacing local work.

Use Apple Zsh, Bash, Command Line Tools and native Homebrew. The reference OS and architecture are informational. Reuse exact matches. For unavailable pins, try verified historical bottles or signed upstream releases for the destination architecture. Report packaging differences and missing pins. Never silently upgrade, change macOS or patch upstream.

## Restore in order

1. **Packages.** A formula string gives the keg and same-name command version. Objects record command versions separately. fzf-tab and zsh-syntax-highlighting are shell plugins. Use the recorded application builds and font. Installed file hashes differ from download checksums.
2. **Git.** Check out each recorded commit, including existing installs. Restore Oh My Zsh before autosuggestions. Install the matching fzf binary at ~/.fzf/bin/fzf. Several helpers call it directly.
3. **Files.** Expand ~ and merge mapped directories recursively. Copy files unchanged and apply defaultMode with modeOverrides, even from ZIP. Only include bash/bashrc and fzf/fzf.bash on request, sourcing ~/.bashrc once from login Bash. Zsh starts tmux before adding ~/.local/bin. If using isolated versions, arrange PATH before auto-tmux and check popup resolution too. Install pinned LazyGit before opening it to avoid a config migration.
4. **LunarVim.** Install pynvim for /usr/bin/python3. Keep system Python intact. Use the recorded nvm, Node, npm and global neovim provider. Bootstrap with the included launcher, restore the original [plugin lock](lvim/lazy-lock.json) and run `:Lazy restore`. Check for lock rewrites after restart. Colorizer stays disabled without true color. Install editor.parsers using the pinned nvim-treesitter grammar lock. Review build hooks for Telescope native, Bracey, Wilder and TabNine. Never send code to external services for testing.
5. **Preferences.** Save work and quit the apps. Use Apple Terminal to export each domain with `defaults export`. Merge the supplied plist into the export before `defaults import`. Import directly only on a fresh domain. Relaunch and compare saved settings.
   - **iTerm2** — Merge profiles by GUID and keyboard maps by chord. Restore the saved default. Dropdown terminal owns Option-Space. Preserve unrelated bindings and ignore inactive non-ASCII font fields.
   - **Rectangle** — Replace each managed value in full. Empty dictionaries disable shortcuts. Check Accessibility and login registration separately.

Skip Mason packages, cloud CLIs and other optional development tools unless requested. Aliases and completions do not imply dependencies.

## Refresh on the source Mac only

Run `bash sync-dotfiles.sh` with Python 3.9+ and Homebrew. Review warnings and the Git diff before publishing, especially new profile names, shortcuts, unpinned fonts, removed parsers and local plugin edits. Only committed plugin versions can be reproduced. Check for secrets and ignored files. Repeat for zero changes.
