const key='tn:'+self.registration.scope+':7'
self.oninstall=e=>e.waitUntil(caches.open(key).then(c=>c.addAll(['./','./index.html','./manifest.webmanifest','./192.png','./512.png'])))
self.onfetch=e=>{
 const u=new URL(e.request.url)
 if(!u.href.startsWith(self.registration.scope)||e.request.method!=='GET')return
 u.search=''
 e.respondWith(fetch(e.request).catch(()=>caches.open(key).then(c=>c.match(u.href))))
}
self.onactivate=e=>e.waitUntil((async()=>{
 const prefix='tn:'+self.registration.scope+':'
 for(const k of await caches.keys())if(k.startsWith(prefix)&&k!==key)await caches.delete(k)
 await self.clients.claim()
})())
