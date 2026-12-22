// node render.cjs <saida.mp4> <audio.wav>   |   node render.cjs --quadros <pasta> t1 t2 ...
const {chromium}=require('playwright'),{spawn,execFileSync}=require('child_process'),fs=require('fs'),path=require('path'),os=require('os');
const FPS=30,DUR=42,N=FPS*DUR,JOBS=4,url='file://'+path.join(__dirname,'cena.html')+'?render';
const open=async b=>{const p=await b.newPage();await p.goto(url);await p.evaluate(()=>window.ready);return p};
const shot=async(p,t,type)=>Buffer.from((await p.evaluate(([t,y])=>{draw(t);return document.getElementById('c').toDataURL(y,.95)},[t,type])).split(',')[1],'base64');
(async()=>{
  const a=process.argv.slice(2),b=await chromium.launch();
  if(a[0]==='--quadros'){const p=await open(b);for(const t of a.slice(2))fs.writeFileSync(path.join(a[1],`q${t}.png`),await shot(p,+t,'image/png'));return b.close()}
  const tmp=fs.mkdtempSync(path.join(os.tmpdir(),'reel-'));
  await Promise.all([...Array(JOBS)].map(async(_,j)=>{const p=await open(b);for(let i=j;i<N;i+=JOBS)fs.writeFileSync(path.join(tmp,String(i).padStart(5,'0')+'.jpg'),await shot(p,i/FPS,'image/jpeg'))}));
  await b.close();
  execFileSync('ffmpeg',['-y','-loglevel','error','-framerate',FPS,'-i',path.join(tmp,'%05d.jpg'),'-i',a[1],'-vf','scale=out_color_matrix=bt709:out_range=tv,format=yuv420p','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-c:v','libx264','-crf','18','-preset','slow','-c:a','aac','-b:a','192k','-ar','48000','-t',DUR,'-movflags','+faststart',a[0]],{stdio:'inherit'});
  fs.rmSync(tmp,{recursive:true});
})();
