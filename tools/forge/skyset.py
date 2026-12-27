# the skies themselves (read by skies.py)
memo={}
def once(k,f):
    if k not in memo: memo[k]=f()
    return memo[k]
def hub(s):
    su=(-28,13);s.grad((-90,c('8fa4d6')),(-4,c('ffd9b8')),(0,c('ffe3bd')),(7,c('ffd3b2')),(18,c('e9c3d0')),(38,c('93b4ea')),(90,c('4f86dc')));s.sun(su,2.2,c('fffbe6'),c('ffd79a'),.9);s.rays(su,c('ffe6b8'),.28,26);s.cirrus(c('fff0e6'),.55,1.2,3,.4,6,.12)
    s.moon((46,40),3.4,c('f6f4ff'),c('b9c6ec'),c('dfe6ff'),k=.12)
    s.heaps('day',su,c('b59cc9'),c('f3c3bf'),c('fff6e6'),c('fff0c8'),haze=(c('ffd9bd'),9))
    def a(): q=Sil(1);q.ridge(peaks(2,-3,11,2.6));return q
    def b(): q=Sil(2);q.ridge(peaks(6,-4,7.5,3.4,1.1));[q.poly(z,e,tower(1,w,n)) for z,e,w,n in((-52,1.0,1.1,5),(33,1.2,.9,4),(140,1,1,5),(222,.8,.9,4))];return q
    s.land(once('h1',a),c('b6a6d8'),c('fbd5c0'),(-3,9),c('ffd9c4'),.5,-1,1,(c('fff4ee'),c('d3c6ea'),1.1,5));s.land(once('h2',b),c('8b86c4'),c('f4c8bb'),(-3,5),c('d8b0c8'),.35,-1,5)
    s.sea(c('b09ac8'),c('f0c4bd'),c('fff2e0'),c('ffdcbd'),su,1,1.1)
def bamboo(s):
    su=(34,24);s.grad((-90,c('7fb7b0')),(-3,c('e6f4d8')),(3,c('eef8dc')),(14,c('c4ecdc')),(36,c('83d0de')),(90,c('3f9fd0')));s.sun(su,2.0,c('fffff0'),c('fbffcf'),.75);s.rays(su,c('fbffd8'),.34,22,4);s.cirrus(c('ffffff'),.6,1.5,8,1.1,8,.1);s.heaps('low',su,c('9cc9c8'),c('d8efe0'),c('ffffff'),c('fffde0'),20,.9,(c('e6f4d8'),7),3)
    def m(k,se,h,n): return lambda:(lambda q:(q.ridge(karst(se,-3-k,h,n)),q)[1])(Sil(se))
    s.land(once('b1',m(0,3,19,20)),c('8cc9bd'),c('dcf1d9'),(0,15),c('b9e4c9'),.5,1,1);s.land(once('b2',m(1,8,14,20)),c('56a68f'),c('cdebd0'),(-1,11),c('93d3a4'),.55,1,4);s.land(once('b3',m(2,14,8.5,16)),c('2f7f69'),c('b7e0c2'),(-2,8),c('62b585'),.6,1,9)
    s.sea(c('8fc4bf'),c('d3ecdc'),c('ffffff'),c('e2f3d8'),su,3,.9)
def ember(s):
    su=(-22,5);s.grad((-90,c('5a1420')),(-3,c('ff9a4a')),(2,c('ffae58')),(9,c('f0633c')),(22,c('a3303c')),(45,c('5a1c3c')),(90,c('2c1230')));s.sun(su,2.6,c('fff0b8'),c('ffb050'),.9);s.deck(c('3c1630'),c('b5403c'),c('ffa44e'),.95,.62,2,-.02,su,7);s.glow((24,9),c('ff6a24'),14,.8)
    def v():
        q=Sil(3);q.ridge(peaks(5,-4,7,3));a=A1*180/pi
        for z,h,w in((24,17,17),(-64,11,13),(112,14,15),(200,18,18),(276,12,13)): d=np.abs((a-z+180)%360-180);q.ridge(np.minimum(-4+(h+4)*np.clip(1-d/w,0,1)**1.35*1.12+line(int(z)+90,14,5)*.8*(d<w),h-.4+line(3,40,3)*.5))
        for z,h in((24,17),(112,14),(200,18)):
            for i in range(5):
                r=q.r;x,y=z+r.uniform(-1.6,1.6),h-.9;sg=1 if x>z else -1
                for t in range(int(h*1.6)): w=.2*(1-t/(h*1.9));nx=x+sg*r.uniform(.05,.75);q.poly(0,0,[(x-w,y),(x+w,y),(nx+w,y-.62),(nx-w,y-.62)],1,(255,int(190-t*4.2),70));x,y=nx,y-.6
        return q
    s.land(once('e1',v),c('4a1c30'),c('f4743c'),(-4,8),c('9c3a38'),.75,-1,2)
    def r(): q=Sil(4);q.ridge(peaks(9,-6,5.4,5,.9));return q
    s.land(once('e2',r),c('2b1224'),c('c8452c'),(-6,2),c('6c2630'),.5,-1,5);x=(s.az-24+180)%360-180;p=np.stack([x*.09,s.el*.1-3,x*0+2]).astype(F);sm1=np.exp(-((x-2-(s.el-17)*.35)/(1.5+np.maximum(s.el-17,0)*.42))**2)*sm(15.5,18,s.el)*(1-sm(34,58,s.el));n=fbm(p*3,6,.58);s.over(mix(c('3a1628'),c('c4543a'),sm(-.25,.4,n-(s.el-18)*.016)),np.clip(sm1*(1+n*.8)*1.15,0,.95))
    s.sea(c('5a1a26'),c('b63a2a'),c('ffae52'),c('ff9a4c'),su,5,1.1,c('ff6a1e'),swell=1.2)
