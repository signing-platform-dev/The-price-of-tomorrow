import assert from 'node:assert/strict';
import fs from 'node:fs';
import vm from 'node:vm';
const root=new URL('..',import.meta.url);
const load=p=>JSON.parse(fs.readFileSync(new URL(p,root),'utf8'));
const WORLD=load('data/world.json'), EVENTS=load('data/events.json'), SIM=load('data/simulation.json'), HARBOR=load('data/harbor.json');
const ctx={console};ctx.globalThis=ctx;vm.createContext(ctx);vm.runInContext(fs.readFileSync(new URL('web/engine.js',root),'utf8'),ctx);
const E=ctx.PriceOfTomorrowEngine; E.configure(SIM,HARBOR);
const mk=(seed=17383)=>E.newGame(WORLD,'Ade','working',seed);
const skip=(s,n)=>{for(let i=0;i<n;i++)assert.equal(E.endWeek(s).ok,true)};
const scenario=(s,w,place,event,choice)=>{while(s.week<w)E.endWeek(s);E.travel(s,place,WORLD);assert.equal(E.startEvent(s,event,EVENTS).ok,true,`event ${event} unavailable`);const r=E.choose(s,choice,EVENTS);assert.equal(r.ok,true,r.error);return r;};
const setWeek=(s,w)=>{s.week=w;s.player.age=22+Math.floor((w-1)/52);s.focus=5;};
let passed=0;
function test(name,fn){fn();console.log('✓',name);passed++;}
test('Harbor canon has distinct IDs, valid locations, conditional variants and four nonidentical conclusions',()=>{
 assert.equal(HARBOR.chapters.length,5);assert.equal(Object.keys(HARBOR.outcomes).length,4);
 const all=EVENTS.events;assert.equal(new Set(all.map(e=>e.id)).size,all.length);
 assert.ok(all.filter(e=>e.arc==='harbor').length>=25);
 assert.ok(all.some(e=>e.when_any));assert.ok(all.some(e=>e.when));
 for(const e of all){assert.ok(WORLD.districts.some(d=>d.id===e.location));assert.ok(e.min_week<=e.max_week);assert.ok(e.choices.length>=2);for(const c of e.choices){assert.equal(typeof c.followup,'string');assert.ok(c.followup.length>40);}}
});
test('Story starts in week three and chapters progress by week, not by arbitrary occupation locks',()=>{
 let s=mk();assert.equal(E.storyProgress(s).chapter,null);skip(s,2);assert.equal(E.storyProgress(s).chapter.title,'The Land');setWeek(s,25);assert.equal(E.storyProgress(s).chapter.title,'The Bargain');setWeek(s,56);assert.equal(E.storyProgress(s).chapter.title,'The Record');setWeek(s,77);assert.equal(E.storyProgress(s).chapter.title,'What Remains');
});
test('Public records are accessible; nonpublic contracts and private evidence require choices',()=>{
 let s=mk();setWeek(s,45);
 assert.ok(E.storyDocuments(s).some(x=>x.id==='public_map'));
 assert.ok(!E.storyDocuments(s).some(x=>x.id==='redacted_copy'));
 assert.ok(!E.storyDocuments(s).some(x=>x.id==='dual_ledger'));
 s.flags.harbor_contract_copy=true;s.flags.harbor_reconciled_ledger=true;
 assert.ok(E.storyDocuments(s).some(x=>x.id==='redacted_copy'));
 assert.ok(E.storyDocuments(s).some(x=>x.id==='dual_ledger'));
});
test('A story choice consumes available weekly time and applies civic effects immediately',()=>{
 let s=mk();setWeek(s,5);E.travel(s,'harbor',WORLD);
 E.startEvent(s,'h_survey',EVENTS);const prior=s.economy.corridor_integrity;
 assert.equal(E.choose(s,'copies',EVENTS).ok,true);
 assert.equal(s.focus,3);assert.equal(s.economy.corridor_integrity,prior+3);
 assert.equal(s.relations.ama,2);assert.equal(s.story.choices[0].choice,'copies');
 assert.equal(E.startEvent(s,'h_survey',EVENTS).ok,false);
});
test('No time prevents an expensive choice without mutating economy or story history',()=>{
 let s=mk();setWeek(s,5);E.travel(s,'harbor',WORLD);E.startEvent(s,'h_survey',EVENTS);
 s.focus=1;const old=JSON.stringify(s);let r=E.choose(s,'copies',EVENTS);
 assert.equal(r.ok,false);assert.match(r.error,/time/i);assert.equal(JSON.stringify(s),old);
 assert.equal(E.choose(s,'assist',EVENTS).ok,true);assert.equal(s.focus,0);
});
test('An event can be left unresolved with zero time and resumed next week',()=>{
 let s=mk();setWeek(s,5);E.travel(s,'harbor',WORLD);E.startEvent(s,'h_survey',EVENTS);s.focus=0;
 assert.equal(E.choose(s,'copies',EVENTS).ok,false);assert.equal(E.endWeek(s).ok,false);
 assert.equal(E.leaveEvent(s).ok,true);assert.equal(E.endWeek(s).ok,true);
 assert.equal(E.startEvent(s,'h_survey',EVENTS).ok,true);
 assert.equal(s.seen_events.includes('h_survey'),false);
 assert.equal(E.choose(s,'copies',EVENTS).ok,true);
});
test('Insufficient funds block discretionary relief without trapping a conversation',()=>{
 let s=mk();setWeek(s,11);s.stats.money=0;E.travel(s,'civic',WORLD);E.startEvent(s,'h_compensation',EVENTS);
 assert.equal(E.choose(s,'appeal',EVENTS).ok,false);assert.equal(E.choose(s,'refuse',EVENTS).ok,true);
});
test('Witness branch appears only if survey work was performed and expires after its window',()=>{
 let s=mk();setWeek(s,45);E.travel(s,'harbor',WORLD);
 assert.ok(!E.availableEvents(s,EVENTS).some(e=>e.id==='h_harbor_return'));
 s.flags.harbor_survey_evidence=true;
 assert.ok(E.availableEvents(s,EVENTS).some(e=>e.id==='h_harbor_return'));
 setWeek(s,67);assert.ok(!E.availableEvents(s,EVENTS).some(e=>e.id==='h_harbor_return'));
});
test('Fast publication triggers a source safety storyline without giving the player access to all branches',()=>{
 let s=mk();setWeek(s,26);E.travel(s,'press',WORLD);
 assert.ok(!E.availableEvents(s,EVENTS).some(e=>e.id==='h_lost_source'));
 s.flags.harbor_fast_story=true;
 assert.ok(E.availableEvents(s,EVENTS).some(e=>e.id==='h_lost_source'));
});
test('NPC reactions change only related characters, and cannot overwrite a player morality bar',()=>{
 let s=mk();setWeek(s,3);E.travel(s,'civic',WORLD);E.startEvent(s,'h_first_stones',EVENTS);
 E.choose(s,'name',EVENTS);assert.equal(s.relations.daniel,-1);assert.equal(s.relations.mira,2);
 assert.ok(s.npcs.daniel.memories.some(m=>m.approach==='harbor_story'));
 assert.equal(Object.hasOwn(s.stats,'morality'),false);
});
test('The political story progresses and resolves even when the player never engages',()=>{
 let s=mk(1403);skip(s,76);assert.equal(s.week,77);
 assert.ok(HARBOR.outcomes[s.story.outcome]);assert.equal(s.flags.harbor_resolved,true);
 assert.equal(s.story.choices.length,0);
 assert.ok(s.news.some(n=>n.text.includes(HARBOR.outcomes[s.story.outcome].title)));
});
test('Four fundamentally different institutional outcomes are reachable with distinct plausible conditions',()=>{
 const worlds=[
  {e:{corridor_integrity:80,civic_pressure:25,public_confidence:45},f:{harbor_final_coalition:true},out:'audited_continuation'},
  {e:{corridor_integrity:38,civic_pressure:80,public_confidence:30},f:{harbor_hearing_suspend:true},out:'suspension'},
  {e:{corridor_integrity:35,civic_pressure:30,public_confidence:75},f:{harbor_hearing_finish:true},out:'rapid_completion'},
  {e:{corridor_integrity:45,civic_pressure:42,public_confidence:48},f:{},out:'fractured_compromise'}
 ];
 for(const v of worlds){const s=mk();setWeek(s,77);Object.assign(s.economy,v.e);Object.assign(s.flags,v.f);E.processHarbor(s);assert.equal(s.story.outcome,v.out);}
});
test('A resolution is applied once, even after further years of business, NPCs and inflation',()=>{
 let s=mk();skip(s,76);let history=s.log.filter(x=>x.kind==='consequence'&&x.text===HARBOR.outcomes[s.story.outcome].aftermath).length;
 assert.equal(history,1);skip(s,10);history=s.log.filter(x=>x.kind==='consequence'&&x.text===HARBOR.outcomes[s.story.outcome].aftermath).length;assert.equal(history,1);
});
test('Aftermath scenes unlock only after a resolution',()=>{
 let s=mk();setWeek(s,80);E.travel(s,'home',WORLD);
 assert.equal(E.availableEvents(s,EVENTS).some(e=>e.id==='h_after_vote'),false);
 s.flags.harbor_resolved=true;s.story.outcome='suspension';
 assert.equal(E.availableEvents(s,EVENTS).some(e=>e.id==='h_after_vote'),true);
});
test('Stage 2 saves migrate without losing finances, NPC histories, or legacy story flags',()=>{
 let s=mk();s.schema_version=2;delete s.story;s.week=33;s.finance.businesses=['resale_kiosk'];s.flags.harbor_fast_story=true;
 s.npcs.ama.memories.push({week:30,approach:'listen',text:'Old memory'});
 const restored=E.safeLoad(JSON.stringify(s),WORLD);
 assert.equal(restored.schema_version,6);assert.equal(restored.week,33);assert.equal(restored.story.outcome,null);
 assert.equal(restored.finance.businesses[0],'resale_kiosk');assert.equal(restored.npcs.ama.memories[0].text,'Old memory');
 assert.equal(restored.flags.harbor_fast_story,true);
});
test('Save/resume while an important decision is open preserves requirements and history',()=>{
 let s=mk();setWeek(s,5);E.travel(s,'harbor',WORLD);E.startEvent(s,'h_survey',EVENTS);
 s=E.safeLoad(JSON.stringify(s),WORLD);assert.equal(s.active_event,'h_survey');
 E.choose(s,'copies',EVENTS);s=E.safeLoad(JSON.stringify(s),WORLD);
 assert.equal(s.story.choices.length,1);assert.equal(s.focus,3);
});
test('Identical seeded activity yields identical autonomous political futures, even when player is absent',()=>{
 const a=mk(5123),b=mk(5123);skip(a,105);skip(b,105);
 assert.equal(JSON.stringify(a),JSON.stringify(b));
});
console.log(`\n${passed} harbor narrative checks passed, 0 failed`);
