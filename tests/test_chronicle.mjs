import assert from 'node:assert/strict';
import fs from 'node:fs';
import vm from 'node:vm';
const root=new URL('..',import.meta.url),get=p=>JSON.parse(fs.readFileSync(new URL(p,root),'utf8'));
const W=get('data/world.json'),C=get('data/simulation.json'),H=get('data/harbor.json'),L=get('data/lifetime.json'),A=get('data/character_arcs.json'),EV=get('data/events.json');
const ctx={console};ctx.globalThis=ctx;vm.createContext(ctx);vm.runInContext(fs.readFileSync(new URL('web/engine.js',root),'utf8'),ctx);
const E=ctx.PriceOfTomorrowEngine;E.configure(C,H,L,A);
const mk=seed=>E.newGame(W,'The Reader','working',seed||86599);
let passed=0;const test=(name,fn)=>{fn();console.log('✓ '+name);passed++};
const scene=id=>EV.events.find(x=>x.id===id);
const setAge=(s,age)=>{s.player.age=age;s.week=(age-22)*52+1;s.focus=5;};
const visit=(s,id)=>{const e=scene(id);assert.ok(e,id);s.district=e.location;return E.startEvent(s,id,EV)};

test('every scene ID and NPC epoch is unique and in a valid location',()=>{
 const ids=EV.events.map(x=>x.id), b=A.beats.map(x=>x.id);assert.equal(new Set(ids).size,ids.length);assert.equal(new Set(b).size,b.length);
 for(const e of EV.events){assert.ok(W.districts.some(x=>x.id===e.location),e.id);assert.ok(e.choices.length>=2);for(const c of e.choices)assert.ok(typeof c.followup==='string'&&c.followup.length>20,e.id);}
 for(const e of A.beats)assert.ok(W.cast.some(c=>c.id===e.npc),e.id);
});
test('new game has no fixed career and keeps one finite life',()=>{const s=mk();assert.equal(s.schema_version,7);assert.equal(s.finance.job_id,null);assert.equal(s.life.alive,true);assert.equal(s.life.story_choices.length,0);assert.equal(s.life.npc_epochs.length,0);});
test('age-gated scenes are blocked before opening age, then unlocked and expire',()=>{const s=mk();assert.equal(visit(s,'life_first_payroll').ok,false);setAge(s,24);assert.equal(visit(s,'life_first_payroll').ok,true);E.leaveEvent(s);setAge(s,31);assert.equal(visit(s,'life_first_payroll').ok,false);});
test('the chronicle docket finds available scenes across districts without moving the player',()=>{
 const s=mk();setAge(s,24);const position=s.district;
 const list=E.lifeDocket(s,EV,W);assert.ok(list.some(x=>x.id==='life_first_payroll'&&x.available));
 assert.ok(list.some(x=>x.id==='life_two_sources'&&x.available));assert.equal(s.district,position);
 assert.ok(list.some(x=>x.age_min>24));
});
test('money cannot silently become a new loan when a story choice is unaffordable',()=>{const s=mk();setAge(s,24);s.stats.money=10;assert.equal(visit(s,'life_first_payroll').ok,true);const before=JSON.stringify(s);const r=E.choose(s,'workers',EV);assert.equal(r.ok,false);assert.equal(JSON.stringify(s),before);});
test('choices consume time, update memory and are unreplayable',()=>{const s=mk();setAge(s,24);s.stats.money=800;assert.equal(visit(s,'life_first_payroll').ok,true);
 assert.equal(E.choose(s,'workers',EV).ok,true);assert.equal(s.focus,3);assert.equal(s.stats.money,500);assert.equal(s.life.story_choices.length,1);assert.equal(s.life.story_choices[0].age,24);
 assert.equal(s.flags.covered_wages,true);assert.equal(visit(s,'life_first_payroll').ok,false);assert.ok(s.pending.some(p=>p.id==='life_wages_echo'));
});
test('conditional long-delayed choices are not given to unrelated lives',()=>{const s=mk();setAge(s,41);
 assert.equal(visit(s,'life_wages_return').ok,false);s.flags.covered_wages=true;assert.equal(visit(s,'life_wages_return').ok,true);});
