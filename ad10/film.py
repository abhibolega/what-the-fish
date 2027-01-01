from playwright.sync_api import sync_playwright
import sys,base64,subprocess,io,math,time
from PIL import Image,ImageDraw
sheet=sys.argv[1]=='sheet';pick=sys.argv[2].split(',') if len(sys.argv)>2 and sys.argv[2] else None;per=int(sys.argv[3]) if len(sys.argv)>3 else 6
html=open('/home/claude/tst/pond.html').read();k='return{IC,open:open2,frame,icon,';assert html.count(k)==1;html=html.replace(k,'return{IC,inside,otter,walker,counter,open:open2,frame,icon,')
f=base64.b64encode(open('/home/claude/promo/node_modules/@fontsource/baloo-2/files/baloo-2-latin-800-normal.woff2','rb').read()).decode();ro=base64.b64encode(open('/home/claude/art/logo.svg','rb').read().replace(b'<svg ',b'<svg width="2052" height="888" ',1)).decode()
with sync_playwright() as p:
    b=p.chromium.launch(executable_path='/usr/bin/google-chrome',args=['--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist','--disable-background-networking']);im=[]
    def page():
        g=b.new_page(viewport={'width':390,'height':842});g.on('pageerror',lambda e:print('ERR',e.message,(e.stack or '')[:300]));g.on('console',lambda m:print('LOG',m.text[:200]) if m.type=='error' and 'ERR_FAILED' not in m.text else 0)
        g.route('**/*',lambda r:r.fulfill(body=html,content_type='text/html') if r.request.url.endswith('/film.html') else r.abort())
        g.add_init_script("window.requestAnimationFrame=()=>0;Object.defineProperty(window,'WebSocket',{value:class{constructor(){}close(){}send(){}addEventListener(){}}})")
        g.goto('http://localhost:9/film.html');g.add_script_tag(content=open('phone.bundle.js').read());g.add_script_tag(content='(()=>{'+open('ad.js').read()+'\n})()')
        g.evaluate("async([f,l])=>{const x=new FontFace('Baloo 2','url(data:font/woff2;base64,'+f+')',{weight:'800'});await x.load();document.fonts.add(x);LOGO.src='data:image/svg+xml;base64,'+l;await LOGO.decode()}",[f,ro]);return g
    g=page();meta=g.evaluate('META');g.close()
    for k,d in meta:
        if pick and k not in pick:continue
        g=page();g.evaluate("n=>openScene(n)",k);n=round(d*30);t0=time.time()
        if sheet:
            want={round((j+.5)*n/per) for j in range(per)}
            for i in range(n):
                q=i in want
                # skip the drawing of frames nobody will look at
                r=g.evaluate("([n,i,q])=>frame(n,i,q)",[k,i,.85 if q else 0]) if q else g.evaluate("([n,i])=>{const S=window.__sim;return sim(n,i)}",[k,i])
                if q:m=Image.open(io.BytesIO(base64.b64decode(r.split(',')[1]))).resize((270,480),Image.LANCZOS);ImageDraw.Draw(m).text((6,4),f'{k} {i/30:.2f}',fill='red');im.append(m)
        else:
            t=f'tmp_{k}.mp4';x=subprocess.Popen(['ffmpeg','-y','-v','error','-f','image2pipe','-c:v','mjpeg','-framerate','30','-i','-','-vf','scale=out_color_matrix=bt709:out_range=tv,format=yuv420p','-c:v','libx264','-crf','16','-preset','fast','-profile:v','high','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-g','30',t],stdin=subprocess.PIPE)
            for i in range(n):x.stdin.write(base64.b64decode(g.evaluate("([n,i,q])=>frame(n,i,q)",[k,i,.95]).split(',')[1]))
            x.stdin.close();assert x.wait()==0;subprocess.run(['mv',t,f's_{k}.mp4'])
        print(k,'ok',round(time.time()-t0,1),flush=True);g.close()
    if sheet:
        w=10;s=Image.new('RGB',(270*w,480*math.ceil(len(im)/w)));[s.paste(m,(270*(i%w),480*(i//w))) for i,m in enumerate(im)];s.save('sheet.png')
