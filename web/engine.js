/* The Price of Tomorrow – deterministic, offline-first simulation core.
 * No external dependencies; deliberately data-driven for future Godot parity.
 */
(function (root) {
'use strict';
const VERSION = 1;
const clamp = (n,a,b) => Math.max(a, Math.min(b,n));
function newGame(world, name, backgroundId, seed=20261026) {
  const background = world.backgrounds.find(b => b.id === backgroundId) || world.backgrounds[0];
  return {
    schema_version: VERSION, seed: Number(seed)>>>0 || 1,
    player: {name: (name||'The Player').trim().slice(0,32), background_id:background.id, age:22},
    week:1, district:'home', focus:5, max_focus:5,
    stats: {money:background.money, education:background.education, network:background.network,
      trust:background.trust, family:background.family, influence:0, energy:8,
      debt:0, enterprise_experience:0, career_experience:0, press_experience:0, civic_experience:0},
    flags:{}, relations:Object.fromEntries(world.cast.map(c=>[c.id,c.starting_relationship||0])),
    seen_events:[], active_event:null, recent:[], log:[], news_index:0, life_phase:'Becoming',
    counters:{weeks_worked:0, weeks_learned:0, weeks_with_family:0, high_debt_weeks:0}
  };
}
function random(s) {
  let x=s.seed>>>0; x^=x<<13; x^=x>>>17; x^=x<<5;
  s.seed=x>>>0;
  return (s.seed>>>0)/4294967296;
}
function log(s, text, kind='ordinary') {
  s.log.unshift({week:s.week,age:s.player.age,text,kind});
  if(s.log.length>240) s.log.length=240;
  s.recent.unshift(text);
  if(s.recent.length>6) s.recent.length=6;
}
function adjust(s, fx) {
  Object.entries(fx||{}).forEach(([key,val])=>{
    if(key==='flags') Object.assign(s.flags,val);
    else if(key==='relationships') Object.entries(val).forEach(([id,d])=>{s.relations[id]=(s.relations[id]||0)+d;});
    else if(typeof val==='number') s.stats[key]=(s.stats[key]||0)+val;
  });
  s.stats.energy=clamp(s.stats.energy,0,10);
  s.stats.family=clamp(s.stats.family,-10,20);
  s.stats.trust=clamp(s.stats.trust,-10,20);
  s.stats.influence=clamp(s.stats.influence,0,25);
  s.stats.network=clamp(s.stats.network,0,25);
  if(s.stats.money<0){ const shortage=-s.stats.money; s.stats.debt+=shortage; s.stats.money=0; log(s,`Unable to cover NC ${shortage}; the shortfall becomes debt.`, 'finance'); }
}
function requirementMissing(s,req) { return Object.entries(req||{}).filter(([k,v]) => (s.stats[k]||0)<v).map(([k,v])=>`${k} ${v}`); }
function travel(s, districtId, world) {
  if(!world.districts.some(x=>x.id===districtId)) return {ok:false,error:'Unknown location.'};
  s.district=districtId;
  return {ok:true};
}
function availableActions(s,actions) {
  return actions.actions.filter(a=>a.place===s.district).map(a=>({...a,
    blocked: s.focus<a.cost ? 'Not enough time this week.' : (s.stats.energy<1 && a.id!=='rest') ? 'Too exhausted. Rest first.' :
      requirementMissing(s,a.requirements).length?`Requires ${requirementMissing(s,a.requirements).join(', ')}.`:null}));
}
function perform(s, actionId, actions) {
  if(s.active_event) return {ok:false,error:'Resolve the current conversation first.'};
  const a=actions.actions.find(a=>a.id===actionId);
  if(!a || a.place!==s.district) return {ok:false,error:'Action unavailable here.'};
  const candidate=availableActions(s,actions).find(x=>x.id===actionId);
  if(candidate.blocked) return {ok:false,error:candidate.blocked};
  s.focus-=a.cost;
  adjust(s,a.effects);
  let outcome='';
  if(a.random){ const won=random(s)<a.random.win_chance;
    adjust(s,won?a.random.on_win:a.random.on_lose);
    outcome=won?'The venture sold through. You made a profit.':'The venture went badly. Not all of your stock sold.';
    log(s, outcome, 'finance');
  }
  if(actionId==='work') s.counters.weeks_worked++;
  if(actionId==='learn') s.counters.weeks_learned++;
  if(actionId==='family') s.counters.weeks_with_family++;
  log(s, `You chose: ${a.label}. ${outcome}`.trim(), 'decision');
  return {ok:true, action:a, outcome};
}
function availableEvents(s, data) {
  return data.events.filter(e=>e.location===s.district && s.week>=e.min_week &&
    s.week<=e.max_week && !s.seen_events.includes(e.id) &&
    Object.entries(e.when||{}).every(([k,v])=>s.flags[k]===v));
}
function startEvent(s,eventId,data) {
  if(s.active_event) return {ok:false,error:'Conversation already open.'};
  const e=availableEvents(s,data).find(e=>e.id===eventId);
  if(!e) return {ok:false,error:'That story is unavailable.'};
  s.active_event=e.id; return {ok:true,event:e};
}
function choose(s,choiceId,data){
  const e=data.events.find(e=>e.id===s.active_event);
  if(!e) return {ok:false,error:'No active story.'};
  const c=e.choices.find(c=>c.id===choiceId);
  if(!c) return {ok:false,error:'Unknown choice.'};
  const missing=requirementMissing(s,c.requirements);
  if(missing.length) return {ok:false,error:`Requires ${missing.join(', ')}.`};
  adjust(s,c.effects); s.seen_events.push(e.id); s.active_event=null;
  log(s, `${e.title}: ${c.text} ${c.followup}`, 'story');
  return {ok:true,choice:c,event:e};
}
function endWeek(s){
  if(s.active_event) return {ok:false,error:'Finish the open story before ending your week.'};
  s.week++; s.player.age=22+Math.floor((s.week-1)/52);
  s.focus=s.max_focus;
  const rising_cost=125+Math.floor((s.week-1)/7)*9;
  adjust(s,{money:-rising_cost, energy:3});
  if(s.stats.debt>0){const interest=Math.max(1,Math.ceil(s.stats.debt*0.014));s.stats.debt+=interest;
    log(s,`Interest added NC ${interest} to outstanding debt.`, 'finance');}
  if(s.stats.debt>=1000) s.counters.high_debt_weeks++;
  if(s.week%4===0 && s.counters.weeks_with_family===0) adjust(s,{family:-1});
  if(s.week%4===0) s.counters.weeks_with_family=0;
  // Uncertain effects, with fixed seed for reproducibility and save integrity.
  if(s.week>3 && random(s)<0.105){
    const events=[
      {text:'A supplier strike lifts the cost of imported goods. Your household expenses rise.',fx:{money:-75}},
      {text:'A neighbor recommends you for a short assignment. An unexpected payment arrives.',fx:{money:145}},
      {text:'Someone you helped introduces you to a useful contact.',fx:{network:1}},
      {text:'A relative needs urgent assistance. You contribute to the family expense.',fx:{money:-95,family:1}}
    ];
    const ev=events[Math.floor(random(s)*events.length)];adjust(s,ev.fx);log(s,ev.text, 'chance');
  }
  if(s.flags.invested_stock && !s.flags.stock_resolved && s.week>=17){
    const good=random(s)<0.57;
    adjust(s,{money:good?780:160});s.flags.stock_resolved=true;
    log(s,good?'Your delayed stock investment pays off.':'The stock clears below cost. The risk did not pay off.', 'finance');
  }
  if(s.flags.contract_applied && !s.flags.contract_resolved && s.week>=9){
    const p=s.flags.paid_fee?0.65:0.37;const awarded=random(s)<p;
    adjust(s,{money:awarded?580:0, network:awarded?1:0});s.flags.contract_resolved=true;
    log(s,awarded?'A small corridor contract is awarded to you.':'Your contract application is declined without explanation.', 'story');
  }
  log(s,`Week ${s.week} begins. Household expenses: NC ${rising_cost}.`, 'finance');
  return {ok:true,cost:rising_cost};
}
function scorecard(s) {
  const st=s.stats;
  return {financial_resilience:st.money-st.debt,public_voice:st.influence+st.trust,learning:st.education,
    connections:st.network,relationships:st.family,entrepreneurship:st.enterprise_experience,
    journalism:st.press_experience,politics:st.civic_experience};
}
function describe(s) {
  const st=s.stats;
  if(st.debt>1000) return 'You can feel debt narrowing the choices available to you.';
  if(st.influence>=5) return 'People are beginning to ask you to speak on their behalf.';
  if(st.education>=4) return 'Your growing competence opens doors, though not always the doors you expected.';
  if(st.money>2500) return 'You have built a financial cushion. Now the question is what it is for.';
  if(st.family<=0) return 'There is a silence at home that your work cannot explain away.';
  return 'Nothing is settled. That is both your burden and your freedom.';
}
function summary(s){return {week:s.week,age:s.player.age,decisions:s.seen_events.length,options:scorecard(s),narrative:describe(s)};}
function safeLoad(raw, world){
  const parsed=JSON.parse(raw);
  if(parsed.schema_version!==VERSION || !parsed.player || !parsed.stats || !Array.isArray(parsed.log))
    throw new Error('Unsupported or invalid saved game.');
  if(!world.backgrounds.some(b=>b.id===parsed.player.background_id)) throw new Error('Invalid player background.');
  return parsed;
}
root.PriceOfTomorrowEngine={VERSION,newGame,random,travel,availableActions,perform,availableEvents,startEvent,choose,endWeek,scorecard,summary,describe,requirementMissing,safeLoad};
})(typeof window==='undefined'?globalThis:window);