def storm(s):
    su=(-30,7);s.grad((-90,c('2a4468')),(-2,c('c7e0ea')),(3,c('d9edf0')),(10,c('8fb6d2')),(26,c('547ba8')),(90,c('2b466f')));s.glow(su,c('fff3cf'),17,.85);s.deck(c('2c4468'),c('86a9c8'),c('eaf6ff'),.96,.55,6,-.14,su,6);s.heaps('tower',su,c('2f486e'),c('6c90b6'),c('d9ecf6'),c('fff6da'),-20,.96,(c('bcd6e4'),8),0,scale=.86)
    for a,w in((40,9),(-78,8),(150,12)): d=(s.az-a+180)%360-180;s.over(c('5c7ea4'),.55*np.exp(-(d/w)**2)*sm(17,8,s.el)*sm(-1,1.5,s.el)*(.75+.25*noise(np.stack([d*1.3+s.el*.14,s.el*.03,d*0+a]).astype(F))))
    s.bolt(38,21,-1,c('e6f2ff'),4);s.bolt(-74,17,0,c('dceaff'),9);s.bolt(149,22,-1,c('e6f2ff'),12)
    def r():
        q=Sil(7);r_=q.r
        for i in range(30): z=r_.uniform(0,360);h=r_.uniform(1.5,8);w=r_.uniform(1.,2.6);q.poly(z,-3,[(w,0),(w*.9,h*.6),(w*.35,h),(-w*.3,h*.9),(-w*.7,h*.5),(-w*1.1,0)])
        for z in(16,-108): q.poly(z,-1,[(.8,0),(.55,7),(.85,7),(.85,7.3),(.5,7.4),(.5,8.6),(0,9.3),(-.5,8.6),(-.5,7.4),(-.85,7.3),(-.85,7),(-.55,7),(-.8,0)]);q.dot(z,7,.42,(255,236,170))
        return q
    s.land(once('s1',r),c('3d5a80'),c('b8d2de'),(-3,4));s.glow((16,7),c('ffe9a8'),6,.7);s.sea(c('33527c'),c('7298bb'),c('e2f0f5'),c('cfe4ea'),su,8,1.0,c('24406a'),swell=1.5)
def moon(s):
    mo=(20,14);s.grad((-90,c('2a1c5c')),(-3,c('b28ae0')),(4,c('9674d6')),(16,c('6249b4')),(40,c('38297f')),(90,c('1b1550')));s.nebula((.5,.6,.35),.3,(c('6a3fb8'),c('3f5ad0'),c('d79cf0')),4,.6,.3);s.stars(2600,4,6,1,.03);s.moon(mo,8.6,c('fff8dc'),c('d3bde4'),c('e3c8ff'),k=.9);s.cirrus(c('c9a8f0'),.42,1.1,5,.2,8,.2,6);s.heaps('low',mo,c('4d3a94'),c('8565c8'),c('e9d2ff'),c('fff0d8'),60,.93,(c('a582dc'),8),4)
    def a(): q=Sil(11);q.ridge(peaks(12,-3,10,2.4,1.5));return q
    def b():
        q=Sil(12);q.ridge(hills(4,-3,5,4));[q.poly(z,1.2,tower(1,w,n)) for z,w,n in((-27,1.25,5),(98,1.1,4),(175,1.2,5),(262,1,4))]
        for z in(6,60,-70,130,215,300): q.poly(z,.6,[(1.9,3.7),(2.2,4.2),(-2.2,4.2),(-1.9,3.7),(-1.35,3.7),(-1.4,0),(-1.1,0),(-1.05,2.9),(1.05,2.9),(1.1,0),(1.4,0),(1.35,3.7)])
        for z in(-27,98,175,262): [q.dot(z+dx,1.2+y,.16,(255,214,130)) for dx,y in((0,.35),(.35,.35),(-.35,.35),(0,1.5),(0,2.6))]
        return q
    s.land(once('m1',a),c('5a45a8'),c('a582dc'),(-3,8),c('8f74d6'),.55,1,3);s.land(once('m2',b),c('35267c'),c('8d6bd0'),(-3,4.5));s.sea(c('46338c'),c('7d5cc4'),c('ddc4fa'),c('ab86de'),mo,4,1.0)
