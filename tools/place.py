# Build GuardianRising.rbxl offline from src/ (figures, props and map are built by the same tool modules).
import json,pathlib,subprocess,os,sys
R=pathlib.Path('/home/user/guardian-rising'); S='/tmp/claude-0/s/451803826324/scratchpad/'
out=[]
for f in sorted((R/'src').rglob('*.luau')):
    first,rest=f.read_text().split('\n',1)
    out.append({'path':list(f.relative_to(R/'src').with_suffix('').parts),'class':'LocalScript' if '(LocalScript)' in first else 'ModuleScript' if '(ModuleScript)' in first else 'Script','src':rest})
open(S+'place_src.json','w').write(json.dumps(out))
sys.exit(subprocess.run([S+'lune/target/release/lune','run',str(R/'tools/sim/host'),'@place',str(R/'GuardianRising.rbxl')],timeout=100).returncode)
