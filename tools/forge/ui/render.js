const {chromium}=require('playwright');const fs=require('fs');
(async()=>{const d=JSON.parse(fs.readFileSync(__dirname+'/gi/package/icons.json')).icons;const L=fs.readFileSync(__dirname+'/list.txt','utf8').trim().split('\n').map(l=>l.split(' '));
const bad=L.filter(l=>!d[l[1]]);if(bad.length){console.log('missing',bad.map(b=>b.join(':')).join(' '));}
const b=await chromium.launch();const S=128;const names=[];
for(let s=0;s*64<L.length;s++){const part=L.slice(s*64,s*64+64);const html='<body style="margin:0;background:transparent">'+part.map((l,i)=>`<svg style="position:absolute;left:${i%8*S+7}px;top:${Math.floor(i/8)*S+7}px" width="${S-14}" height="${S-14}" viewBox="0 0 512 512" fill="#fff" color="#fff">${(d[l[1]]||{body:''}).body}</svg>`).join('');
const p=await b.newPage({viewport:{width:1024,height:1024}});await p.setContent(html);await p.screenshot({path:`${__dirname}/glyph${s+1}.png`,omitBackground:true});names.push(part.map(l=>l[0]))}
fs.writeFileSync(__dirname+'/names.json',JSON.stringify(names));await b.close();console.log(L.length)})()