def celestial(s):
    su=(0,12);s.grad((-90,c('f0b8a8')),(-3,c('fff0c4')),(5,c('ffe6ae')),(15,c('ffcbb0')),(30,c('e0b4dc')),(52,c('94b0ee')),(90,c('5b8ce6')));s.rays(su,c('fff4cc'),.5,20,2,80);s.sun(su,3.4,c('ffffff'),c('ffe49a'),1)
    x,y=s.frame_at(su);d=np.nan_to_num(np.sqrt(x*x+y*y),nan=999)
    for r,w,k in((15,.22,.75),(17,.6,.4),(27,.16,.5)): s.screen(c('fff3c0'),k*np.exp(-((d-r)/w)**2))
    a=np.nan_to_num(np.arctan2(y,x));s.screen(c('fff3c0'),.6*(np.exp(-((d-21.5)/1.6)**2)*sm(.9,.99,np.cos(a*24))));s.cirrus(c('fff6ee'),.7,1.3,11,.8,18,.08);s.heaps('tower',su,c('c79cc4'),c('ffd0b4'),c('fffaf0'),c('fff2c0'),0,1,(c('ffe6b8'),7),-3,scale=.8)
    def p():
        q=Sil(21)
        for z,e,w in((-27,17,4.6),(31,21,3.6),(-68,11,3.6),(80,14,4.4),(150,18,4),(205,12,3.4),(258,20,4.6)):
            q.poly(z,e,isle(w))
            for dx,h,b in((0,1.5,.16),(-.42,.95,.12),(.42,1.0,.12),(.2,.75,.09),(-.22,.8,.09)): q.poly(z+dx*w,e+.1*w,spire(b*w*.6,h*w*.62))
        return q
    s.land(once('c1',p),c('e6b6b0'),c('ffe2b8'),(4,24));s.sea(c('d8a4c0'),c('ffd4b8'),c('ffffff'),c('fff0c6'),su,7,1.1)
def frost(s):
    s.grad((-90,c('6f9cd0')),(-3,c('f6e6f0')),(3,c('f4dcea')),(9,c('b8c8f0')),(20,c('6a96dc')),(40,c('2c56aa')),(90,c('142f74')));s.glow((-34,4),c('ffe0d0'),20,.6);s.stars(900,9,28,.7,.03);s.aurora((c('7dffd4'),c('5fc8ff'),c('d08cff')),6,165,24,30,3,1.25);s.cirrus(c('ffffff'),.35,1.4,15,.3,6,.25,7)
    def a(): q=Sil(31);q.ridge(peaks(22,-3,22,2.2,1.55));return q
    def b(): q=Sil(32);q.ridge(peaks(27,-5,15,3.2,1.5));return q
    def d(): q=Sil(33);r=q.r;[q.poly(r.uniform(0,360),-4,shard(r.uniform(.5,1.6),r.uniform(3,9),r.uniform(-1,1))) for _ in range(64)];return q
    sn=(c('ffffff'),c('aac6f0'),1.5,4);s.land(once('f1',a),c('7ea6de'),c('e2e4f6'),(-1,12),c('b9d2f4'),.7,-1,2,sn);s.land(once('f2',b),c('5484c8'),c('d2def4'),(-3,8),c('9cc0ee'),.7,-1,7,(c('fbfdff'),c('8fb4e8'),1.3,3));s.land(once('f3',d),c('8cc6f0'),c('dcecfa'),(-4,5));s.sea(c('7ea8dc'),c('c6dcf4'),c('ffffff'),c('eee8f6'),(-34,14),9,1.0)
def abyss(s): # looking up from the sea floor
    s.grad((-90,c('03203c')),(-20,c('06406a')),(0,c('0f7a96')),(16,c('189cae')),(42,c('3fcfca')),(68,c('a4f6e2')),(90,c('e8fff6')))
    y=np.maximum(s.D[1],.16);p=np.stack([s.D[0]/y*2.2,s.D[2]/y*2.2,y*0+1]).astype(F);w=fbm(p*.8,3);n=1-np.abs(noise(p*1.5+w*1.3));n2=1-np.abs(noise(p*2.4-w*1.7+8));s.screen(c('eafff8'),np.clip((n*n2)**5*1.5,0,1)*sm(16,52,s.el))
    for i,(a,k) in enumerate(((-38,.5),(-12,.7),(8,.5),(30,.75),(66,.5),(120,.6),(170,.7),(230,.55),(290,.6))): d=(s.az-a-(s.el-30)*.22*(1 if i%2 else -1)+180)%360-180;s.screen(c('bffff0'),k*.62*np.exp(-(d/(2.2+i%3*1.5+np.maximum(0,30-s.el)*.05))**2)*sm(-8,34,s.el)*sm(80,54,s.el))
    def a(): q=Sil(41);q.ridge(karst(42,-6,20,18));return q
    def b():
        q=Sil(42);q.ridge(hills(9,-7,8,3));r=q.r
        for z in(-30,48,128,214,300): # broken pillars of a drowned city
            for i in range(5): h=r.uniform(4,12);x=z+i*3.1-6;q.poly(x,-2,[(.62,0),(.5,h),(.8,h+.1),(.8,h+.6),(-.8,h+.6),(-.8,h+.1),(-.5,h),(-.62,0)])
            q.poly(z-1.4,8.2,[(5.6,0),(5.6,.7),(-5.6,.9),(-5.6,.1)])
        for _ in range(46):
            z=r.uniform(0,360);h=r.uniform(5,17);sw=r.uniform(.5,1.4);ph=r.uniform(0,6);L=[(sw*math.sin(t*5+ph)*t,t*h) for t in np.linspace(0,1,16)];q.poly(z,-5,[(x-.26*(1-j/17),y) for j,(x,y) in enumerate(L)]+[(x+.26*(1-j/17),y) for j,(x,y) in list(enumerate(L))[::-1]])
        return q
    s.land(once('a1',a),c('12809a'),c('0f7a96'),(-6,12),c('2fa8b4'),.5,1,2);s.land(once('a2',b),c('0a4f74'),c('0c6a88'),(-6,9));r=random.Random(3)
    for i in range(80): at=(r.uniform(0,360),r.uniform(-20,60));q=r.uniform(.15,.7);d=np.degrees(np.arccos(np.clip(s.to(*at),-1,1)));s.screen(c('dffff8'),.5*np.exp(-((d-q)/.07)**2)+.35*np.exp(-(d/(q*.3))**2)*0+.12*(d<q))
    s.sea(c('04304f'),c('0a5a7c'),c('27a0ac'),c('0f7694'),(20,60),12,1.2,c('021a34'),swell=.8)
