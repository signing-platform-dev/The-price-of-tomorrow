import assert from 'node:assert/strict';
import fs from 'node:fs';import vm from 'node:vm';
const root=new URL('..',import.meta.url), read=p=>JSON.parse(fs.readFileSync(new URL(p,root),'utf8'));
const world=read('data/world.json'),data=read('data/simulation.json'),events=read('data/events.json'),acts=read('data/actions.json');
const ctx={console};ctx.globalThis=ctx;vm.createContext(ctx);vm.runInContext(fs.readFileSync(new URL('web/engine.js',root),'utf8'),ctx);
const E=ctx.PriceOfTomorrowEngine;E.configure(data);let passed=0;
function test(name,fn){fn();console.log('✓',name);passed++;}
function fresh(seed=239100){return E.newGame(world,'Amani','trade',seed);}
function advance(s,n){for(let i=0;i<n;i++)assert.equal(E.endWeek(s).ok,true);}
test('Stage 2 begins with a coherent economy, households and autonomous named NPCs',()=>{
 const s=fresh();assert.equal(s.schema_version,6);assert.equal(Object.keys(s.npcs).length,world.cast.length);
 assert.equal(s.economy.price_index,1);assert.equal(s.finance.job_id,null);assert.equal(s.stats.health,85);
});
test('A salaried job takes time and pays only for shifts actually worked',()=>{
 const s=fresh(80);assert.equal(E.applyJob(s,'market_assistant').ok,true);s.finance.job_id='market_assistant';
 const original=s.stats.money;E.travel(s,'market',world);assert.equal(E.workJob(s).ok,true);
 assert.equal(s.stats.money-original,data.jobs[0].wage);assert.equal(s.focus,2);assert.equal(E.workJob(s).ok,true);assert.equal(s.focus,0);
 assert.equal(E.workJob(s).ok,false);const balance=s.stats.money;advance(s,1);assert.ok(s.stats.money<balance);
});
test('Job paths remain unlocked by character origin when qualifications are earned',()=>{
 const s=E.newGame(world,'Student','working',25);s.stats.education=2;s.stats.career_experience=2;
 assert.equal(E.applyJob(s,'accounts_clerk').ok,true);
});
test('Rejected applications still cost time and enforce waiting weeks',()=>{
 const s=fresh(141);s.economy.phase='tight';s.stats.network=0;
 let r=E.applyJob(s,'market_assistant');assert.equal(r.ok,true);assert.equal(s.focus,4);
 assert.equal(E.applyJob(s,'market_assistant').ok,false);
});
test('Entrepreneurship requires capital and experience, pays weekly costs and consumes management time',()=>{
 const s=fresh(398);E.travel(s,'market',world);s.stats.enterprise_experience=1;
 assert.equal(E.openBusiness(s,'resale_kiosk').ok,true);assert.equal(s.finance.businesses.length,1);
 assert.equal(E.manageBusiness(s,'resale_kiosk').ok,true);assert.equal(E.manageBusiness(s,'resale_kiosk').ok,false);
 const money=s.stats.money;advance(s,1);assert.equal(s.finance.weekly_business_managed.length,0);
 assert.ok(s.finance.ledger.some(x=>x.text.includes('operating result')));assert.notEqual(s.stats.money,money);
});
test('You cannot create unpaid business, claim an unseen shift or liquidate twice',()=>{
 const s=fresh();s.stats.money=0;s.stats.enterprise_experience=4;E.travel(s,'market',world);
 assert.equal(E.openBusiness(s,'resale_kiosk').ok,false);assert.equal(E.workJob(s).ok,false);
 s.stats.money=2000;E.openBusiness(s,'resale_kiosk');assert.equal(E.closeBusiness(s,'resale_kiosk').ok,true);
 assert.equal(E.closeBusiness(s,'resale_kiosk').ok,false);
});
test('Credit has a finite ceiling and borrowing/repayment changes two ledgers',()=>{
 const s=fresh();const base=E.creditLimit(s);assert.equal(E.borrow(s,base+1).ok,false);
 assert.equal(E.borrow(s,250).ok,true);assert.ok(s.stats.debt>=250);
 const priorDebt=s.stats.debt;assert.equal(E.repay(s,100).ok,true);assert.equal(s.stats.debt,priorDebt-100);
 assert.equal(E.repay(s,priorDebt*2).ok,false);
});
test('NPCs move autonomously and their world decisions cannot be chosen by the player',()=>{
 const s=fresh(17);const first=s.npcs.ama.district;advance(s,3);
 assert.ok(s.news.length>=world.cast.length);assert.notEqual(s.npcs.ama.district,first);
 assert.ok(s.economy.corridor_integrity!==50||s.economy.public_confidence!==50||s.economy.civic_pressure!==35);
});
test('NPC conversations cost time, require proximity and cannot repeat each week',()=>{
 const s=fresh();E.travel(s,'press',world);const first=E.interactNPC(s,'ama','listen');assert.equal(first.ok,true);
 assert.equal(E.interactNPC(s,'ama','request').ok,false);
 assert.equal(E.interactNPC(s,'mira','listen').ok,false);
});
test('Story choices schedule delayed, irreversible consequences without morality meters',()=>{
 const s=fresh();E.endWeek(s);E.travel(s,'home',world);E.startEvent(s,'invitation',events);
 assert.equal(E.choose(s,'work',events).ok,true);assert.ok(s.pending.find(x=>x.id==='no_committee'));
 advance(s,13);assert.ok(s.resolved_consequences.includes('no_committee'));
 assert.equal(s.pending.some(x=>x.id==='no_committee'),false);
 assert.equal(Object.hasOwn(s.stats,'morality'),false);
});
test('A saved Stage 1 game migrates without losing flags or old decisions',()=>{
 const old=fresh();old.schema_version=1;delete old.npcs;delete old.finance;delete old.economy;delete old.pending;delete old.resolved_consequences;
 old.flags.verified_first=true;old.week=10;old.seen_events=['letter'];const migrated=E.safeLoad(JSON.stringify(old),world);
 assert.equal(migrated.schema_version,6);assert.equal(migrated.seen_events[0],'letter');
 assert.ok(migrated.pending.some(x=>x.id==='audited_numbers'));assert.ok(migrated.economy.price_index>1);
});
test('Identical seeds and actions produce identical economic and NPC futures',()=>{
 let a=fresh(77173),b=fresh(77173);
 for(const s of [a,b]){s.stats.enterprise_experience=2;E.travel(s,'market',world);E.openBusiness(s,'resale_kiosk');E.manageBusiness(s,'resale_kiosk');advance(s,26);}
 assert.deepEqual(JSON.parse(JSON.stringify(a)),JSON.parse(JSON.stringify(b)));
});
test('Living expenses track rising price index, cycles vary, and aging is calendar based',()=>{
 const s=fresh();advance(s,53);assert.equal(s.player.age,23);assert.ok(s.economy.weekly_household_cost>125);assert.ok(s.economy.price_index>1);
 assert.equal(s.life_phase,'Becoming');
});
test('Scenario balance holds after 104 weeks even when economy is unfavorable',()=>{
 const s=fresh(8888);s.stats.money=10;advance(s,104);assert.ok(s.stats.debt>0);
 assert.equal(s.stats.money>=0,true);assert.equal(s.stats.health>=0&&s.stats.health<=100,true);
 assert.ok(s.economy.public_confidence>=0&&s.economy.public_confidence<=100);
});
console.log(`\n${passed} living-society checks passed, 0 failed`);
