#!/usr/bin/env python3
from pathlib import Path
import os,sys,shutil,subprocess,re,hashlib,zipfile,json
P=Path(__file__).resolve().parent.parent
SDK=Path(os.environ.get('SDK',str(Path.home()/'RG35XX/RG35XX-SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot')))
S=SDK/'arm-buildroot-linux-gnueabihf/sysroot'
root=P/'.work/package'; game=root/'Roms/PORTS/Jazz Jackrabbit 2 PowerVR'
if root.exists():raise SystemExit('Package staging already exists; use a fresh working tree')
game.mkdir(parents=True)
binary=P/'.work/build/jazz2'
if not binary.exists():raise SystemExit('Build binary is missing')
shutil.copy2(binary,game/'jazz2')
subprocess.run([str(SDK/'bin/arm-buildroot-linux-gnueabihf-strip'),'--strip-unneeded',str(game/'jazz2')],check=True)
shutil.copytree(P/'.work/engine/Content',game/'Content')
# Only compiled translation catalogs belong in an install, not editing sources.
for f in (game/'Content/Translations').glob('*.po'): f.unlink()
for name in ['Source','Cache','Saves','Logs','lib','LICENSES']: (game/name).mkdir(exist_ok=True)
shutil.copy2(P/'launchers/powervr.ini',game/'powervr.ini')
shutil.copy2(P/'launchers/Jazz Jackrabbit 2 PowerVR.sh',game.parent/'Jazz Jackrabbit 2 PowerVR.sh')
for n in ['LICENSE','THIRD_PARTY_NOTICES.md','README.md']:shutil.copy2(P/n,game/n)
if (P/'dependencies/licenses').exists():shutil.copytree(P/'dependencies/licenses',game/'LICENSES',dirs_exist_ok=True)
private=game/'lib'
shutil.copy2(P/'dependencies/SDL2-PowerVR/lib/libSDL2-2.0.so.0',private/'libSDL2-2.0.so.0')
system={'libc.so.6','libm.so.6','libdl.so.2','libpthread.so.0','librt.so.1','libresolv.so.2','libutil.so.1','ld-linux-armhf.so.3','libEGL.so','libEGL.so.1','libGLESv2.so','libGLESv2.so.1','libGLESv2.so.2'}
def readelf(f,*args):return subprocess.check_output(['readelf',*args,str(f)],text=True,env={**os.environ,'LC_ALL':'C'})
def needed(f):return re.findall(r'\(NEEDED\).*\[(.*?)\]',readelf(f,'-d'))
queue=[game/'jazz2',private/'libSDL2-2.0.so.0']
# ALSA is loaded dynamically by both SDL2 and OpenAL Soft.
extra=['libasound.so.2']
seen=set()
manifest=[]
while queue or extra:
 if extra:
  deps=[extra.pop()]
 else:
  f=queue.pop(0);deps=needed(f)
 for n in deps:
  if '/' in n:raise RuntimeError('Nonportable absolute/path NEEDED: '+n)
  if n in seen or n in system:continue
  seen.add(n)
  if (private/n).exists():queue.append(private/n);continue
  choices=[S/'usr/lib'/n,S/'lib'/n]
  src=next((f for f in choices if f.exists()),None)
  if src is None:raise RuntimeError('Missing '+n)
  shutil.copy2(src,private/n);queue.append(private/n)
  manifest.append({'name':n,'sdk_file':str(src.resolve()),'sha256':hashlib.sha256(src.read_bytes()).hexdigest()})
shutil.copy2(P/'dependencies/SDL2-PowerVR/LICENSE-SDL2.txt',game/'LICENSES/SDL2.txt')
report=[]
for f in [game/'jazz2',*sorted(private.iterdir())]:
 head=readelf(f,'-h');attrs=readelf(f,'-A');dynamic=readelf(f,'-d');versions=readelf(f,'-V')
 assert 'Machine:                           ARM' in head,str(f)
 assert 'hard-float ABI' in head,str(f)
 assert not re.search(r'uClibc|gl4es|libX11|libwayland|libGLESv3',dynamic,re.I),str(f)
 report.append('\n### '+f.name+'\n'+head+attrs+dynamic+versions)
interpreter=readelf(game/'jazz2','-l')
assert '/lib/ld-linux-armhf.so.3' in interpreter
assert '$ORIGIN/lib' in readelf(game/'jazz2','-d')
assert hashlib.sha256((private/'libSDL2-2.0.so.0').read_bytes()).hexdigest()=='2fc0e5600155ac4f5ba0508eb2bceaeaaef990ea21843e9ed5740222baa7cb4d'
(P/'docs/ELF-VALIDATION.txt').write_text(interpreter+''.join(report))
(P/'dependencies/runtime-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
def zip_tree(path,target):
 with zipfile.ZipFile(target,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=9) as z:
  for f in sorted(path.rglob('*')):
   if f.is_file():z.write(f,f.relative_to(path))
   elif f.is_dir() and not any(f.iterdir()):z.write(f,str(f.relative_to(path))+'/')
 with zipfile.ZipFile(target) as z:assert z.testzip() is None
out=P/'releases/Jazz2_RG35XX_PowerVR-2.1.8.zip';zip_tree(root,out)
(P/'releases/SHA256SUMS').write_text(hashlib.sha256(out.read_bytes()).hexdigest()+'  '+out.name+'\n')
print(out)
