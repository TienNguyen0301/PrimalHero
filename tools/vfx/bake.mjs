import fs from 'fs'; import {defaultState,stateOf,span,rd} from './lib.mjs'
// ten: [id, mau, [dau, cuoi], so khung, khoang cach may]
const L={slam:[4918,0,[.19,.97],25,15],meteor:[4911,0,[.43,.98],25,13],spikes:[552,0,[.095,.78],25,15],bomb:[381,0,[.04,.98],25,15],react:[4895,0,[.10,.98],25,15],ice:[4896,0,[.08,.98],25,13],
 toxic:[4891,['#2f6b1c','#8fd63a','#e9ff9a'],[.05,.92],16,10],dust:[4891,['#8a6a48','#d9b98a','#fff0cf'],[.05,.92],16,10],hit:[306,0,[.02,.95],16,11],boulder:[28,0,[0,.98],25,15],lava:[430,0,[.08,.98],16,11],icehit:[328,0,[.02,.95],16,11],
 thunder:[506,['#5a2aa0','#ffd93a','#fffbe0'],[.02,.95],16,15],rune:[579,['#14524c','#49d6c2','#e0fff8'],[0,1],16,13],
 // bộ kỹ năng mới (25/12/2026): [.., .., .., .., .., xoay máy quanh trục đứng (độ), lặp]. rift* là vết nứt chạy theo 5 hướng, hướng trái lấy ảnh lật
 quills:[4921,['#8a4a1c','#f0b04a','#fff3d0'],[.06,.93],30,15],orbit:[4912,0,[.16,.97],30,19],nails:[4917,['#1c6e66','#ffd35a','#fff8d8'],[.03,.97],30,15],briar:[4867,['#3f6b1e','#9ed64a','#f6e7b0'],[.02,.86],25,15],
 claws:[2191,['#b8431c','#ffb648','#fff3d0'],[.06,.92],20,15],bone:[773,['#1c6e66','#e8d6ac','#fffbe8'],[0,1],16,13,0,1],
 rift_e:[4909,0,[.06,.95],20,14,0],rift_se:[4909,0,[.06,.95],20,14,45],rift_s:[4909,0,[.06,.95],20,14,90],rift_ne:[4909,0,[.06,.95],20,14,-45],rift_n:[4909,0,[.06,.95],20,14,-90]}
const Z=640; const r=rd(); const M={}
for(const n of process.argv.slice(2)){const [id,col,[a,b],N,dist,yaw=0,lp=n==='rune']=L[n]; const s=stateOf({...defaultState(id)},{style:'toon',mood:'none',viewMode:'normal',shot:'fixed',repeat:!!lp,...(col?{colors:col}:{})}); const D=span(s)
 const f=await r.render({settings:s,times:Array.from({length:N},(_,i)=>D*(a+(b-a)*i/(lp?N:N-1))),width:Z,height:Z,transparent:true,cam:{pitch:50,dist,aim:.4,yaw}})
 fs.writeFileSync(`bake/${n}.raw`,Buffer.concat(f.map(x=>Buffer.from(x.data.buffer,x.data.byteOffset,x.data.byteLength)))); fs.writeFileSync(`bake/${n}.json`,JSON.stringify({id,name:s.short,n:N,z:Z,dist,fov:34,aim:.4,pitch:50,floor:s.height||0,unit:(s.scale||1)*(s.size||1),sec:D*(b-a)}))}
await r.close(); process.exit(0)
