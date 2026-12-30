#!/bin/bash
# One-way snapshot, from the local machine into this checkout.
set -euo pipefail
cd "$(dirname "$0")"
exec python3 - <<'PY'
from pathlib import Path
import os, plistlib, stat, tempfile, subprocess
home, repo = Path.home(), Path.cwd()
items = {}
def include(source, dest):
    f = home/source
    if not f.is_file():
        print('Missing, skipped:', source)
        return
    if f.is_symlink() or repo in f.resolve().parents:
        raise SystemExit(f'Expected a local file: {f}')
    items[dest] = (f.read_bytes(), 0o755 if f.stat().st_mode & 0o111 else 0o644)
for source, dest in [
    ('.bashrc','bash/bashrc'), ('.fzf.bash','fzf/fzf.bash'),
    ('.zshrc','zsh/.zshrc'), ('.fzf.zsh','fzf/.fzf.zsh'),
    ('.tmux.conf','tmux/.tmux.conf'), ('.config/starship.toml','starship/starship.toml'),
    ('.config/lazygit/config.yml','lazygit/config.yml'),
    ('.config/lazygit/delta-frame','lazygit/delta-frame'),
    ('.config/lvim/config.lua','lvim/config.lua'),
    ('.config/lvim/lazy-lock.json','lvim/lazy-lock.json'),
]:
    include(source, dest)
for name in ('tmux-buffer-picker','yazi-popup','lvim'):
    include('.local/bin/'+name, 'bin/'+name)
for folder, patterns in [('lvim',('lua/**/*.lua','colors/**/*.lua','after/**/*.lua','ftplugin/**/*.lua')),
                         ('yazi',('*.toml','*.lua','plugins/**/*.lua','flavors/**/*.toml'))]:
    for pattern in patterns:
        for f in (home/'.config'/folder).glob(pattern):
            # The active LunarVim configuration loads lua/user/plugins.lua.
            if folder == 'lvim' and f.is_relative_to(home/'.config/lvim/lua/plugins'):
                continue
            if not any(x.startswith('.') or '.bak' in x for x in f.relative_to(home/'.config').parts):
                include(f.relative_to(home),str(f.relative_to(home/'.config')))
# Visible copies survive file pickers that omit dotfiles.
for dest in ('zsh/.zshrc','tmux/.tmux.conf','fzf/.fzf.zsh'):
    items[dest.replace('/.', '/')] = items[dest]
# Reject local home paths instead of writing machine-specific snapshots.
for dest,(data,_) in items.items():
    if os.fsencode(home)+b'/' in data:
        raise SystemExit(f'Hardcoded home directory in {dest}. Make the source portable first.')
# Include profile styling and shortcuts, excluding commands and private state.
prefs = home/'Library/Preferences/com.googlecode.iterm2.plist'
if prefs.is_file():
    p = plistlib.loads(prefs.read_bytes())
    settings = {k:p[k] for k in ('Default Bookmark Guid','TerminalMargin','TerminalVMargin','TabViewType','TabStyleWithAutomaticOption','BadgeRightMargin') if k in p}
    for key in ('Custom Color Presets','PointerActions','HideScrollbar','UseBorder','WindowPlacement',
                'PreserveWindowSizeWhenTabBarVisibilityChanges','SoundForEsc','VisualIndicatorForEsc',
                'HapticFeedbackForEsc','AppleWindowTabbingMode','AppleScrollAnimationEnabled',
                'AppleSmoothFixedFontsSizeThreshold','AppleAntiAliasingThreshold','ApplePressAndHoldEnabled',
                'ReportHorizontalScrollEvents','ClickToSelectCommand','PreventEscapeSequenceFromClearingHistory'):
        if key in p:
            settings[key] = p[key]
    profiles = settings['New Bookmarks'] = []
    ids = {v.get('Guid') for v in p['New Bookmarks']}
    for v in p['New Bookmarks']:
        fields = ('Status Bar Layout','Prompt Before Closing 2','Show Rich Tab Content','Blink Allowed',
                  'Timestamps Style','Animate Movement','Progress Bar Height','Use Bright Bold',
                  'Open Toolbelt','Disable Window Resizing','Unicode Normalization',
                  'Animate Movement Only in Interactive Apps','BM Growl','Name','Guid','Default Bookmark','Rows','Columns','Terminal Type','Scrollback Lines',
                  'Unlimited Scrollback','Treat Option as Alt','Mouse Reporting','Has Hotkey','Window Type',
                  'Screen','Space','Shortcut','Hide After Opening','Width Percentage','Height Percentage',
                  'Character Encoding','Ambiguous Double Width','Silence Bell','Visual Bell','Flashing Bell',
                  'Show Status Bar','Timestamps Visible','Close Sessions On End','Sync Title','Blend')
        profile = {k:x for k,x in v.items() if k in fields or k.startswith('HotKey ') or
                   any(t in k for t in ('Color','Font','Spacing','Transparency','Blur','Cursor','Ligatures','Anti Aliased','Option Key'))}
        # Keep navigation shortcuts and profile switches. Skip arbitrary text macros.
        profile['Keyboard Map'] = {k:x for k,x in v.get('Keyboard Map',{}).items()
            if (x.get('Action')==10 and x.get('Text') in ('b','f')) or
               (x.get('Action')==27 and x.get('Text') in ids)}
        profiles.append(profile)
    items['iterm2/com.googlecode.iterm2.plist'] = (plistlib.dumps(settings),0o644)

versions = []
prefix = os.environ.get('HOMEBREW_PREFIX') or subprocess.check_output(['brew','--prefix'],text=True).strip()
iterm = next((d/'iTerm.app/Contents/Info.plist' for d in (home/'Applications',Path('/Applications'))
              if (d/'iTerm.app/Contents/Info.plist').is_file()),None)
for name, path in [('macOS',Path('/System/Library/CoreServices/SystemVersion.plist')),
                   ('iTerm2',iterm)]:
    if path and path.is_file():
        v = plistlib.loads(path.read_bytes())
        versions.append(name+' '+v.get('ProductVersion',v.get('CFBundleShortVersionString','unknown')))
for name in ('bat','fzf-tab','git-delta','lazygit','neovim','ripgrep','starship','tmux','tree','yazi','zsh-syntax-highlighting'):
    link = Path(prefix)/'opt'/name
    if link.exists():
        versions.append(name+' '+link.resolve().name)
for folder in ('.oh-my-zsh','.oh-my-zsh/custom/plugins/zsh-autosuggestions','.fzf','.local/share/lunarvim/lvim'):
    if (home/folder/'.git').exists():
        sha = subprocess.check_output(['git','-C',home/folder,'rev-parse','HEAD'],text=True).strip()
        versions.append(folder+' '+sha)
if versions:
    items['versions.txt'] = (('\n'.join(versions)+'\n').encode(),0o644)
changed = 0
for dest,(data,mode) in sorted(items.items()):
    path = repo/dest
    if path.resolve()!=path or repo not in path.parents:
        raise SystemExit(f'Unsafe destination: {path}')
    if path.is_file() and path.read_bytes()==data and stat.S_IMODE(path.stat().st_mode)==mode:
        continue
    path.parent.mkdir(exist_ok=True,parents=True)
    with tempfile.NamedTemporaryFile(dir=path.parent,delete=False) as tmp:
        tmp.write(data)
        os.fchmod(tmp.fileno(),mode)
    os.replace(tmp.name,path)
    print('Updated',dest)
    changed += 1
print(f'{len(items)} files checked, {changed} updated. Review with git status.')
PY
