// node run.js <job.json> WxH [a:b[:step]]: the pictures of a shot on its island -> tb/p/<name>/NNNN.jpg
const {chromium}=require('playwright');const http=require('http'),fs=require('fs'),path=require('path');const V='/tmp/claude-0/s/451803826324/scratchpad/view',TB='/tmp/claude-0/s/451803826324/scratchpad/tb';
(async()=>{const [,,jf,size,part]=process.argv;const [w,h]=size.split('x').map(Number);const J=JSON.parse(fs.readFileSync(jf));const n=J.cams.length;let [a,b,q]=(part||'0:'+n).split(':').map(Number);b=Math.min(b||n,n);q=q||1;
const srv=http.createServer((q,r)=>{const f=path.join(V,decodeURIComponent(q.url.split('?')[0]));if(!f.startsWith(V)||!fs.existsSync(f)){r.writeHead(404);return r.end()}r.writeHead(200,{'content-type':f.endsWith('.js')?'text/javascript':f.endsWith('.html')?'text/html':f.endsWith('.png')?'image/png':f.endsWith('.jpg')?'image/jpeg':'application/json'});fs.createReadStream(f).pipe(r)}).listen(0);
const B=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']});const p=await B.newPage({viewport:{width:w,height:h}});p.on('console',m=>{if(!/GPU stall|GL Driver/.test(m.text()))console.log('page:',m.text())});p.on('pageerror',e=>console.log('ERR',e.message));
await p.goto('http://localhost:'+srv.address().port+'/play.html');await p.waitForFunction('window.ready',null,{timeout:60000});
const F=JSON.parse(fs.readFileSync(TB+'/w/'+J.file+'.json')).frames.find(f=>f.name===J.world);await p.evaluate(([f,o])=>window.stage(f,o),[F,J.opt||{}]);
let R=null;if(J.rec){R=JSON.parse(fs.readFileSync(TB+'/rec/'+J.rec+'.json'));await p.evaluate(async x=>{await window.prep(x)},R)}
const O=TB+'/p/'+J.name;fs.mkdirSync(O,{recursive:true});const t0=Date.now();let k=0;
for(let i=a;i<b;i+=q){const f=O+'/'+String(i).padStart(4,'0')+'.jpg';const [cam,fov]=J.cams[i];const G=R?R.frames[Math.min(i+(J.from||0),R.frames.length-1)]:null;await p.evaluate(([F,o])=>window.act(F,o),[G,{W:J.W,cam,fov:fov*180/Math.PI,free:J.free}]);await p.screenshot({path:f,type:'jpeg',quality:97});k++}
console.log(J.name,k,'pictures',((Date.now()-t0)/1000/k).toFixed(2),'s each');await B.close();srv.close()})();
