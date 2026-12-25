const key='tn:'+self.registration.scope+':2'
self.oninstall=e=>e.waitUntil(caches.open(key).then(c=>c.addAll(['./','./index.html','./manifest.webmanifest','./192.png','./512.png'])))
self.onfetch=e=>{
 const u=new URL(e.request.url)
 if(!u.href.startsWith(self.registration.scope)||e.request.method!=='GET')return
 u.search=''
 e.respondWith(fetch(e.request).catch(()=>caches.open(key).then(c=>c.match(u.href))))
}
