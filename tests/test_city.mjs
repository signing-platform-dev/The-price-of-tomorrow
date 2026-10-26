import assert from 'node:assert/strict';
import fs from 'node:fs';
import vm from 'node:vm';
const ROOT=new URL('..',import.meta.url);
const read=p=>fs.readFileSync(new URL(p,ROOT),'utf8'),json=p=>JSON.parse(read(p));
const W=json('data/world.json'),C=json('data/simulation.json'),H=json('data/harbor.json'),L=json('data/lifetime.json'),A=json('data/character_arcs.json'),P=json('data/power.json'),CITY=json('data/city.json');
const ctx={console};ctx.globalThis=ctx;vm.createContext(ctx);vm.runInContext(read('web/engine.js'),ctx);
const E=ctx.PriceOfTomorrowEngine;E.configure(C,H,L,A,P,CITY);const fresh=()=>E.newGame(W,'A Citizen','working',25061991);
let count=0;function test(title,cb){cb();console.log('✓ '+title);count++;}
test('Original city config has connected travel network and 12 authored encounters',()=>{
 assert.equal(CITY.encounters.length,12);assert.equal(new Set(CITY.encounters.map(x=>x.id)).size,12);
 for(const d of W.districts)assert.equal(CITY.encounters.filter(x=>x.district===d.id).length,2);
 for(const e of CITY.encounters){assert.ok(e.body.length>=175,e.id);assert.equal(e.choices.length,3);for(const ch of e.choices){assert.ok(ch.aftermath.length>=60,e.id);assert.ok(ch.delay>=4);}}
});
test('Player begins with finite time and empty journey and street memory',()=>{
 const s=fresh();assert.equal(s.schema_version,8);assert.equal(s.city.journeys.length,0);assert.equal(s.city.seen.length,0);assert.equal(s.focus,5);
});
test('Route planning is side-effect-free and supports paths with different lengths',()=>{
 const s=fresh(),before=JSON.stringify(s);const market=E.routeOptions(s,'market',W),harbor=E.routeOptions(s,'harbor',W);
 assert.equal(market.legs,1);assert.equal(harbor.legs,2);assert.equal(harbor.walk.time,2);assert.equal(harbor.ride.time,1);assert.equal(JSON.stringify(s),before);
});
test('Walking consumes time and energy without imaginary fares',()=>{
 const s=fresh(),before=s.stats.money;const r=E.journey(s,'harbor',W,'walk');assert.equal(r.ok,true);assert.equal(s.focus,3);assert.equal(s.stats.energy,6);assert.equal(s.stats.money,before);assert.equal(s.city.journeys[0].mode,'walk');
});
test('Public transport preserves time but costs actual cash adjusted by price index',()=>{
 const s=fresh();s.economy.price_index=1.45;const before=s.stats.money;const r=E.journey(s,'harbor',W,'ride');assert.equal(r.ok,true);assert.equal(r.spent,1);assert.equal(r.fare,Math.round((18+28*2)*1.45));assert.equal(s.stats.money,before-r.fare);assert.equal(s.stats.energy,8);
});
test('Same-district travel is a no-op',()=>{const s=fresh();const before=JSON.stringify(s);assert.equal(E.journey(s,'home',W).ok,true);assert.equal(JSON.stringify(s),before);});
test('No invalid route, mode, fare shortfall or energy shortfall mutates state',()=>{
 const s=fresh();s.stats.money=0;s.stats.energy=0;
 for(const [target,mode] of [['elsewhere','walk'],['harbor','ride'],['harbor','walk'],['market','helicopter']]){const before=JSON.stringify(s);assert.equal(E.journey(s,target,W,mode).ok,false);assert.equal(JSON.stringify(s),before);}
});
test('Unresolved narrative blocks city travel without changing it',()=>{const s=fresh();s.active_event='some-event';const old=JSON.stringify(s);assert.equal(E.journey(s,'market',W).ok,false);assert.equal(JSON.stringify(s),old);});
test('Poor focus blocks travel rather than borrowing invisible time',()=>{const s=fresh();s.focus=1;const old=JSON.stringify(s);assert.equal(E.journey(s,'harbor',W,'walk').ok,false);assert.equal(JSON.stringify(s),old);assert.equal(E.journey(s,'harbor',W,'ride').ok,true);});
test('Each district exposes a conversation until its two unique scenes are finished',()=>{
 const s=fresh();const first=E.cityEncounter(s);assert.equal(first.id,'home_ward');assert.equal(E.cityChoice(s,first.id,'accompany').ok,true);assert.equal(E.cityEncounter(s)?.id,'home_wall');assert.equal(E.cityChoice(s,'home_wall','visit').ok,true);assert.equal(E.cityEncounter(s),null);
});
test('Conversation choices require cash explicitly with no auto-debt',()=>{
 const s=fresh();s.stats.money=5;const before=JSON.stringify(s);const r=E.cityChoice(s,'home_ward','pay');assert.equal(r.ok,false);assert.equal(JSON.stringify(s),before);
});
test('A street encounter costs time and records choice and delayed response',()=>{
 const s=fresh(),before=s.relations.mira;const r=E.cityChoice(s,'home_ward','pay');assert.equal(r.ok,true);assert.equal(s.focus,4);assert.equal(s.stats.money,640);assert.equal(s.relations.mira,before+2);assert.equal(s.city.pending.length,1);assert.equal(s.city.pending[0].week,5);
});
test('Delayed aftermath cannot arrive early or twice',()=>{
 const s=fresh();E.cityChoice(s,'home_ward','pay');const countBefore=s.log.length;s.week=4;E.processCity(s);assert.equal(s.city.replies.length,0);s.week=5;E.processCity(s);assert.equal(s.city.replies.length,1);assert.ok(s.log.length>countBefore);E.processCity(s);assert.equal(s.city.replies.length,1);
});
test('Choice outcomes do not guarantee virtue rewards or hand out morality points',()=>{
 const s=fresh();E.cityChoice(s,'home_ward','decline');assert.equal(s.stats.money,750);assert.ok(!('morality' in s.stats));assert.ok(!('virtue' in s));
});
test('No second reward for the same scene, even after a century',()=>{
 const s=fresh();E.cityChoice(s,'home_ward','accompany');s.week=5200;const old=JSON.stringify(s);assert.equal(E.cityChoice(s,'home_ward','accompany').ok,false);assert.equal(JSON.stringify(s),old);
});
test('Old schema-7 saves migrate without replaying historical consequences',()=>{
 const s=fresh();s.schema_version=7;delete s.city;s.stats.money=435;s.story.choices.push({id:'past',week:1});const n=E.safeLoad(JSON.stringify(s),W);assert.equal(n.schema_version,8);assert.equal(n.stats.money,435);assert.equal(n.story.choices.length,1);assert.equal(n.city.seen.length,0);
});
test('New schema-8 save resumes exact city states and pending obligations',()=>{
 const s=fresh();E.cityChoice(s,'home_ward','accompany');E.journey(s,'market',W);const restored=E.safeLoad(JSON.stringify(s),W);assert.equal(JSON.stringify(s),JSON.stringify(restored));
});
test('Mortality freezes travel and conversation; street decisions remain part of legacy',()=>{
 const s=fresh();E.cityChoice(s,'home_ward','accompany');E.completeLife(s,'old age');const before=JSON.stringify(s);assert.equal(E.journey(s,'market',W).ok,false);assert.equal(E.cityChoice(s,'home_wall','visit').ok,false);assert.equal(JSON.stringify(s),before);assert.ok(s.life.legacy.voices.some(v=>v.speaker==='The district conversations'));
});
test('Offline release includes five original panoramas and no required remote image CDN',()=>{
 const html=read('Playable_Preview.html');assert.ok(html.includes('PUBLIC ASSEMBLY'));assert.ok(html.includes('KORO STORES'));assert.ok(html.includes('One document, three stories'));assert.ok(html.includes('data-travel-mode'));assert.ok(!html.includes('https://fonts.googleapis.com'));assert.ok(!html.includes('<img src="https://'));
});
console.log(`\n${count} Stage 5D city checks passed, 0 failed`);
