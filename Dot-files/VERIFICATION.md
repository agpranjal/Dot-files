# Acceptance checklist for the installing AI

Use the reference in this directory. Record evidence after restart, even if the first launch looked correct. Use harmless test data. Never include clipboard contents, private paths, session names, credentials or history in the report.

## Report contract

Give each check a row with component, expected value, observed value, evidence, status and next action. Group identical successes with counts and enumerate every exception. Report totals, backup location, changes, remaining manual steps and rollback instructions.

| Status | Evidence required |
|---|---|
| MATCH | Direct observation agrees with the reference |
| PARTIAL | Works with a specific observed deviation |
| FAILED | Missing, broken or mismatched required item |
| UNTESTED | No observation, including blocked checks or physical gestures |
| SKIPPED | Explicitly optional or excluded, with reason |

Do not infer functional success from configuration presence. Report static and interactive checks separately. No declaration of full parity with unresolved required checks.

## Integrity and runtime

- [ ] Expand files and directories from the manifest. Compare each managed target directly with its repository file using cmp or SHA-256. Check stat -f %Lp against defaultMode and modeOverrides. Check that no unexpected symlink replaced a managed regular file. Repeat after first launch and restart. Compare exported preferences structurally, never hash the live preference domain.
- [ ] Compare app bundle IDs, versions and builds, PostScript names and any recorded font release and file hash. Report unpinned fonts separately. Compare each formula's keg including revision and all commands separately. Use tmux -V and the other tools' --version output. Check fzf-tab and syntax highlighting scripts under the resolved Homebrew share directory.
- [ ] In a fresh iTerm login before auto-tmux and in a new tmux pane check executable paths, aliases and versions using whence -va and whence -p. Use a temporary isolated startup probe if needed. Never take the AI process PATH as evidence. Reference clean login resolves formula commands under the brew prefix, fzf under ~/.fzf/bin, lvim under ~/.local/bin and Node tools under the default nvm bin. Interactive nvim aliases lvim, while the launcher invokes the actual Neovim binary. lg and lz invoke LazyGit. Confirm helpers and popups resolve the same versions. Compare the explicit fzf binary version including build ID and its SHA-256 on matching architecture.
- [ ] Check every Git origin and HEAD, including nested autosuggestions. Inspect tracked and untracked changes. Generated doc/tags in plugins can be ignored. No unapproved source patches. Record any preserved dirty work separately.
- [ ] Verify automatic entry into one tmux session with no recursion. Compare the server via `tmux display-message -p '#{version}'` separately from the client. If an older server exists test with a separate socket and report the live discrepancy. Never kill sessions for verification.

## Interactive checks

- [ ] Compare all managed iTerm global keys and all saved profiles by GUID after relaunch, including the default GUID, margins, spacing, colors, cursor, status bar, pointer gestures and mapped keys. Check the active font and size in each profile. Option-Space toggles Dropdown terminal, which hides on focus loss. Exercise profile switching and word navigation.
- [ ] Export com.knollsoft.Rectangle after relaunch. Compare every managed value and type with the repository plist, including populated and empty shortcuts. Check Accessibility, actual launch at login, animation, snapping threshold, layout and size cycling. Test each enabled action against its stored keyCode and modifierFlags in a disposable window. Empty entries must remain unassigned. Record multi-display tests as UNTESTED without another display.
- [ ] Starship shows directory, branch and dirty state in a test repo, with duration on the right for a long command. Check command highlighting, autosuggestion acceptance via Ctrl-Space, history prefix arrows, Ctrl-R, Ctrl-T file previews, Alt-C directory previews and Tab completion. Check Enter toggles selection and Tab accepts in fzf-tab.
- [ ] Compare tmux list-keys and options with tmux/tmux.conf, including copy mode, resize, splits, joins and window navigation. Ctrl-A then G opens LazyGit, T opens Zsh in the pane directory, F switches sessions and = previews and copies a test buffer. Check selection, double/triple-click and pbcopy using disposable content with permission.
- [ ] Ctrl-A then e opens Yazi at a Zsh prompt without submitting pending text. Check y, hidden icons, q leaving cwd unchanged and Q adopting the selected directory.
- [ ] Open a disposable Git diff in LazyGit. Confirm Delta renders framed file headings and hunk labels, diff rows remain intact and the config still uses git.pagers. Recheck the config hash.

## Editor and repeatability

- [ ] Start lvim twice. Report startup errors separately from :checkhealth warnings. Compare :version, active terminalink colorscheme, mappings, Neo-tree and :W on a scratch file. Check :messages for compatibility problems. Never patch core to suppress warnings.
- [ ] Compare the names in Lazy’s resolved plugin set (require("lazy.core.config").plugins) with lvim/lazy-lock.json and check each locked commit against its installed HEAD. Ignore disabled checkouts left on disk. Check lazy-lock.json bytes including branch names after restart. Confirm the native Telescope extension loads, Bracey server dependencies exist, Wilder registration works and the native TabNine binary version matches editor.tabnineVersions without sending requests.
- [ ] For each editor.parsers name compare parser-info/<name>.revision with the pinned nvim-treesitter lockfile.json and load the grammar in the editor.
- [ ] Confirm g:python3_host_prog is /usr/bin/python3 and query pynvim via that interpreter and the running editor. Check nvm default, node, npm, global neovim version and neovim-node-host resolution from the editor. Ruby and Perl providers are intentionally disabled.
- [ ] Repeat the installation assessment. An already matching machine should require zero changes. Check for duplicate profiles, login entries, repeated PATH edits, migrated files and changed commits. Report anything that still drifts.
