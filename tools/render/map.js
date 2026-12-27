const {chromium}=require('playwright');const http=require('http'),fs=require('fs'),path=require('path');
(async()=>{const [f,out,size]=process.argv.slice(2);const s=JSON.parse(fs.readFileSync(f));const srv=http.createServer((q,s)=>{const f=path.join(__dirname,decodeURIComponent(q.url.split('?')[0]));if(!f.startsWith(__dirname)||!fs.existsSync(f)){s.writeHead(404);return s.end()}s.writeHead(200,{'content-type':f.endsWith('.js')?'text/javascript':f.endsWith('.html')?'text/html':f.endsWith('.png')?'image/png':'application/json'});fs.createReadStream(f).pipe(s)}).listen(0);

const b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']});const [w,h]=size.split('x').map(Number);const p=await b.newPage({viewport:{width:w,height:h}});p.on('console',m=>{if(!/GPU stall|GL Driver/.test(m.text()))console.log(m.text())});p.on('pageerror',e=>console.log(String(e)));
await p.goto('http://localhost:'+srv.address().port+'/map.html'+(process.env.Q||''));await p.waitForFunction('window.ready',null,{timeout:60000});
const t=[];for(const F of s.frames){await p.evaluate(x=>window.draw(x),F);const q=out.replace(/\.png$/,'')+'_'+F.name+'.png';await p.screenshot({path:q});t.push(q)}
await b.close();srv.close();fs.writeFileSync(out+'.json',JSON.stringify(t))})();
