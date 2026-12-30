# Temporary handoff for Codex on the work Mac

The work Mac is the reference. Make this directory sufficient to reproduce its intended terminal setup from a fresh GitHub download, even without Git history. Inspect the work Mac before deciding what belongs in the snapshot. Update README.md and the relevant manifests, scripts and portable configs together. Ask the owner on the work Mac about any remaining choices that inspection cannot resolve. Do not push or delete this note. The owner will remove it before publishing.

The observations below came from a different Mac. They explain where setup required decisions. Do not copy that Mac’s workarounds, package versions or extra tools into the baseline without checking the source.

## 1. Define what counts as a match

- The README permits current Homebrew releases and only specifies Git pins for fresh clones. Make the recorded versions and commits authoritative for both fresh and existing installs. Define whether exactness includes Homebrew revisions, build flags and install locations. For example, Delta reported 0.25.0 while Homebrew recorded 0.25.0_1.
- Separate required components, conditional integrations and exclusions. Give each conditional item a deterministic rule. Specify whether to install Bash integration and whether login Bash must load it. Explicitly say how to preserve unrelated settings while keeping managed files byte-identical.
- State supported macOS versions and architectures. Distinguish host information from install requirements. Document Intel and Apple Silicon paths, prerequisites and what to do if a pin is unavailable. Fail with a precise mismatch report when no approved method exists. Never silently substitute a newer release, modify upstream code or change the OS.
- Define the source refresh and destination restore commands separately. Keep sync-dotfiles.sh source-only. Prefer a repeatable installer and a read-only verifier so the next operator has no policy decisions to make.

## 2. Capture what actually runs

- sync-dotfiles.sh currently reads Homebrew opt symlinks. Also capture executable resolution and reported versions from a real login Zsh and inside tmux. Account for aliases, shims and helpers that use absolute paths. Keep paths portable. Record both package and runtime versions when they differ.
- On the destination, bat 0.27.0, ripgrep 15.2.0, LazyGit 0.63.1, tmux 3.8 and tree 2.3.2 needed separate binaries under ~/.local/bin. A local ~/.zprofile put them first because Zsh starts tmux before the later PATH setup. Inspect the work Mac’s startup order, including ~/.zprofile and ~/.zshenv. Capture only necessary portable lines. Specify how to obtain each exact build per architecture, verify checksums, select it in PATH and prevent later upgrades from overriding it.
- Record all four Git dependency commits, relevant local changes and the actual ~/.fzf/bin/fzf version. HEAD alone misses local patches and downloaded binaries. Define how to back up dirty checkouts, preserve branches, handle auto-updates and verify the result. Do not discard local work.
- Make snapshot generation flag missing required inputs, stale managed files, duplicate visible/hidden copies that differ and missing executable modes. The current script can skip missing inputs and leave old files in place. Check the actual Git-tracked download, including files ignored by parent rules. Exclude credentials, private paths, histories, sessions, caches and machine-specific data.

## 3. Resolve scope from the work Mac

- Check whether ~/.iterm2_shell_integration.zsh is present and active. It was absent on the destination. If required, specify a reproducible source and version or checksum. Otherwise document the skip.
- Record the JetBrains Mono Nerd Font release and exact PostScript face. Main also referenced MesloLGSNFM-Regular 12 with separate non-ASCII font use disabled. iTerm substituted Menlo when Meslo was absent. Decide whether to install and pin Meslo for literal preference equality or exclude that inactive field from comparison.
- The README explicitly skips optional development tools. Heroku, PM2, Yarn, Task Master and Neovide were added separately on the destination. Do not infer requirements from that install, aliases or completion plugins. Confirm which tools, if any, are in scope. List required ones with versions and install methods. Keep exclusions explicit, including cloud CLIs and language servers.
- Distinguish Python used for snapshot scripts from LunarVim’s configured /usr/bin/python3. Verify the actual provider interpreter and pynvim version. Check whether Node, its version manager, npm and the global neovim provider are required. Record only required runtimes, provider versions and how the correct shell and editor resolve them.

## 4. Resolve editor and app behavior

- Check LunarVim and plugin working trees on the work Mac. The destination added a local compatibility patch to LunarVim init.lua for vim.tbl_add_reverse_lookup and vim.tbl_islist. It is outside the snapshot. If the source is unpatched, explicitly document expected warnings and leave upstream untouched. If a fix is part of the desired baseline, include a reviewed, version-checked patch and a repeatable application step. Distinguish startup messages from health-only warnings.
- First launch rewrote lazy-lock.json on the destination. Keep a pristine copy, restore the intended lock after bootstrap if needed, run Lazy restore, and verify every installed plugin commit plus the lockfile itself. A treesitter branch label changed even when the commit matched. Check required parsers, Mason packages and plugin build steps separately from the Git lock.
- Install the intended LazyGit version before first launch. Version 0.69.0 migrated git.pagers to git.diffRenderers and rewrote the config meant for 0.63.1. Check file contents again after launch and test the Delta wrapper.
- Specify iTerm2 preference export, backup, merge by GUID, default profile and shortcut conflict handling. An existing profile already owned Option-Space on the destination. Define which profile wins, which unrelated bindings to preserve, and how to check the saved values after relaunch. Review the snapshot’s keyboard-map allowlist for missing intended shortcuts without exporting private macros.
- Specify how to handle running iTerm2 and tmux sessions without losing work. A new client can still connect to an old server. Verify the server version separately and obtain approval before ending live sessions.

## 5. Acceptance test before publishing

1. Test a clean download and an existing installation in a disposable account or environment. Do not run destination setup over the work Mac’s live configuration. Back up affected files, symlinks and preferences and document rollback.
2. Compare every managed file, executable mode, version, Git commit, approved patch and plugin lock against the manifest. Compare managed iTerm keys and both profiles after restart. Report expected, actual and pass, fail or untested for each check.
3. Test a fresh iTerm login, automatic tmux startup, Starship, autosuggestions, highlighting, Tab, Ctrl-R, Option-Space, Ctrl-A then G/T/F/=, clipboard and Yazi helpers, LazyGit diffs and LunarVim startup and providers. Mark checks that need a physical keypress as untested unless observed.
4. Run setup a second time. Confirm no drift, duplicate profiles, repeated PATH edits or new changes to managed files. Ensure every required instruction survives removal of this temporary note.
