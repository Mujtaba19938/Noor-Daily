"""Turns the EveryAyah zip in <cache>/recitation into the small recordings of the app."""
import json,pathlib,re,subprocess,sys,zipfile
from concurrent.futures import ThreadPoolExecutor
cache=pathlib.Path(sys.argv[1])
root=cache/'recitation'
src=root/'mp3'
out=pathlib.Path('android/app/src/main/assets/recitation')
src.mkdir(exist_ok=True)
out.mkdir(parents=True,exist_ok=True)
sur=json.load(open('assets/content/surahs.json'))
want=[f"{s['id']:03}{a:03}" for s in sur for a in range(1,s['ayahs']+1)]
z=zipfile.ZipFile(root/'alafasy.zip');names={pathlib.PurePosixPath(n).name:n for n in z.namelist() if re.fullmatch(r'(.*/)?\d{6}\.mp3',n)}
missing=[w for w in want if w+'.mp3' not in names];print('wanted',len(want),'missing',missing,flush=True)
for w in want:
  p=src/(w+'.mp3')
  if w not in missing and not p.exists():p.write_bytes(z.read(names[w+'.mp3']))
def conv(w):
  o=out/(w+'.ogg')
  if o.exists():return
  t=out/(w+'.part')
  r=subprocess.run(['ffmpeg','-v','error','-y','-i',src/(w+'.mp3'),'-map','0:a:0','-map_metadata','-1','-ac','1','-c:a','libopus','-b:a','16k','-application','audio','-f','ogg',t],capture_output=True,text=True)
  if r.returncode or r.stderr:print(w,r.returncode,r.stderr[-150:],flush=True)
  if not r.returncode:t.rename(o)
with ThreadPoolExecutor(3) as p:list(p.map(conv,[w for w in want if w not in missing]))
made={f.stem for f in out.glob('*.ogg')}
if made!=set(want):sys.exit(f'incomplete: {len(made)} of {len(want)} recordings')
print('DONE',len(list(out.glob('*.ogg'))),sum(f.stat().st_size for f in out.glob('*.ogg'))/1e6,'MB',flush=True)