def dune(s):
    su=(26,17);s.grad((-90,c('c98a52')),(-3,c('fff0c0')),(4,c('ffe7ac')),(14,c('f8d79c')),(30,c('a8d4cc')),(55,c('4fb0d4')),(90,c('2784c4')));s.sun(su,3.6,c('fffdf0'),c('fff0b0'),1);s.cirrus(c('fffaf0'),.8,1.0,21,1.3,14,.02,7)
    s.moon((-46,34),4.2,c('fdf6e6'),c('a9d2cc'),c('ffffff'),k=.1)
    def a():
        q=Sil(51);q.ridge(hills(33,-4,5,2.4));[q.poly(z,-3,[(w,0),(0,w*.86),(-w,0)]) for z,w in((-24,13),(-41,8),(60,10),(130,14),(150,8),(226,12),(300,9))];return q
    def aa(): q=Sil(54);[q.poly(z,-3,[(0,w*.86),(-w,0),(-w*.42,0)]) for z,w in((-24,13),(-41,8),(60,10),(130,14),(150,8),(226,12),(300,9))];return q
    def d(k,b,h,f): return lambda:(lambda q:(q.ridge(b+h*np.abs(line(k,f,2))**.8*1.5),q)[1])(Sil(k))
    s.land(once('d1',a),c('f0c488'),c('ffecbc'),(-4,9));s.land(once('d1b',aa),c('d29c78'),c('f8dcae'),(-4,8));s.land(once('d2',d(52,-3,6,2.2)),c('e2a868'),c('ffe2a8'),(-4,5),c('ffd594'),.7,1,3);s.land(once('d3',d(57,-6,6,3)),c('c97f4e'),c('f6c884'),(-7,1.5),c('f7bd74'),.8,1,8)
    s.sea(c('c08050'),c('eab678'),c('fff0c4'),c('ffe6b0'),su,14,.8,swell=.8)
def fungal(s):
    s.grad((-90,c('1c1650')),(-3,c('3fb0ae')),(4,c('3c8cb0')),(15,c('4656aa')),(36,c('352c80')),(90,c('17123f')));s.nebula((-.3,.75,.4),.36,(c('2a9c9c'),c('7a3cc0'),c('8cf5d0')),9,.7,.25);s.stars(1500,21,8,.8,.03,('ffffff','baffe8','e8c8ff'));s.glow((-24,10),c('7cf5d8'),22,.5);s.cirrus(c('6fd0c8'),.25,1.2,31,.9,10,.2,5)
    def f(k,n,lo,hi,b,lt): 
        def g():
            q=Sil(k);q.ridge(hills(k,b-2,4,3));r=q.r
            for i in range(n):
                z=i/n*360+r.uniform(-5,5);h=r.uniform(lo,hi);w=h*r.uniform(.42,.72);q.poly(z,b-1,mush(w,h))
                if lt:
                    for j in range(6): t=r.uniform(.25,2.9);u=r.uniform(.35,.85);q.dot(z+w*u*math.cos(t),b-1+h+w*.62*u*math.sin(t),r.uniform(.1,.26),(130,255,214) if r.random()<.6 else (226,150,255))
                    for j in range(5): x=(j-2)*w*.36;q.poly(z+x,b-1+h-.05*w,[(.05,0),(.03,-w*r.uniform(.2,.6)),(-.05,0)],1,(120,240,214))
            return q
        return g
    s.land(once('g1',f(61,17,12,25,-3,0)),c('3d6cae'),c('3fa6b0'),(-3,16));s.land(once('g2',f(62,20,7,15,-4,1)),c('3a3c94'),c('3a90a8'),(-4,9),glow=.9);s.land(once('g3',f(63,24,3,8,-5,1)),c('241f66'),c('2c6c92'),(-5,4))
    r=random.Random(8)
    for i in range(70): at=(r.uniform(0,360),r.uniform(1,46));s.glow(at,c(r.choice(('8cffdc','e29cff','fff0a8'))),r.uniform(.3,.9),.75)
    s.sea(c('231c62'),c('3a5aa0'),c('7ce8d4'),c('3ea8b0'),(-24,20),16,1.1)
