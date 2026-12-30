#!/bin/bash
# One-way snapshot, from the local machine into this checkout.
set -euo pipefail
cd "$(dirname "$0")"
exec python3 - <<'PY'
from pathlib import Path
import hashlib, json, platform, re, os, plistlib, stat, tempfile, subprocess
home, repo = Path.home(), Path.cwd()
items, files, modes = {}, {}, {}
directories = {'bin/':'~/.local/bin/', **{d+'/':'~/.config/'+d+'/' for d in ('lvim','lazygit','yazi')}}
def require(ok, message):
    if not ok:
        raise SystemExit(message)
def run(*args):
    return subprocess.check_output(args, text=True).strip()
def digest(data):
    return hashlib.sha256(data).hexdigest()
def add(dest, data):
    items[dest] = (data, 0o644)
helpers = {'bin/lvim','bin/tmux-buffer-picker','lazygit/delta-frame'}
def include(source, dest):
    f = home/source
    if not f.is_file():
        raise SystemExit('Missing input: '+str(source))
    if f.is_symlink() or repo in f.resolve().parents:
        raise SystemExit(f'Expected a local file: {f}')
    executable = dest in helpers
    require(not executable or f.stat().st_mode & 0o100, 'Missing execute bit: '+str(source))
    items[dest] = (f.read_bytes(), 0o755 if executable else 0o644)
    mode = stat.S_IMODE(f.stat().st_mode)
    if mode != 0o644:
        modes[dest] = format(mode,'04o')
    if not dest.startswith(tuple(directories)):
        files[dest] = '~/'+str(source)
for source, dest in [
    ('.bashrc','bash/bashrc'), ('.fzf.bash','fzf/fzf.bash'),
    ('.zshrc','zsh/zshrc'), ('.fzf.zsh','fzf/fzf.zsh'),
    ('.tmux.conf','tmux/tmux.conf'), ('.config/starship.toml','starship/starship.toml'),
    ('.config/lazygit/config.yml','lazygit/config.yml'),
    ('.config/lazygit/delta-frame','lazygit/delta-frame'),
    ('.config/lvim/config.lua','lvim/config.lua'),
    ('.config/lvim/lazy-lock.json','lvim/lazy-lock.json'),
]:
    include(source, dest)
for name in ('tmux-buffer-picker','lvim'):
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
def preferences(domain):
    return plistlib.loads(subprocess.check_output(['defaults','export',domain,'-']))
# Include profile styling and shortcuts, excluding commands and private state.
prefs = home/'Library/Preferences/com.googlecode.iterm2.plist'
require(prefs.is_file(), 'Missing iTerm preferences')
p = preferences('com.googlecode.iterm2')
if p:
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

require(profiles and None not in ids and len(ids)==len(profiles)
        and settings.get('Default Bookmark Guid') in ids, 'Invalid iTerm profile GUIDs')
# Empty dictionaries deliberately disable default shortcuts.
rect = preferences('com.knollsoft.Rectangle')
keys = '''allowAnyShortcut cycleSizesIsChanged experimentalWindowAnimations
footprintAnimationDurationMultiplier footprintBlur hapticFeedbackOnSnap
landscapeSnapAreas launchOnLogin selectedCycleSizes snapBeforeReachingEdges
SUEnableAutomaticChecks'''.split()
bindings = {k:v for k,v in rect.items() if isinstance(v,dict) and
            (not v or (set(v)=={'keyCode','modifierFlags'} and all(type(n)==int for n in v.values())))}
require(bindings, 'Missing Rectangle shortcuts')
for k,v in rect.items():
    if isinstance(v,dict) and ('keyCode' in v or 'modifierFlags' in v):
        require(k in bindings, 'Review Rectangle shortcut: '+k)
rectangle = {k:rect[k] for k in keys}
rectangle.update(bindings)
add('rectangle/com.knollsoft.Rectangle.plist',plistlib.dumps(rectangle))

os.environ["NVIM_LOG_FILE"] = "/dev/null"
prefix = Path(run('brew','--prefix'))
def app(name):
    path = next(d/name/'Contents/Info.plist' for d in (home/'Applications',Path('/Applications'))
                if (d/name/'Contents/Info.plist').is_file())
    a = plistlib.loads(path.read_bytes())
    return dict(domain=a['CFBundleIdentifier'],version=a['CFBundleShortVersionString'],build=a['CFBundleVersion'])
apps = {name:app(name+'.app') for name in ('iTerm','Rectangle')}
for a in apps.values():
    require(any(k.endswith('/'+a['domain']+'.plist') for k in items),'Unexpected bundle ID')
font = home/'Library/Fonts/JetBrainsMonoNerdFontMono-Regular.ttf'
faces = {v['Normal Font'].rsplit(' ',1)[0] for v in profiles}
if 'JetBrainsMonoNFM-Regular' in faces and font.is_file():
    release, = [d.name for d in (prefix/'Caskroom/font-jetbrains-mono-nerd-font').iterdir() if d.name[0].isdigit()]
    apps['font'] = dict(version=release,face='JetBrainsMonoNFM-Regular',sha256=digest(font.read_bytes()))
    faces.remove('JetBrainsMonoNFM-Regular')
