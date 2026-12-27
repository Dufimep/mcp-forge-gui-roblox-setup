// node shot.js name:kind:args ...   kind map = px,py,pz,lx,ly,lz[,fov[,r]]   kind fig = folder,from,n
const {chromium}=require('playwright');const http=require('http'),fs=require('fs'),path=require('path');
(async()=>{const srv=http.createServer((q,s)=>{const f=path.join(__dirname,decodeURIComponent(q.url.split('?')[0]));if(!f.startsWith(__dirname)||!fs.existsSync(f)){s.writeHead(404);return s.end()}s.writeHead(200,{'content-type':f.endsWith('.js')?'text/javascript':f.endsWith('.html')?'text/html':'application/json'});fs.createReadStream(f).pipe(s)}).listen(0);
const b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']});const p=await b.newPage({viewport:{width:1280,height:640},deviceScaleFactor:+process.env.DSF||1});p.on('console',m=>console.log('page:',m.text()));p.on('pageerror',e=>console.log('ERR',e.message));
await p.goto('http://localhost:'+srv.address().port+'/page.html');await p.waitForFunction('window.ready');let mapOn=false;
for(const a of process.argv.slice(2)){const [n,k,v]=a.split(':');if(k==='map'){if(!mapOn){await p.evaluate('showMap()');mapOn=true}await p.evaluate(x=>look(...x),v.split(',').map(Number))}else{const [f,i,c]=v.split(',');console.log(n,(await p.evaluate(x=>showFigs(...x),[f,+i||0,+c||99])).join(' '));mapOn=false}await p.screenshot({path:n+'.png'})}
await b.close();srv.close()})();