def iron(s):
    su=(-18,8);s.grad((-90,c('3c241f')),(-3,c('ffc06a')),(4,c('f8a95c')),(13,c('c87850')),(28,c('8a5350')),(55,c('56404f')),(90,c('352c40')));s.sun(su,3.2,c('fff2c4'),c('ffc268'),.85);s.deck(c('46333c'),c('b27a5c'),c('ffcb80'),.85,.5,23,.05,su,8)
    def f(k,n,b,lo,hi,lt):
        def g():
            q=Sil(k);r=q.r
            for i in range(n):
                z=i/n*360+r.uniform(-3,3);t=r.random();w=r.uniform(1.4,3.6);h=r.uniform(lo,hi)
                if t<.34: q.poly(z,b,[(.62,0),(.4,h*1.25),(.56,h*1.25),(.56,h*1.3),(-.56,h*1.3),(-.56,h*1.25),(-.4,h*1.25),(-.62,0)]);lt and q.poly(z,b+h*1.3,[(.4,0),(.3,.5),(0,1.1),(-.3,.4),(-.4,0)],1,(255,190,90))
                elif t<.72:
                    p=[(w,0),(w,h*.55)]
                    for j in range(4): x=w-(j+1)*w*.5;p+=[(x+w*.5,h*.55+w*.42),(x,h*.55)]
                    q.poly(z,b,p+[(-w,0)]);lt and [q.poly(z+x*w*.42,b+y*h*.24+.6,[(.16,0),(.16,.36),(-.16,.36),(-.16,0)],1,(255,196,104)) for x in(-2,-1,0,1,2) for y in(0,1) if r.random()<.7]
                elif t<.86: R=h*.42;q.poly(z,b+h*.34,[((R*(1.16 if (j//2)%2 else .95))*math.cos(j/40*6.283),(R*(1.16 if (j//2)%2 else .95))*math.sin(j/40*6.283)) for j in range(40)])
                else: q.poly(z,b,[(.25,0),(.22,h*1.1),(3.4,h*1.1+.2),(3.4,h*1.1+.5),(.2,h*1.1+.9),(-1.4,h*1.1+.5),(-1.4,h*1.1),(-.22,h*1.05),(-.25,0)]);q.poly(z+3.1,b+h*1.1-2,[(.04,0),(.04,2.2),(-.04,2.2),(-.04,0)])
            q.poly(0,b-6,[(-180,0),(-180,6.3),(180,6.3),(180,0)]);return q
        return g
    s.land(once('i1',f(71,44,-2,7,17,0)),c('a8685a'),c('f6ab62'),(-2,15));az=s.az
    for a,h,k in((-31,15,.8),(13,18,.9),(56,14,.8),(100,17,.8),(156,16,.8),(230,18,.9),(292,14,.8)): d=(az-a+180)%360-180;e=s.el-h;n=fbm(np.stack([d*.22,e*.2-2,d*0+a]).astype(F),6,.58);q=np.exp(-((d-np.maximum(e,0)*.55)/(.7+np.maximum(e,0)*.3))**2)*sm(-.4,1,e)*(1-sm(10,30,e));s.over(mix(c('6d4448'),c('eaa46e'),sm(-.2,.45,n)),np.clip(q*(1+n)*k,0,.85))
    s.land(once('i2',f(72,52,-3,5,11,1)),c('5c3b45'),c('d48450'),(-3,8));s.land(once('i3',f(73,46,-5,3,7,1)),c('34242f'),c('9c5a40'),(-5,3));s.sea(c('4a2f31'),c('94583e'),c('ffc37c'),c('f4ac60'),su,18,1.1,c('2c1c22'))
def blood(s):
    mo=(-14,15);s.grad((-90,c('24060f')),(-3,c('e8505a')),(4,c('c83448')),(15,c('8c1c36')),(38,c('4a1028')),(90,c('1f0818')));s.stars(700,31,22,.55,.02,('ffd0d0','ffffff','ffb0b8'))
    s.glow(mo,c('ff5a5a'),38,.75);s.glow(mo,c('ff9a80'),14,.8);x,y=s.frame_at(mo);d=np.nan_to_num(np.sqrt(x*x+y*y),nan=99);s.screen(c('ffd6c0'),np.exp(-np.maximum(d-8.5,0)/1.0)*(d>8.1)+.0);s.moon(mo,8.6,c('ff8a70'),c('a41c34'),c('ff5050'),(-.55,.6,.5),.5);s.cirrus(c('ff7474'),.4,1.0,37,.25,8,.1,6);s.heaps('low',mo,c('3c0c22'),c('8f2038'),c('ff8c78'),c('ffc0a0'),130,.95,(c('c23a4a'),8),5)
    def a(): q=Sil(81);q.ridge(peaks(41,-3,12,2.6,1.8));return q
    def b():
        q=Sil(82);q.ridge(peaks(46,-5,8,4,1.2));r=q.r
        for z in(22,-60,104,186,262):
            for dx,w,h in((0,1.05,15),(-2.3,.7,10.5),(2.2,.75,11.5),(-3.9,.5,7.5),(3.9,.5,8),(1.1,.4,8.8),(-1.1,.4,8.4)): q.poly(z+dx,-1,spire(w,h));[q.poly(z+dx,-1+h*u,[(.13,0),(.13,.42),(0,.62),(-.13,.42),(-.13,0)],1,(255,140,96)) for u in(.2,.36,.47) if r.random()<.75]
            q.poly(z,-1,[(5,0),(5,3.6),(-5,3.6),(-5,0)])
        for i in range(26): z,e=r.uniform(-60,60)+(180 if i%3==0 else 0),r.uniform(12,34);k=r.uniform(.35,.8);q.poly(z,e,[(0,0),(.5,.42),(1.3,.35),(.95,.05),(.62,.1),(.3,-.2),(0,-.35),(-.3,-.2),(-.62,.1),(-.95,.05),(-1.3,.35),(-.5,.42)],k)
        return q
    s.land(once('l1',a),c('7a1c34'),c('d24452'),(-3,9),c('b83a4a'),.6,-1,3);s.land(once('l2',b),c('320a1e'),c('9c2438'),(-4,4));s.sea(c('38091a'),c('8a1c32'),c('ff806e'),c('da4852'),mo,21,1.1,c('1e0510'))
def prism(s):
    s.grad((-90,c('8c7ce0')),(-3,c('ffe2f4')),(5,c('ffd2ee')),(17,c('dcc0fa')),(36,c('a6bcfb')),(62,c('86d6f4')),(90,c('8cf0e4')))
    x,y=s.frame_at((0,-14));d=np.nan_to_num(np.sqrt(x*x+y*y),nan=999);t=(d-44)/11;hue=np.clip(t,0,1);R=np.stack([np.interp(hue,[0,.2,.4,.6,.8,1],v) for v in([.72,.45,.45,1,1,1],[.45,.65,1,.96,.72,.5],[1,1,.75,.5,.45,.62])],-1).astype(F);k=sm(0,.12,t)*(1-sm(.88,1,t))*sm(-2,8,s.el)*.62;s.c=1-(1-np.clip(s.c,0,1))*(1-R*k[...,None])
    n=fbm(s.D*2.4+3,5);s.screen(mix(c('ff9ce0'),c('8ce8ff'),sm(-.2,.25,n)),.25*sm(-.1,.5,fbm(s.D*3+30,6)));s.stars(500,41,14,.8,.16);s.heaps('day',(20,20),c('b096e6'),c('f0c4f0'),c('ffffff'),c('fff4ff'),70,.96,(c('ffdcf2'),8),-1)
    def q_(k,n,b,lo,hi):
        def g():
            q=Sil(k);r=q.r
            for i in range(n):
                z=i/n*360+r.uniform(-4,4)
                for j in range(r.randint(2,5)): w=r.uniform(.6,1.9)*hi/14;q.poly(z+r.uniform(-2.4,2.4),b,shard(w,r.uniform(lo,hi),r.uniform(-2.4,2.4)))
            return q
        return g
    s.land(once('p1',q_(91,20,-3,9,21)),c('c4a6f2'),c('ffd8f2'),(-2,18));m=strip(once('p1',q_(91,20,-3,9,21)).out()[0],s.az,s.el);f=noise(np.stack([s.D[0]*26+s.el*.12,s.D[2]*26,s.el*.02]).astype(F));s.screen(c('ffffff'),m*sm(.1,.3,f)*.34);s.screen(c('8cf0ff'),m*sm(.1,.3,-f)*.2)
    s.land(once('p2',q_(92,30,-4,4,11)),c('9a7fdc'),c('f4c4ee'),(-4,9));m=strip(once('p2',q_(92,30,-4,4,11)).out()[0],s.az,s.el);s.screen(c('c8f4ff'),m*sm(.1,.3,noise(np.stack([s.D[0]*40-s.el*.1,s.D[2]*40,s.el*.02]).astype(F)))*.5);s.sea(c('a48ee4'),c('ecc4f0'),c('ffffff'),c('ffe0f4'),(20,20),23,1.0)
def grave(s):
    mo=(16,13);s.grad((-90,c('1a2c2c')),(-3,c('b4d8bc')),(4,c('98c0aa')),(14,c('628e86')),(34,c('375a60')),(90,c('1c3440')));s.moon(mo,6.4,c('f4ffe6'),c('a8cdb4'),c('d2ffd8'),(.7,.35,.35),.8);s.deck(c('2b464a'),c('7fa89c'),c('d8ffe0'),.88,.6,43,-.02,mo,7)
    def tree(q,z,b,h):
        r=q.r
        def br(x,y,a,l,w,k):
            nx,ny=x+math.cos(a)*l,y+math.sin(a)*l;dx,dy=-math.sin(a)*w,math.cos(a)*w;q.poly(z,b,[(x+dx,y+dy),(nx+dx*.6,ny+dy*.6),(nx-dx*.6,ny-dy*.6),(x-dx,y-dy)])
            if k: [br(nx,ny,a+u+r.uniform(-.25,.25),l*r.uniform(.6,.82),w*.6,k-1) for u in((-.6,.55) if r.random()<.6 else (-.8,.05,.7))]
        br(0,0,pi/2+r.uniform(-.15,.15),h*.34,h*.035,5)
    def a(): q=Sil(101);q.ridge(hills(51,-3,11,1.8));return q
    def b():
        q=Sil(102);h=hills(55,-4,8,2.6);q.ridge(h);r=q.r;H_=lambda z:float(h[int((z%360)*PX)%SW])-.3
        for i in range(74):
            z=r.uniform(0,360);w=r.uniform(.4,.8);t=r.uniform(-.12,.12);u=r.random();q.poly(z,H_(z),[(w,0),(w+t,1.6*w)]+[(w*math.cos(a)+t*1.4,1.6*w+w*.9*math.sin(a)) for a in np.linspace(.2,pi-.2,7)]+[(-w+t,1.6*w),(-w,0)] if u<.7 else [(w*.42,0),(w*.3,3.4*w),(0,4.4*w),(-w*.3,3.4*w),(-w*.42,0)])
        for i in range(17): z=i*21.2+r.uniform(-6,6);tree(q,z,H_(z),r.uniform(6,12))
        for i in range(22): z=r.uniform(0,360);q.dot(z,H_(z)+r.uniform(.6,3),.2,(150,255,206))
        return q
    s.land(once('v1',a),c('5f8a82'),c('a4c8b0'),(-3,9));s.land(once('v2',b),c('223a40'),c('7fa898'),(-4,5));s.sea(c('2e4a4c'),c('6f968a'),c('d2f2d6'),c('a8ccb2'),mo,26,.9,c('1c3034'),swell=.75)
def astral(s):
    s.grad((-90,c('0a0a34')),(-12,c('1a1c66')),(0,c('3a3ca8')),(10,c('2a2c8c')),(35,c('141658')),(90,c('090a30')));s.nebula((.72,.5,.22),.27,(c('3a4cd8'),c('a044c8'),c('ffd0b0')),13,1.05,.65);s.nebula((-.4,.2,.8),.5,(c('1c6cc0'),c('5a2ca8'),c('58c8e8')),53,.55,.3);s.stars(9000,51,-90,1,.02);s.glow((-30,38),c('ffe8d0'),16,.5)
    s.planet((27,15),8.2,(c('3c5cc8'),c('7fb4ff'),c('f0e4ff')),c('ffe2b0'),.42);s.planet((-36,15),3.6,(c('a83c5c'),c('ff9c70'),c('ffe0a8')),None,.2);s.planet((-52,42),2.2,(c('2c8c88'),c('74f0cc'),c('eafff0')),None,-.3);s.planet((128,28),9,(c('8c3cb0'),c('e48cf0'),c('ffd8f0')),c('c8d8ff'),-.35,(.6,.4,.6));s.planet((214,22),5,(c('b06c2c'),c('ffc470'),c('fff0c0')),None,.5)
    r=random.Random(5)
    for z,e,n in((6,36,6),(70,40,5),(-70,30,6),(165,38,6),(250,36,6)): # constellations
        p=[(z+r.uniform(-9,9),e+r.uniform(-7,7)) for _ in range(n)];p.sort()
        for a,b in zip(p,p[1:]): 
            A,B=[np.array([math.sin(math.radians(q[0]))*math.cos(math.radians(q[1])),math.sin(math.radians(q[1])),-math.cos(math.radians(q[0]))*math.cos(math.radians(q[1]))]) for q in(a,b)];N=np.cross(A,B);N/=np.linalg.norm(N);M=(A+B)/np.linalg.norm(A+B);dl=np.degrees(np.arcsin(np.clip(s.D[0]*N[0]+s.D[1]*N[1]+s.D[2]*N[2],-1,1)));on=s.D[0]*M[0]+s.D[1]*M[1]+s.D[2]*M[2]>float(A@M);s.screen(c('a8c8ff'),.6*np.exp(-(dl/.07)**2)*on)
        for q in p: s.glow(q,c('f0f6ff'),.6,1)
    def f():
        q=Sil(111);r=q.r
        for z in range(0,360,24): z+=r.uniform(-7,7);e,w=r.uniform(1,15),r.uniform(1,3.2);q.poly(z,e,isle(w))
        return q
    s.land(once('t1',f),c('2c2f84'),c('4a50c0'),(-4,18));s.sea(c('16185a'),c('3438a0'),c('a8b8ff'),c('3e42b0'),(27,24),31,1.0,c('0c0d3c'))
def void(s):
    h=(0,16);s.grad((-90,c('0c0220')),(-6,c('7a22b8')),(3,c('6a1ca8')),(16,c('3c0f72')),(40,c('1c0744')),(90,c('0b0322')));s.nebula((.2,.9,.1),.42,(c('6a1cc0'),c('c03cd8'),c('5cc8ff')),23,.7,.4);s.stars(1600,61,-90,.8,.03,('ffffff','f0c0ff','a8e0ff'))
    x,y=s.frame_at(h);x,y=np.nan_to_num(x,nan=999.),np.nan_to_num(y,nan=999.);t=.32;u,v=x*math.cos(t)+y*math.sin(t),-x*math.sin(t)+y*math.cos(t);d=np.sqrt(x*x+y*y);s.glow(h,c('b050ff'),30,.65)
    q=np.sqrt(u*u+(v/.26)**2);a=np.arctan2(v/.26,u);sw=fbm(np.stack([np.cos(a+q*.22)*2+q*.18,np.sin(a+q*.22)*2,q*.55]).astype(F),5,.6);disk=sm(8.6,10,q)*np.exp(-np.maximum(q-10,0)/13)*(.95+.8*sw)*(1+.4*np.cos(a));col=mix(c('fff6ff'),mix(c('ff9cf4'),c('8a34f0'),sm(14,26,q)),sm(8.5,14,q));back=np.clip(disk*1.35,0,1)
    s.screen(col,back*(v>=0)+0*q);s.screen(c('ffd8ff'),1.1*np.exp(-((d-7.6)/.55)**2)+.45*np.exp(-((d-8.4)/1.6)**2));s.over(c('05010f'),1-sm(6.9,7.3,d));s.screen(col,back*(v<0))
    def f(k,n,lo,hi):
        def g():
            q=Sil(k);r=q.r
            for i in range(n):
                z,e,w=i/n*360+r.uniform(-6,6),r.uniform(lo,hi),r.uniform(.6,3);a=r.uniform(0,6.28);m=r.randint(4,6);q.poly(z,e,[(w*r.uniform(.5,1.1)*math.cos(a+j/m*6.283),w*r.uniform(.6,1.5)*math.sin(a+j/m*6.283)) for j in range(m)])
            return q
        return g
    s.land(once('o1',f(121,42,0,40)),c('38127a'),c('6a1ca8'),(-6,20));s.land(once('o2',f(122,26,-3,16)),c('1a0740'),c('48148c'),(-6,14))
    cr=np.abs(noise(s.D*3.1+fbm(s.D*7,4)[None]*.5+70));s.screen(c('f0a0ff'),np.clip(np.exp(-(cr/.006)**2)*.8+np.exp(-(cr/.035)**2)*.25,0,1)*sm(.0,.5,fbm(s.D*2.6+90,3)+.1)*sm(8,24,s.el));s.sea(c('16053a'),c('5a189c'),c('e88cff'),c('7a22b8'),h,37,1.0,c('08021a'))
def titan(s):
    h=(-60,30);s.grad((-90,c('2c0c1c')),(-3,c('ffa060')),(4,c('f8784c')),(14,c('b83c44')),(36,c('5c1c3c')),(90,c('281028')));x,y=s.D[0],s.D[1];s.glow((-90,6),c('ffd080'),26,.7);s.glow((90,6),c('ffd080'),20,.5)
    e=np.maximum(s.D[1],.05);px,pz=s.D[0]/e,s.D[2]/e;d=np.sqrt(px*px+pz*pz);a=np.arctan2(px,pz)+2.6/np.sqrt(d+.25);n=fbm(np.stack([np.cos(a)*1.7,np.sin(a)*1.7,d*.8]).astype(F),6,.56);n2=fbm(np.stack([np.cos(a+.16)*1.7,np.sin(a+.16)*1.7,d*.8]).astype(F),5,.56);l=np.clip((n-n2)*2+.45,0,1);s.over(mix(mix(c('341226'),c('a8343c'),sm(.1,.6,l)),c('ffb068'),sm(.62,1,l)),sm(-.25,.22,n)*sm(5,17,s.el)*.96);s.screen(c('ffdca0'),np.exp(-(d/.2)**2)*.95+np.exp(-(d/.6)**2)*.45);s.heaps('tower',(-90,10),c('3c1430'),c('9c3440'),c('ffb878'),c('ffd890'),40,.95,(c('f88a58'),8),-3,scale=.6)
    for z,k in((20,3),(140,8),(255,13)): s.bolt(z,24,-1,c('ffd0b0'),k)
    def a(): q=Sil(131);q.ridge(peaks(61,-4,12,3.4,1.9));return q
    s.land(once('n1',a),c('3a1428'),c('e8623e'),(-4,7),c('8c3038'),.6,-1,4);s.sea(c('46142a'),c('a83834'),c('ffb46c'),c('fa9458'),(-90,10),41,1.1,c('2a0c1c'))
def duel(s):
    su=(-90,5);s.grad((-90,c('5a4a9c')),(-3,c('ffc49c')),(4,c('ffa890')),(13,c('f07ca0')),(28,c('a45cb8')),(52,c('5a4cb4')),(90,c('2e2c80')));s.sun(su,4.6,c('fff2cc'),c('ffbf80'),1);s.stars(900,71,34,.6,.03);s.cirrus(c('ffb0b0'),.75,1.1,61,1.5,6,.02,8);s.heaps('low',su,c('6c4aa4'),c('d8709c'),c('ffe0b4'),c('fff0c0'),200,.95,(c('ffb498'),8),2)
    def a(): q=Sil(141);q.ridge(peaks(71,-3,9,2.6,1.4));return q
    def b(): q=Sil(142);q.ridge(hills(74,-4,5,3.4));[q.poly(z,.6,tower(1,w,n)) for z,w,n in((-60,1.2,5),(60,1.1,4),(130,1.2,5),(235,1,4))];return q
    s.land(once('u1',a),c('8450a4'),c('ff9c98'),(-3,8),c('d0709c'),.5,-1,3);s.land(once('u2',b),c('4c3288'),c('dc7494'),(-3,4));s.sea(c('6a48a0'),c('d4709a'),c('ffdcb0'),c('ffb898'),su,47,1.1)
SKIES=dict(hub=hub,bamboo=bamboo,ember=ember,storm=storm,moon=moon,celestial=celestial,frost=frost,abyss=abyss,dune=dune,fungal=fungal,iron=iron,blood=blood,prism=prism,grave=grave,astral=astral,void=void,titan=titan,duel=duel)