if faces:
    print('Warning: review unpinned iTerm fonts before publishing:', sorted(faces))
formulae = {}
for name,commands in {'bat':['bat'],'fzf-tab':[],'git-delta':['delta'],'lazygit':['lazygit'],
                      'neovim':['nvim'],'ripgrep':['rg'],'starship':['starship'],'tmux':['tmux'],
                      'tree':['tree'],'yazi':['yazi','ya'],'zsh-syntax-highlighting':[]}.items():
    keg = (prefix/'opt'/name).resolve(strict=True)
    versions = {}
    for cmd in commands:
        binary = prefix/'bin'/cmd
        require(binary.resolve().is_relative_to(keg), 'Check Homebrew link: '+cmd)
        output = run(binary,'-V' if cmd=='tmux' else '--version')
        versions[cmd] = re.search(r'\d+\.\d+(?:\.\d+)*',output)[0]
    formulae[name] = (keg.name if not versions or versions == {name:keg.name}
                      else dict(keg=keg.name,commands=versions))

def repo_info(path,plugin=False):
    def git(*args):
        return run('git','--no-optional-locks','-C',path,*args)
    require((path/'.git').exists(), 'Missing checkout: '+path.name)
    dirty = git('status','--porcelain').splitlines()
    if plugin and dirty and dirty != ['?? doc/tags']:
        print('Warning: local plugin changes excluded from snapshot:', path.name)
    require(plugin or not dirty, 'Review local changes: '+path.name)
    url = git('remote','get-url','origin').replace('git@github.com:', 'https://github.com/')
    require(re.fullmatch(r'https://github.com/[\w.-]+/[\w.-]+',url),'Review Git origin: '+path.name)
    return dict(url=url,commit=git('rev-parse','HEAD'))
repos = {'~/'+d:repo_info(home/d) for d in ('.oh-my-zsh','.oh-my-zsh/custom/plugins/zsh-autosuggestions',
         '.fzf','.local/share/lunarvim/lvim')}
fzf = home/'.fzf/bin/fzf'
plugins = home/'.local/share/lunarvim/site/pack/lazy/opt'
lock = json.loads(items['lvim/lazy-lock.json'][0])
require(lock, 'Empty LunarVim lockfile')
for name,ref in lock.items():
    require(repo_info(plugins/name,True)['commit']==ref['commit'],'Lock mismatch: '+name)
trees = plugins/'nvim-treesitter'
grammar_lock = json.loads((trees/'lockfile.json').read_bytes())
parsers = sorted(x.stem for x in (trees/'parser').glob('*.so'))
require(parsers, 'No installed parsers')
for name in parsers:
    revision = (trees/'parser-info'/(name+'.revision')).read_text().strip()
    require(revision == grammar_lock[name]['revision'], 'Parser lock mismatch: '+name)
node = Path(run('/bin/zsh','-fc','source ~/.nvm/nvm.sh --no-use && nvm which default'))
modules = node.parent.parent/'lib/node_modules'
providers = {'/usr/bin/python3':run('/usr/bin/python3','--version'),
             'pynvim':run('/usr/bin/python3','-B','-c','import importlib.metadata as m;print(m.version("pynvim"))'),
             'node':run(node,'--version'),'nvm':run('git','-C',home/'.nvm','describe','--tags','--always'),
             **{n:json.loads((modules/n/'package.json').read_bytes())['version'] for n in ('npm','neovim')}}
tabnine = sorted(d.name for d in (plugins/'cmp-tabnine/binaries').glob('[0-9]*') if d.is_dir())
manifest = dict(schema=2,referenceHost=dict(macOS=run('sw_vers','-productVersion'),arch=platform.machine()),
                applications=apps,formulae=formulae,git=repos,
                directories=directories,files=files,defaultMode='0644',modeOverrides=modes,
                fzf=dict(command='~/.fzf/bin/fzf',version=run(fzf,'--version'),referenceSha256=digest(fzf.read_bytes())),
                editor=dict(providers=providers,parsers=parsers,tabnineVersions=tabnine))
add('manifest.json',(json.dumps(manifest,indent=2,sort_keys=True)+'\n').encode())
if Path('manifest.json').exists():
    previous = json.loads(Path('manifest.json').read_bytes())['editor']
    missing = set(previous['parsers']) - set(parsers)
    if missing:
        print('Warning: removed parsers:', sorted(missing))
allowed = {'README.md','VERIFICATION.md','sync-dotfiles.sh'}
stale = [str(x) for x in Path('.').rglob('*') if x.is_file() and str(x) not in allowed|set(items)
         and '.git' not in x.parts and x.name!='.DS_Store']
require(not stale, 'Review stale or duplicate files: '+str(stale))
for dest,(data,_) in items.items():
    require(b'/Users/' not in data and b'PRIVATE KEY-----' not in data,'Review sensitive data: '+dest)
    require((repo/dest).resolve()==repo/dest, 'Unsafe destination: '+dest)
if subprocess.run(['git','rev-parse','--is-inside-work-tree'],capture_output=True).returncode==0:
    ignored = subprocess.run(['git','check-ignore','--',*items],text=True,capture_output=True)
    require(ignored.returncode==1,'Review ignored files: '+ignored.stdout+ignored.stderr)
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
