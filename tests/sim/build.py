import os,sys
HERE=os.path.dirname(os.path.abspath(__file__))
root=sys.argv[1]
mods={}
for d,name in [("src/shared","Shared"),("src/server","Server")]:
    for f in sorted(os.listdir(os.path.join(root,d))):
        if f.endswith(".lua") and not f.endswith(".server.lua"):
            mods[(name,f[:-4])]=open(os.path.join(root,d,f)).read()
qdir=os.path.join(root,"src/shared/Questions")
themes=[f[:-4] for f in sorted(os.listdir(qdir)) if f!="init.lua"]
out=[open(os.path.join(HERE,"prelude.lua")).read()]
for (folder,name),src in mods.items():
    out.append(f'MODULES["{folder}.{name}"] = function(script)\n{src}\nend')
for t in themes:
    out.append(f'MODULES["Q.{t}"] = function(script)\n{open(os.path.join(qdir,t+".lua")).read()}\nend')
out.append('THEME_NAMES = {'+",".join(f'"{t}"' for t in themes)+'}')
scenario = sys.argv[2] if len(sys.argv) > 2 else "scenario.lua"
out.append(open(os.path.join(HERE,scenario)).read())
open(os.path.join(HERE,"bundle.lua"),"w").write("\n".join(out))
