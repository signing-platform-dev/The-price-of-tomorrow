import assert from 'node:assert/strict';
import fs from 'node:fs';
import vm from 'node:vm';
const root=new URL('..',import.meta.url);
const load=x=>JSON.parse(fs.readFileSync(new URL(x,root),'utf8'));
const world=load('data/world.json'), events=load('data/events.json'), actions=load('data/actions.json');
const ctx={console};ctx.globalThis=ctx;vm.createContext(ctx);
vm.runInContext(fs.readFileSync(new URL('web/engine.js',root),'utf8'),ctx);
const E=ctx.PriceOfTomorrowEngine;
let passed=0;
function test(name,fn){fn();console.log('✓',name);passed++;}
test('Different backgrounds have different starting resources',()=>{
 const a=E.newGame(world,'Amani','working',17), b=E.newGame(world,'Amani','trade',17);
 assert.notEqual(a.stats.money,b.stats.money);
});
test('Career direction is not locked to background',()=>{
 const s=E.newGame(world,'Test','working');E.travel(s,'press',world);
 assert.equal(E.perform(s,'report',actions).ok,true);assert.equal(s.stats.press_experience,1);
});
test('Actions consume finite time',()=>{
 const s=E.newGame(world,'Test','trade');E.travel(s,'market',world);
 assert.equal(E.perform(s,'work',actions).ok,true);assert.equal(s.focus,3);
 E.travel(s,'home',world);E.perform(s,'family',actions);assert.equal(s.focus,2);
});
test('Expenses exceeding cash block optional investments',()=>{
 const s=E.newGame(world,'Test','working');s.stats.money=50;E.travel(s,'market',world);
 assert.equal(E.perform(s,'trade',actions).ok,false);
});
test('Choices in an event are remembered and cannot be repeated',()=>{
 const s=E.newGame(world,'Test','working');E.endWeek(s);
 assert.equal(E.startEvent(s,'invitation',events).ok,true);
 assert.equal(E.choose(s,'volunteer',events).ok,true);
 assert.equal(E.availableEvents(s,events).length,0);
});
test('Saving and loading preserve decisions',()=>{
 const s=E.newGame(world,'Test','working');E.travel(s,'market',world);E.perform(s,'work',actions);
 const loaded=E.safeLoad(JSON.stringify(s),world);
 assert.deepEqual(JSON.parse(JSON.stringify(loaded)),JSON.parse(JSON.stringify(s)));
});
test('Weekly household costs can generate debt',()=>{
 const s=E.newGame(world,'Test','working');s.stats.money=10;
 assert.equal(E.endWeek(s).ok,true);assert.equal(s.week,2);assert.equal(s.stats.money,0);assert.ok(s.stats.debt>0);
});
test('Seeded outcomes can be reproduced',()=>{
 const a=E.newGame(world,'Test','trade',77331),b=E.newGame(world,'Test','trade',77331);
 E.travel(a,'market',world);E.travel(b,'market',world);E.perform(a,'trade',actions);E.perform(b,'trade',actions);
 assert.equal(a.stats.money,b.stats.money);assert.equal(a.seed,b.seed);
});
test('Knowledge and influence requirements are enforced',()=>{
 const s=E.newGame(world,'Test','working');s.week=17;E.travel(s,'civic',world);
 E.startEvent(s,'fallout',events);assert.equal(E.choose(s,'reform',events).ok,false);
});
test('Every defined action and event belongs to a real location',()=>{
 const places=new Set(world.districts.map(x=>x.id));const ids=new Set();
 for(const e of events.events){assert.ok(places.has(e.location));assert.ok(!ids.has(e.id));ids.add(e.id);assert.ok(e.choices.length>=2);}
 for(const a of actions.actions)assert.ok(places.has(a.place));
});
console.log('\n'+passed+' passed, 0 failed');
