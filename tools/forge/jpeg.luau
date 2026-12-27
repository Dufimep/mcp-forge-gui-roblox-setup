-- baseline JPEG (4:4:4, 4:2:0) -> RGBA pixels
local ZZ={0,1,8,16,9,2,3,10,17,24,32,25,18,11,4,5,12,19,26,33,40,48,41,34,27,20,13,6,7,14,21,28,35,42,49,56,57,50,43,36,29,22,15,23,30,37,44,51,58,59,52,45,38,31,39,46,53,60,61,54,47,55,62,63}
local C1,C2,C3,C5,C6,C7=.98078528,.92387953,.83146961,.55557023,.38268343,.19509032 local R=.70710678
local function jpeg(b,pause)
	local u8,u16=buffer.readu8,function(p) return buffer.readu8(b,p)*256+buffer.readu8(b,p+1) end
	local p,qt,ht,comps,W,H,scan=2,{},{},{},0,0,nil
	while true do
		assert(u8(b,p)==255,"marker") local m,len=u8(b,p+1),u16(p+2) local q=p+4
		if m==0xDB then local e=p+2+len while q<e do local t=u8(b,q)%16 q+=1 local a={} for i=1,64 do a[ZZ[i]+1]=u8(b,q) q+=1 end qt[t]=a end
		elseif m==0xC0 then H,W=u16(q+1),u16(q+3) for i=1,u8(b,q+5) do local o=q+6+(i-1)*3 comps[i]={id=u8(b,o),h=u8(b,o+1)//16,v=u8(b,o+1)%16,q=u8(b,o+2),dc=0} end
		elseif m==0xC4 then local e=p+2+len while q<e do local id=u8(b,q) q+=1 local n={} for i=1,16 do n[i]=u8(b,q) q+=1 end
			local look,long=table.create(1024,0),{} local code=0 for l=1,16 do for _=1,n[l] do local s=u8(b,q) q+=1 if l<=10 then local a=code*2^(10-l) for k=a,a+2^(10-l)-1 do look[k+1]=l*256+s end else long[l*65536+code]=s end code+=1 end code*=2 end ht[id]={look,long} end
		elseif m==0xDA then for i=1,u8(b,q) do for _,c in comps do if c.id==u8(b,q+i*2-1) then c.d=ht[u8(b,q+i*2)//16] c.a=ht[16+u8(b,q+i*2)%16] end end end scan=p+2+len break
		else assert(m~=0xC2,"progressive") end
		p+=2+len
	end
	local acc,n,at=0,0,scan
	local function fill() while n<=16 do local v=u8(b,at) at+=1 if v==255 then if u8(b,at)==0 then at+=1 else at-=1 v=0 end end acc=acc*256+v n+=8 end end
	local function sym(t) if n<16 then fill() end local k=acc//2^(n-10) local e=t[1][k+1] if e>0 then local l=e//256 n-=l acc%=2^n return e%256 end
		for l=11,16 do local c=acc//2^(n-l) local s=t[2][l*65536+c] if s then n-=l acc%=2^n return s end end error("code") end
	local function bits(k) if k==0 then return 0 end if n<k then fill() end n-=k local v=acc//2^n acc%=2^n return v<2^(k-1) and v-2^k+1 or v end
	local hm,vm=1,1 for _,c in comps do hm=math.max(hm,c.h) vm=math.max(vm,c.v) end
	local mw,mh=math.ceil(W/(8*hm)),math.ceil(H/(8*vm))
	for _,c in comps do c.w=mw*c.h*8 c.px=buffer.create(c.w*mh*c.v*8) c.tq=qt[c.q] end
	local z=table.create(64,0) local t=table.create(64,0)
	local function block(c,bx,by)
		table.clear(z) for i=1,64 do z[i]=0 end local Q=c.tq local s=sym(c.d) c.dc+=bits(s) z[1]=c.dc*Q[1] local k,last=1,0
		while k<64 do local rs=sym(c.a) local r,s=rs//16,rs%16 if s==0 then if r<15 then break end k+=16 else k+=r local i=ZZ[k+1]+1 z[i]=bits(s)*Q[i] last=k k+=1 end end
		local px,w=c.px,c.w local o=by*8*w+bx*8
		if last==0 then local v=math.clamp(z[1]/8+128.5,0,255)//1 for y=0,7 do buffer.fill(px,o+y*w,v,8) end return end
		for y=0,1 do for i=1,8 do
			local a,g if y==0 then a=(i-1)*8+1 g=1 else a=i g=8 end
			local src,dst=y==0 and z or t,t
			local x0,x1,x2,x3,x4,x5,x6,x7=src[a],src[a+g],src[a+2*g],src[a+3*g],src[a+4*g],src[a+5*g],src[a+6*g],src[a+7*g]
			local e0,e1=(x0+x4)*R,(x0-x4)*R local e2,e3=x2*C2+x6*C6,x2*C6-x6*C2 local A,B,C,D=e0+e2,e1+e3,e1-e3,e0-e2
			local o0,o1,o2,o3=x1*C1+x3*C3+x5*C5+x7*C7,x1*C3-x3*C7-x5*C1-x7*C5,x1*C5-x3*C1+x5*C7+x7*C3,x1*C7-x3*C5+x5*C3-x7*C1
			if y==0 then dst[a],dst[a+1],dst[a+2],dst[a+3],dst[a+4],dst[a+5],dst[a+6],dst[a+7]=A+o0,B+o1,C+o2,D+o3,D-o3,C-o2,B-o1,A-o0
			else local q=o+i-1 local function put(r,v) v=v*.25+128.5 buffer.writeu8(px,q+r*w,v<0 and 0 or v>255 and 255 or v//1) end put(0,A+o0) put(1,B+o1) put(2,C+o2) put(3,D+o3) put(4,D-o3) put(5,C-o2) put(6,B-o1) put(7,A-o0) end
		end end
	end
	for my=0,mh-1 do for mx=0,mw-1 do for _,c in comps do for v=0,c.v-1 do for h=0,c.h-1 do block(c,mx*c.h+h,my*c.v+v) end end end end if pause and my%4==3 then pause() end end
	local out=buffer.create(W*H*4) local Y,U,V=comps[1],comps[2],comps[3] local sx,sy=hm//U.h,vm//U.v
	for y=0,H-1 do local a,o=y*Y.w,y*W*4 local u=(y//sy)*U.w for x=0,W-1 do local l,cb,cr=buffer.readu8(Y.px,a+x),buffer.readu8(U.px,u+x//sx)-128,buffer.readu8(V.px,u+x//sx)-128
		local r,g,b_=l+1.402*cr,l-.344136*cb-.714136*cr,l+1.772*cb r=r<0 and 0 or r>255 and 255 or (r+.5)//1 g=g<0 and 0 or g>255 and 255 or (g+.5)//1 b_=b_<0 and 0 or b_>255 and 255 or (b_+.5)//1
		buffer.writeu32(out,o+x*4,r+g*256+b_*65536+4278190080) end if pause and y%64==63 then pause() end end
	return out,W,H
end
