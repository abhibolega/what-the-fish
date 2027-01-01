# the live game -> a page that can be filmed (no login, no network)
import sys,os
s=open(sys.argv[1]).read()
t=s.replace('<script>\n{\n','<script>\n',1);j=t.rindex('}\n</script>');t=t[:j]+t[j+1:]
t=t.replace('<script>/* NET','<script>if(!window.GDT&&!localStorage.getItem("wtf-guide"))localStorage.setItem("wtf-guide","1")</script><script>/* NET',1)
t=t.replace('<script>/* NET','<script>window.WTF_DB={url:"http://localhost:8130",key:"k"};window.POND_RELAYS=["ws://localhost:8891","ws://localhost:8892"]</script><script>/* NET',1)
os.makedirs('/home/claude/tst',exist_ok=True);open('/home/claude/tst/pond.html','w').write(t);print('page ready',len(t))