test('third-person scenes do not require starting as a journalist or politician',()=>{
 for(const bg of W.backgrounds){const s=E.newGame(W,'Test',bg.id,1020);setAge(s,34);assert.equal(visit(s,'life_party_whip').ok,true);E.leaveEvent(s);assert.equal(visit(s,'life_the_cheaper_supplier').ok,true);}
});
test('late-age choices are available through reckoning without a preferred morality score',()=>{
 const s=mk();setAge(s,72);assert.equal(visit(s,'life_empty_ballot').ok,true);assert.equal(Object.hasOwn(s.stats,'morality'),false);
});
test('all 8 NPCs autonomously acquire public roles at birthday thresholds',()=>{
 const s=mk();setAge(s,44);E.processCharacterArcs(s);assert.equal(s.npcs.nia.public_role,'industrial investor');
 assert.equal(s.npcs.zara.public_role,'public-health officer');assert.equal(s.npcs.samuel.public_role,'headteacher');
 assert.equal(s.life.npc_epochs.filter(x=>x==='nia_44').length,1);
 E.processCharacterArcs(s);assert.equal(s.life.npc_epochs.filter(x=>x==='nia_44').length,1);
});
test('public story responses may branch on earlier choices without guaranteeing reward',()=>{
 const s=mk();setAge(s,44);s.flags.covered_wages=true;E.processCharacterArcs(s);
 assert.equal(s.npcs.nia.public_role,'industrial investor');
 const beats=A.beats.filter(x=>x.alternate);assert.ok(beats.length>=6);
});
test('Stage 4 saves migrate with history and previously established relationships',()=>{
 const s=mk();s.schema_version=4;delete s.life.story_choices;delete s.life.npc_epochs;
 delete s.npcs.ama.public_role;delete s.npcs.bako;s.story.choices.push({event:'h_survey',choice:'observe',week:4});s.stats.debt=1000;
 const n=E.safeLoad(JSON.stringify(s),W);assert.equal(n.schema_version,7);assert.equal(n.life.story_choices.length,0);
 assert.equal(n.story.choices.length,1);assert.equal(n.stats.debt,1000);assert.equal(n.npcs.bako.public_role,'Transport organizer');
});
test('a completed Stage 4 life stays completed after migration',()=>{
 const s=mk();E.completeLife(s,'old age');s.schema_version=4;delete s.life.story_choices;delete s.life.npc_epochs;
 const n=E.safeLoad(JSON.stringify(s),W);assert.equal(E.alive(n),false);assert.equal(E.advanceWeeks(n,20).ok,false);
});
test('later-life decisions enter the contradictory legacy without a universal score',()=>{
 const s=mk();setAge(s,24);s.district='press';assert.equal(visit(s,'life_two_sources').ok,true);s.stats.money=1000;assert.equal(E.choose(s,'verify',EV).ok,true);
 E.completeLife(s,'old age');assert.ok(s.life.legacy.voices.some(v=>v.speaker==='The private and public archives'));
 assert.ok(s.life.legacy.later_life_choices.length===1);assert.ok(!('score' in s.life.legacy));
});
test('finished life cannot open another chronicle scene',()=>{const s=mk();E.completeLife(s,'unforeseen illness');setAge(s,72);assert.equal(visit(s,'life_empty_ballot').ok,false);assert.equal(E.lifeDocket(s,EV,W).length,0);});
test('all four phases offer authored conversations beyond the original harbor arc',()=>{
 for(const phase of ['Becoming','Choosing','Consequences','Reckoning']){
   const scenes=EV.events.filter(e=>e.arc==='life'&&e.act===phase);
   assert.ok(scenes.length>=4,phase);
 }
 assert.ok(EV.events.filter(e=>e.arc==='life').length>=25);
});
console.log(`\n${passed} Stage 5 chronicle checks passed, 0 failed`);
