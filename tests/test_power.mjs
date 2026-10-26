import assert from 'node:assert/strict';
import fs from 'node:fs';
import vm from 'node:vm';
const ROOT=new URL('..',import.meta.url), read=p=>fs.readFileSync(new URL(p,ROOT),'utf8'), json=p=>JSON.parse(read(p));
const W=json('data/world.json'), C=json('data/simulation.json'), H=json('data/harbor.json'),L=json('data/lifetime.json'),A=json('data/character_arcs.json'),P=json('data/power.json'),EV=json('data/events.json');
const context={console};context.globalThis=context;vm.createContext(context);vm.runInContext(read('web/engine.js'),context);
const E=context.PriceOfTomorrowEngine;E.configure(C,H,L,A,P);
const mk=(seed=916522)=>E.newGame(W,'A Witness','working',seed),person=id=>P.people.find(x=>x.id===id);
let passed=0;function test(name,fn){fn();console.log('✓ '+name);passed++;}
const visit=(s,id)=>{s.district=s.npcs[id].district;};

test('Stage 5C character set is complete and linked to cast and public agendas',()=>{
 assert.equal(P.people.length,9);const ids=new Set(W.cast.map(x=>x.id));for(const p of P.people){assert.ok(ids.has(p.id));assert.ok(p.position.length>70);assert.ok(p.pledge>0);}
 assert.ok(P.links.length>=8);assert.ok(P.independent_turns.length>=8);
});
test('new life has open careers and distinct social commitments ledger, not a morality score',()=>{
 const s=mk();assert.equal(s.schema_version,8);assert.equal(s.finance.job_id,null);assert.equal(s.power.obligations.length,0);assert.ok(!Object.hasOwn(s,'morality'));
});
test('cannot negotiate remotely or when out of weekly time',()=>{
 const s=mk();const before=JSON.stringify(s);assert.equal(E.powerAction(s,'ama','pledge').ok,false);assert.equal(JSON.stringify(s),before);
 visit(s,'ama');s.focus=0;assert.equal(E.powerAction(s,'ama','pledge').ok,false);
});
test('pledge provides social approval now, an actual payable deadline later',()=>{
 const s=mk();visit(s,'samuel');const rel=s.relations.samuel,focus=s.focus,money=s.stats.money;
 const result=E.powerAction(s,'samuel','pledge');assert.equal(result.ok,true);const obligation=s.power.obligations[0];
 assert.equal(obligation.due,9);assert.ok(obligation.amount>=person('samuel').pledge);assert.equal(s.stats.money,money);assert.equal(s.focus,focus-1);assert.equal(s.relations.samuel,rel+2);
 assert.equal(E.powerAction(s,'samuel','pledge').ok,false);
});
test('fulfilling a promise needs real cash AND time, makes no automatic wealth reward',()=>{
 const s=mk();visit(s,'nia');E.powerAction(s,'nia','pledge');const amount=s.power.obligations[0].amount;s.stats.money=amount-1;
 const before=JSON.stringify(s);assert.equal(E.powerAction(s,'nia','fulfill').ok,false);assert.equal(JSON.stringify(s),before);
 s.stats.money=amount+100;const old=s.focus;assert.equal(E.powerAction(s,'nia','fulfill').ok,true);assert.equal(s.power.obligations[0].status,'kept');assert.equal(s.stats.money,100);assert.equal(s.focus,old-2);
});
test('renegotiation buys exactly one postponement and costs relationship and time',()=>{
 const s=mk();visit(s,'ama');E.powerAction(s,'ama','pledge');const due=s.power.obligations[0].due;s.focus=5;const r=s.relations.ama;
 assert.equal(E.powerAction(s,'ama','renegotiate').ok,true);assert.equal(s.power.obligations[0].due,due+6);assert.equal(s.relations.ama,r-1);
 assert.equal(E.powerAction(s,'ama','renegotiate').ok,false);
});
test('missed due dates change relationships once, never silently add a loan',()=>{
 const s=mk();visit(s,'daniel');E.powerAction(s,'daniel','pledge');const amount=s.stats.money;
 s.week=s.power.obligations[0].due+1;E.processPower(s);const relation=s.relations.daniel;
 assert.equal(s.power.obligations[0].status,'broken');assert.equal(s.stats.money,amount);assert.ok(s.flags.power_breach_any);
 E.processPower(s);assert.equal(s.relations.daniel,relation);
});
test('requesting patronage requires prior relationship and creates reciprocal debt only when granted',()=>{
 const s=mk(1583);visit(s,'mira');assert.equal(E.powerAction(s,'mira','ask').ok,false);s.stats.network=3;s.relations.mira=8;
 let granted=false;for(let i=0;i<30;i++){const x=mk(i+9);visit(x,'mira');x.stats.network=3;x.relations.mira=8;
 const r=E.powerAction(x,'mira','ask');assert.equal(r.ok,true);if(r.result==='granted'){granted=true;assert.equal(x.power.obligations[0].kind,'favor');assert.equal(x.power.obligations[0].due,11);assert.ok(x.flags.power_favor_mira);break;}}
 assert.ok(granted);
});
test('repaying a favor is not the same as paying a pledge and consumes cash',()=>{
 const s=mk(9);visit(s,'ama');s.stats.network=6;s.relations.ama=15;
 let r=E.powerAction(s,'ama','ask');if(r.result!=='granted'){s.seed=3;s.focus=5;s.power.contacts={};r=E.powerAction(s,'ama','ask');}
 assert.equal(r.result,'granted');const o=s.power.obligations[0];s.stats.money=o.amount+30;assert.equal(E.powerAction(s,'ama','fulfill').ok,false);
 assert.equal(E.powerAction(s,'ama','settle').ok,true);assert.equal(o.status,'settled');assert.equal(s.stats.money,30);
});
test('public questioning requires a checked lead and never proves a crime',()=>{
 const s=mk();visit(s,'daniel');assert.equal(E.powerAction(s,'daniel','question').ok,false);s.street.press.verified=1;
 const r=E.powerAction(s,'daniel','question');assert.equal(r.ok,true);assert.ok(r.text.includes('not a judicial finding'));assert.equal(s.flags.power_questioned_daniel,true);
});
test('independent NPC public turns alter alliances even if player does nothing',()=>{
 const s=mk();const original=E.powerNetwork(s).find(x=>x.a==='nia'&&x.b==='bako').current;
 s.week=13;E.processPower(s);const after=E.powerNetwork(s).find(x=>x.a==='nia'&&x.b==='bako').current;
 assert.notEqual(original,after);assert.equal(s.power.turns.length,1);E.processPower(s);assert.equal(s.power.turns.length,1);
});
test('ambiguous harbor politics remain separate from party loyalty or good/evil metrics',()=>{
 const s=mk();s.week=31;E.processPower(s);assert.ok(s.power.turns.includes('minister_public_meeting'));
 assert.ok(!Object.hasOwn(s.power,'moral_alignment'));assert.ok(!Object.hasOwn(s.stats,'virtue'));
});
test('specific political aftermath scenes require past actual action, not age alone',()=>{
 const s=mk();s.week=25;s.district='press';assert.equal(E.startEvent(s,'power_reporters_name',EV).ok,false);
 s.flags.power_pledged_ama=true;assert.equal(E.startEvent(s,'power_reporters_name',EV).ok,true);
 assert.equal(E.choose(s,'redact',EV).ok,true);assert.equal(s.power.stories.length,1);assert.ok(s.flags.power_redacted);
 assert.equal(E.startEvent(s,'power_reporters_name',EV).ok,false);
});
test('power story decisions change the persistent public-link model',()=>{
 const s=mk();s.week=25;s.district='market';s.flags.street_stocked=true;
 const before=E.powerNetwork(s).find(x=>x.a==='nia'&&x.b==='bako').current;
 assert.equal(E.startEvent(s,'power_vendor_margins',EV).ok,true);E.choose(s,'workers',EV);
 const after=E.powerNetwork(s).find(x=>x.a==='nia'&&x.b==='bako').current;assert.equal(after,before-1);
});
test('all new scenes show substantial original prose, have three choices and affordable explicit costs',()=>{
 const all=EV.events.filter(x=>x.arc==='power');assert.equal(all.length,12);const ids=new Set();for(const e of all){assert.ok(!ids.has(e.id));ids.add(e.id);
 assert.ok(e.body.length>=275,e.id);assert.equal(e.choices.length,3,e.id);for(const c of e.choices){if(c.effects?.money<0)assert.ok(c.requirements?.money>=-c.effects.money,e.id+':'+c.id);assert.ok(c.followup.length>=52,e.id+':'+c.id);}}
});
test('death prevents power actions and records the ledger without giving a morality verdict',()=>{
 const s=mk();visit(s,'samuel');E.powerAction(s,'samuel','pledge');E.completeLife(s,'old age');const before=JSON.stringify(s);
 assert.equal(E.powerAction(s,'samuel','fulfill').ok,false);assert.equal(JSON.stringify(s),before);
 assert.ok(s.life.legacy.voices.some(x=>x.speaker==='A register of promises'));assert.equal(s.life.legacy.power_summary.broken,0);
});
test('version 6 saves upgrade without losing finances, recorded deeds, news, or old social relations',()=>{
 const s=mk();s.schema_version=6;delete s.power;s.stats.money=1216;s.relations.ama=9;s.street.press.publications=4;
 s.life.story_choices.push({event:'early',choice:'watch'});const loaded=E.safeLoad(JSON.stringify(s),W);
 assert.equal(loaded.schema_version,8);assert.equal(loaded.stats.money,1216);assert.equal(loaded.relations.ama,9);
 assert.equal(loaded.street.press.publications,4);assert.equal(loaded.life.story_choices.length,1);
 assert.equal(loaded.power.obligations.length,0);
});
test('second copy of same action sequence is deterministic',()=>{
 const run=()=>{const s=mk(674889);visit(s,'mira');s.stats.network=4;s.relations.mira=9;E.powerAction(s,'mira','ask');s.week=13;E.processPower(s);return JSON.stringify([s.power,s.stats,s.relations,s.seed]);};
 assert.equal(run(),run());
});
test('offline preview contains POWER & PROMISES and no remote dependencies',()=>{
 const html=read('Playable_Preview.html');assert.ok(html.includes('POWER & PROMISES'));assert.ok(html.includes('power_vendor_margins'));assert.ok(html.includes('power_courtyard'));
 assert.ok(!html.includes('<img src="https://'));assert.ok(html.includes('function powerPage'));
});
console.log(`\n${passed} Stage 5C checks passed, 0 failed`);
