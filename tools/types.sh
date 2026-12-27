#!/bin/bash
# Type analysis with Roblox API definitions: finds wrong members, properties and functions.
cd /home/user/guardian-rising; L=/tmp/claude-0/s/451803826324/scratchpad/lsp
python3 - <<'PY'
import pathlib,json
R=pathlib.Path('src')
def node(p):
    if p.is_dir():
        cls={'StarterPlayerScripts':'StarterPlayerScripts'}.get(p.name,'Folder')
        if p.parent==R: cls=p.name
        return {'name':p.name,'className':cls,'children':[node(c) for c in sorted(p.iterdir()) if c.is_dir() or c.suffix=='.luau']}
    f=p.read_text().split('\n',1)[0]
    return {'name':p.stem,'className':'LocalScript' if '(LocalScript)' in f else 'ModuleScript' if '(ModuleScript)' in f else 'Script','filePaths':[str(p)]}
json.dump({'name':'game','className':'DataModel','children':[node(c) for c in sorted(R.iterdir())]},open('sourcemap.json','w'))
PY
$L/bin/luau-lsp analyze --definitions=@roblox=$L/globalTypes.d.luau --sourcemap=sourcemap.json --no-strict-dm-types ${1:-src} 2>&1
