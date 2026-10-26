/* The Price of Tomorrow · Stage 5D: city journeys, authored encounters, power, promises, street-level livelihoods and four-act life anthology, public NPC epochs, society engine.
 * Deterministic offline simulation with explicit opportunity costs, no moral score.
 * Data and state are JSON; nothing here needs an external service.
 */
(function(root){
'use strict';
const VERSION=8, clamp=(x,a,b)=>Math.max(a,Math.min(b,x));
let HARBOR={chapters:[],documents:[],outcomes:{},resolution_week:77};
let CHARACTER_ARCS={schema_version:1,beats:[]};
let LIFETIME={schema_version:1, starting_age:22, max_age:110, reflective_ages:[25,30,40,50,60,70,80,90,100], dependent_cost:18};
let POWER={schema_version:1,people:[],links:[],independent_turns:[]};
let CITY={schema_version:1,connections:[],modes:{},encounters:[]};
let CONFIG={economy:{living_cost:125,starting_annual_inflation:.10,debt_weekly_interest:.011,economic_cycle_weeks:13},jobs:[],businesses:[],npc_agendas:{},delayed_consequences:[]};
function configure(data,arc,life,characterArcs,power,city){if(!data || data.schema_version!==2)throw Error('Invalid society configuration');CONFIG=data;if(arc){if(arc.schema_version!==1||!Array.isArray(arc.chapters)||!arc.outcomes)throw Error('Invalid harbor story');HARBOR=arc;}if(life){if(life.schema_version!==1||!Array.isArray(life.reflective_ages))throw Error('Invalid lifetime configuration');LIFETIME=life;}if(characterArcs){if(characterArcs.schema_version!==1||!Array.isArray(characterArcs.beats))throw Error('Invalid character epoch data');CHARACTER_ARCS=characterArcs;}if(power){if(power.schema_version!==1||!Array.isArray(power.people)||!Array.isArray(power.links)||!Array.isArray(power.independent_turns))throw Error('Invalid power network configuration');POWER=power;}if(city){if(city.schema_version!==1||!Array.isArray(city.connections)||!Array.isArray(city.encounters))throw Error('Invalid city configuration');CITY=city;}}
function newGame(world,name,backgroundId,seed=20261026){
 const b=world.backgrounds.find(x=>x.id===backgroundId)||world.backgrounds[0];
 return {schema_version:VERSION,seed:(Number(seed)>>>0)||1,
 player:{name:(name||'Amani').trim().slice(0,32),background_id:b.id,age:22},week:1,district:'home',focus:5,max_focus:5,
 stats:{money:b.money,education:b.education,network:b.network,trust:b.trust,family:b.family,influence:0,energy:8,health:85,stress:8,debt:0,enterprise_experience:0,career_experience:0,press_experience:0,civic_experience:0},
 flags:{},relations:Object.fromEntries(world.cast.map(c=>[c.id,c.starting_relationship||0])),
 npcs:Object.fromEntries(world.cast.map(c=>[c.id,{district:CONFIG.npc_agendas[c.id]?.home||'home',last_move:0,contact_week:0,memories:[],ambition:CONFIG.npc_agendas[c.id]?.ambition||50,caution:CONFIG.npc_agendas[c.id]?.caution||50,public_role:c.role}])),
 economy:{price_index:1,annual_inflation:CONFIG.economy.starting_annual_inflation,phase:'steady',corridor_integrity:50,public_confidence:50,civic_pressure:35,press_freedom:65,weekly_household_cost:CONFIG.economy.living_cost},
 finance:{job_id:null,businesses:[],weekly_business_managed:[],job_applications:{},ledger:[],defaults:0,last_default_week:0},pending:[],resolved_consequences:[],
 story:{outcome:null,choices:[],chapter_announcements:[],last_resolution:null},
 street:{inventory:{basic:0,quality:0},units_sold:0,sales_income:0,orders:0,cooperative_until:0,
  press:{raw:0,verified:0,publications:0,corrections_due:0,corrections:0},
  civic:{supporters:0,petitions:0,responses:[],pending:[]},
  stories:[],history:[]},
 power:initialPower(),
 city:{journeys:[],conversations:[],seen:[],pending:[],replies:[]},
 life:{alive:true,bonds:{partner:null,dependents:0,care_weeks:0,education_weeks:0},milestones:[],death:null,legacy:null,story_choices:[],npc_epochs:[]},seen_events:[],active_event:null,recent:[],log:[],news:[],life_phase:'Becoming',counters:{weeks_worked:0,weeks_learned:0,weeks_with_family:0,high_debt_weeks:0}};
}
function alive(s){return !!s.life?.alive;}
function random(s){let x=s.seed>>>0;x^=x<<13;x^=x>>>17;x^=x<<5;s.seed=x>>>0;return (s.seed>>>0)/4294967296;}
function log(s,text,kind='ordinary'){
 s.log.unshift({week:s.week,age:s.player.age,text,kind});if(s.log.length>350)s.log.length=350;
 s.recent.unshift(text);if(s.recent.length>7)s.recent.length=7;
 if(kind==='news'){s.news.unshift({week:s.week,text});s.news=s.news.slice(0,30);}
}
function adjust(s,fx){for(const [k,v] of Object.entries(fx||{})){
 if(k==='flags')Object.assign(s.flags,v);
 else if(k==='relationships')for(const [id,d] of Object.entries(v))s.relations[id]=clamp((s.relations[id]||0)+d,-20,20);
 else if(typeof v==='number'&&Object.hasOwn(s.stats,k))s.stats[k]+=v;
 }
 for(const [k,lo,hi] of [['energy',0,10],['family',-10,20],['trust',-10,20],['influence',0,25],['network',0,25],['health',0,100],['stress',0,100]])s.stats[k]=clamp(s.stats[k],lo,hi);
 if(s.stats.money<0){let missing=-s.stats.money;s.stats.debt+=missing;s.stats.money=0;log(s,`A NC ${missing} shortfall became debt.`,`finance`);}
}
function worldEffect(s,fx){for(const [k,d] of Object.entries(fx||{}))if(Object.hasOwn(s.economy,k))s.economy[k]=clamp(s.economy[k]+d,0,100);}
function ledger(s,text,amount){s.finance.ledger.unshift({week:s.week,text,amount});s.finance.ledger=s.finance.ledger.slice(0,80);}
function requirementMissing(s,req){return Object.entries(req||{}).filter(([k,v])=>(s.stats[k]||0)<v).map(([k,v])=>`${k} ${v}`);}
function travel(s,id,world){if(!alive(s))return {ok:false,error:'This life has ended.'};if(!world.districts.some(d=>d.id===id))return {ok:false,error:'Unknown district.'};s.district=id;return {ok:true};}

// Stage 5D: travel is an actual decision in the playable interface.
// The original travel() remains an internal relocation API for scenarios and earlier tests.
function shortestJourney(from,to){
 if(from===to)return 0;
 const edges=CITY.connections||[];const seen=new Set([from]);let queue=[[from,0]];
 while(queue.length){const [at,n]=queue.shift();for(const [a,b] of edges){const next=a===at?b:b===at?a:null;if(!next||seen.has(next))continue;if(next===to)return n+1;seen.add(next);queue.push([next,n+1]);}}
 return null;
}
function routeOptions(s,id,world){
 if(!world.districts.some(d=>d.id===id))return {ok:false,error:'Unknown district.'};
 if(!alive(s))return {ok:false,error:'This life has ended.'};
 if(s.active_event)return {ok:false,error:'Finish the open conversation before leaving.'};
 const legs=shortestJourney(s.district,id);if(legs===null)return {ok:false,error:'There is no known route to that district.'};
 const walk={time:legs,energy:legs,money:0};const ride={time:legs?1:0,energy:0,money:legs?Math.round((18+CITY.modes.ride.fare*legs)*s.economy.price_index):0};
 return {ok:true,legs,walk,ride};
}
function journey(s,id,world,mode='walk'){
 const options=routeOptions(s,id,world);if(!options.ok)return options;
 if(!['walk','ride'].includes(mode))return {ok:false,error:'Choose a valid travel method.'};
 const cost=options[mode];if(s.focus<cost.time)return {ok:false,error:`This journey requires ${cost.time} time. End your week or choose transport.`};
 if(s.stats.energy<cost.energy)return {ok:false,error:'You are too exhausted for the walk.'};
 if(s.stats.money<cost.money)return {ok:false,error:`The fare is NC ${cost.money}; you cannot afford it.`};
 if(!options.legs)return {ok:true,spent:0,fare:0,route:id};
 const from=s.district;s.district=id;s.focus-=cost.time;s.stats.energy-=cost.energy;s.stats.money-=cost.money;
 if(cost.money)ledger(s,`Shared transport: ${from} to ${id}`,-cost.money);
 const row={week:s.week,from,to:id,mode,time:cost.time,money:cost.money};s.city.journeys.unshift(row);s.city.journeys=s.city.journeys.slice(0,70);
 log(s,`${mode==='walk'?'You walked':'You took shared transport'} from ${from} to ${id}. The journey cost ${cost.time} time${cost.money?` and NC ${cost.money}`:''}.`,'travel');
 return {ok:true,spent:cost.time,fare:cost.money,route:id};
}
function cityEncounter(s){if(!alive(s)||s.active_event)return null;
 return CITY.encounters.find(e=>e.district===s.district&&!s.city.seen.includes(e.id))||null;
}
function cityChoice(s,encounterId,choiceId){
 if(!alive(s))return {ok:false,error:'This life has ended.'};
 if(s.active_event)return {ok:false,error:'Finish the open story first.'};
 const encounter=cityEncounter(s);if(!encounter||encounter.id!==encounterId)return {ok:false,error:'That conversation is no longer available here.'};
 const c=encounter.choices.find(x=>x.id===choiceId);if(!c)return {ok:false,error:'Unknown response.'};
 const missing=requirementMissing(s,c.requirements);if(missing.length)return {ok:false,error:`Requires ${missing.join(', ')}.`};
 if(s.focus<1)return {ok:false,error:'You need one free time unit for a meaningful conversation.'};
 s.focus--;adjust(s,c.effects);for(const [id,d] of Object.entries(c.relations||{})){
  if(Object.hasOwn(s.relations,id))s.relations[id]=clamp(s.relations[id]+d,-20,20);
  if(s.npcs[id]){s.npcs[id].memories.unshift({week:s.week,approach:'city',text:`The conversation '${encounter.title}' changed your relationship.`});s.npcs[id].memories=s.npcs[id].memories.slice(0,12);}
 }
 const entry={id:encounter.id,choice:c.id,title:encounter.title,week:s.week,age:s.player.age,district:s.district,response:c.label};
 s.city.seen.push(encounter.id);s.city.conversations.unshift(entry);s.city.pending.push({id:encounter.id,week:s.week+c.delay,text:c.aftermath});
 log(s,`At ${encounter.title}, you chose: ${c.label}.`,'story');
 return {ok:true,followup:c.hint,due:s.week+c.delay};
}
function processCity(s){if(!s.city)return;
 const due=s.city.pending.filter(x=>x.week<=s.week);s.city.pending=s.city.pending.filter(x=>x.week>s.week);
 for(const item of due){s.city.replies.unshift({week:s.week,id:item.id,text:item.text});log(s,item.text,'consequence');}
 s.city.replies=s.city.replies.slice(0,40);
}

function availableActions(s,data){if(!alive(s))return [];return data.actions.filter(a=>a.place===s.district).map(a=>({...a,blocked:
 s.focus<a.cost?'Not enough time this week.':s.stats.energy<1&&a.id!=='rest'?'Too exhausted. Rest first.':requirementMissing(s,a.requirements).length?`Requires ${requirementMissing(s,a.requirements).join(', ')}.`:null}));}
function perform(s,id,data){if(!alive(s))return {ok:false,error:'This life has ended.'};if(s.active_event)return {ok:false,error:'Finish the open story first.'};const a=availableActions(s,data).find(a=>a.id===id);if(!a)return {ok:false,error:'Action unavailable here.'};if(a.blocked)return {ok:false,error:a.blocked};s.focus-=a.cost;adjust(s,a.effects);let outcome='';
 if(a.random){let won=random(s)<a.random.win_chance;adjust(s,won?a.random.on_win:a.random.on_lose);outcome=won?'The goods sold. You made a profit.':'Sales fell short of your plan.';}
 if(id==='work')s.counters.weeks_worked++;if(id==='learn')s.counters.weeks_learned++;if(id==='family')s.counters.weeks_with_family++;
 log(s,`You chose: ${a.label}. ${outcome}`.trim(),'decision');return {ok:true,action:a,outcome};}
function eventEligible(s,e){if(!alive(s))return false;
 if(e.location!==s.district||s.week<e.min_week||s.week>e.max_week||s.seen_events.includes(e.id))return false;
 if((e.age_min!=null&&s.player.age<e.age_min)||(e.age_max!=null&&s.player.age>e.age_max))return false;
 if(e.arc==='harbor'&&s.story?.outcome&&e.chapter!==5)return false;
 if(!Object.entries(e.when||{}).every(([k,v])=>s.flags[k]===v))return false;
 if(!Object.entries(e.unless||{}).every(([k,v])=>s.flags[k]!==v))return false;
 if(e.when_any&&!e.when_any.some(k=>!!s.flags[k]))return false;
 if(e.requires_seen&&!e.requires_seen.every(id=>s.seen_events.includes(id)))return false;
 if(e.excludes_seen&&e.excludes_seen.some(id=>s.seen_events.includes(id)))return false;
 return true;
}
function availableEvents(s,data){return data.events.filter(e=>eventEligible(s,e));}
function startEvent(s,id,data){if(!alive(s))return {ok:false,error:'This life has ended.'};if(s.active_event)return {ok:false,error:'A conversation is already open.'};const e=availableEvents(s,data).find(x=>x.id===id);if(!e)return {ok:false,error:'Story unavailable.'};s.active_event=id;return {ok:true,event:e};}
function leaveEvent(s){if(!s.active_event)return {ok:false,error:"No story is open."};s.active_event=null;return {ok:true};}
function choiceBlocked(s,c){const req=requirementMissing(s,c.requirements);
 if(req.length)return `Requires ${req.join(', ')}.`;
 return s.focus<(c.cost||0)?`Needs ${c.cost} free time this week.`:null;
}
function queueConsequences(s){for(const c of CONFIG.delayed_consequences){if(s.flags[c.flag]&&!s.pending.some(x=>x.id===c.id)&&!s.resolved_consequences.includes(c.id))s.pending.push({id:c.id,due:s.week+c.after});}}
function choose(s,id,data){if(!alive(s))return {ok:false,error:'This life has ended.'};const evt=data.events.find(e=>e.id===s.active_event);if(!evt)return {ok:false,error:'No active story.'};const c=evt.choices.find(x=>x.id===id);if(!c)return {ok:false,error:'Invalid choice.'};const error=choiceBlocked(s,c);if(error)return {ok:false,error};
 if(!eventEligible(s,evt)){s.active_event=null;return {ok:false,error:'That moment has passed.'};}
 s.focus-=c.cost||0;adjust(s,c.effects);worldEffect(s,c.world_effects);
 for(const [id,value] of Object.entries(c.npc_reactions||{})){
  if(Object.hasOwn(s.relations,id))s.relations[id]=clamp(s.relations[id]+value,-20,20);
  if(s.npcs[id]){s.npcs[id].memories.unshift({week:s.week,approach:'harbor_story',text:`Your choice at ${evt.title} changed how they regard you.`});s.npcs[id].memories=s.npcs[id].memories.slice(0,12);}
 }
 s.seen_events.push(evt.id);s.active_event=null;
 if(evt.arc==='harbor')s.story.choices.push({event:evt.id,choice:c.id,week:s.week,chapter:evt.chapter,title:evt.title,action:c.text});
 if(evt.arc==='power'){s.power.stories.push({event:evt.id,choice:c.id,week:s.week,title:evt.title,action:c.text});for(const impact of c.link_effects||[])changeLink(s,impact.a,impact.b,impact.delta);}
 if(evt.arc==='street'){s.street.stories.push({event:evt.id,choice:c.id,week:s.week,title:evt.title,action:c.text});}
 if(evt.arc==='life')s.life.story_choices.push({event:evt.id,choice:c.id,thread:evt.thread,act:evt.act,week:s.week,age:s.player.age,title:evt.title,action:c.text});
 queueConsequences(s);log(s,`${evt.title}: ${c.text} ${c.followup}`,'story');
 if(c.news)log(s,c.news,'news');return {ok:true,choice:c,event:evt};}
function blocked(s,cost,requirements={}){if(!alive(s))return 'This life has ended.';if(s.active_event)return 'Resolve the current conversation first.';if(s.focus<cost)return 'Not enough time this week.';const req=requirementMissing(s,requirements);if(req.length)return `Requires ${req.join(', ')}.`;return null;}
function jobs(){return CONFIG.jobs;}
function businesses(){return CONFIG.businesses;}
function applyJob(s,id){const j=CONFIG.jobs.find(j=>j.id===id);if(!j)return {ok:false,error:'Unknown position.'};if(s.finance.job_id===id)return {ok:false,error:'You already hold this position.'};const b=blocked(s,1,j.requirements);if(b)return {ok:false,error:b};if((s.finance.job_applications[id]||0)>s.week)return {ok:false,error:'You must wait before applying again.'};
 s.focus--;s.finance.job_applications[id]=s.week+4;
 const skill=Object.keys(j.requirements).reduce((sum,k)=>sum+Math.max(0,(s.stats[k]||0)-j.requirements[k]),0);
 const chance=clamp(.55+.04*skill+.015*s.stats.network-(s.economy.phase==='tight'?.18:0),.18,.92);
 if(random(s)>=chance){log(s,`Your application for ${j.name} was rejected. You gained no explanation.`,'career');return {ok:true,hired:false};}
 const prior=s.finance.job_id;s.finance.job_id=id;log(s,`You were hired as ${j.name}.${prior?' You left your previous position.':''}`,'career');return {ok:true,hired:true};}
function workJob(s){const job=CONFIG.jobs.find(j=>j.id===s.finance.job_id);if(!job)return {ok:false,error:'You are not employed. Apply for a position first.'};if(s.district!==job.place)return {ok:false,error:`Report to ${job.place} for your shift.`};const b=blocked(s,job.time,{});if(b)return {ok:false,error:b};if(s.stats.energy<job.energy)return {ok:false,error:'You lack the energy for a full shift.'};
 s.focus-=job.time;const salary=Math.round(job.wage*Math.pow(s.economy.price_index,.35));adjust(s,{money:salary,energy:-job.energy,stress:2,[job.skill]:1});ledger(s,`${job.name} wages`,salary);if(s.finance.defaults&&s.stats.debt>0){const garnished=Math.min(s.stats.money,s.stats.debt,Math.ceil(salary*.15));s.stats.money-=garnished;s.stats.debt-=garnished;ledger(s,'Post-default wage garnishment',-garnished);}s.counters.weeks_worked++;log(s,`A ${job.name} shift paid NC ${salary}. You gave up ${job.time} units of time.`,'career');return {ok:true,earned:salary};}
function resign(s){if(!alive(s))return {ok:false,error:'This life has ended.'};if(!s.finance.job_id)return {ok:false,error:'No job to leave.'};if(s.active_event)return {ok:false,error:'Resolve the current story.'};const current=CONFIG.jobs.find(j=>j.id===s.finance.job_id)?.name||'job';s.finance.job_id=null;log(s,`You resigned from ${current}. The income ends immediately.`,'career');return {ok:true};}
function openBusiness(s,id){const b=CONFIG.businesses.find(b=>b.id===id);if(!b)return {ok:false,error:'Unknown enterprise.'};if(s.finance.businesses.includes(id))return {ok:false,error:'You already own this enterprise.'};if(s.district!==b.place)return {ok:false,error:'Visit the appropriate district to open the enterprise.'};const err=blocked(s,2,{...b.requirements,money:b.startup});if(err)return {ok:false,error:err};s.focus-=2;adjust(s,{money:-b.startup,stress:3,enterprise_experience:1});s.finance.businesses.push(id);ledger(s,`${b.name} startup`,-b.startup);log(s,`You opened ${b.name}. The purchase is irreversible; future costs are not.`,'finance');return {ok:true};}
function manageBusiness(s,id){const b=CONFIG.businesses.find(b=>b.id===id);if(!b||!s.finance.businesses.includes(id))return {ok:false,error:'You do not own this business.'};if(s.finance.weekly_business_managed.includes(id))return {ok:false,error:'You already managed this business this week.'};const err=blocked(s,1);if(err)return {ok:false,error:err};if(s.stats.energy<1)return {ok:false,error:'You are too exhausted.'};
 s.focus--;adjust(s,{energy:-1,stress:1,enterprise_experience:1});s.finance.weekly_business_managed.push(id);log(s,`You spent valuable time managing ${b.name}.`,'finance');return {ok:true};}
function closeBusiness(s,id){if(!alive(s))return {ok:false,error:'This life has ended.'};const b=CONFIG.businesses.find(b=>b.id===id);if(!b||!s.finance.businesses.includes(id))return {ok:false,error:'Not owned.'};const err=blocked(s,1);if(err)return {ok:false,error:err};s.focus--;const recovered=Math.round(b.startup*(.25+.25*random(s)));adjust(s,{money:recovered});s.finance.businesses=s.finance.businesses.filter(x=>x!==id);s.finance.weekly_business_managed=s.finance.weekly_business_managed.filter(x=>x!==id);ledger(s,`${b.name} liquidation`,recovered);log(s,`You closed ${b.name}, recovering NC ${recovered} of your capital.`,'finance');return {ok:true,recovered};}
function creditLimit(s){if(s.finance.defaults&&s.week-s.finance.last_default_week<260)return 0;return Math.max(0,Math.round(750+90*s.stats.education+80*s.stats.career_experience+50*s.stats.network-s.stats.debt));}
function borrow(s,amount){amount=Math.round(Number(amount));if(!Number.isFinite(amount)||amount<=0)return {ok:false,error:'Enter a positive loan amount.'};const err=blocked(s,1);if(err)return {ok:false,error:err};if(amount>creditLimit(s))return {ok:false,error:`Your current credit limit is NC ${creditLimit(s)}.`};s.focus--;s.stats.debt+=amount;s.stats.money+=amount;ledger(s,'New loan',amount);log(s,`You borrowed NC ${amount}. Repayment and interest will follow.`,'finance');return {ok:true};}
function repay(s,amount){amount=Math.round(Number(amount));if(!Number.isFinite(amount)||amount<=0)return {ok:false,error:'Enter a positive repayment.'};const err=blocked(s,1,{money:amount});if(err)return {ok:false,error:err};if(amount>s.stats.debt)return {ok:false,error:'That exceeds the outstanding debt.'};s.focus--;s.stats.money-=amount;s.stats.debt-=amount;ledger(s,'Debt repayment',-amount);log(s,`You repaid NC ${amount}; cash is lower, but so is your debt.`,'finance');return {ok:true};}
function npcAt(s,id){const n=s.npcs[id];return !!(n&&n.district===s.district);}
function interactNPC(s,id,approach){if(!alive(s))return {ok:false,error:'This life has ended.'};const n=s.npcs[id];if(!n)return {ok:false,error:'Unknown person.'};if(!npcAt(s,id))return {ok:false,error:'They are elsewhere in the city.'};if(n.contact_week===s.week)return {ok:false,error:'You have already spoken with this person this week.'};const err=blocked(s,1);if(err)return {ok:false,error:err};
 if(!['listen','request','challenge'].includes(approach))return {ok:false,error:'Unknown approach.'};if(approach==='request'&&s.stats.network<2)return {ok:false,error:'You lack the contacts to ask for this favor.'};
 s.focus--;n.contact_week=s.week;let text='';
 if(approach==='listen'){const sincere=random(s)<clamp(.55+s.relations[id]/45,.2,.8);s.relations[id]=clamp(s.relations[id]+(sincere?1:0),-20,20);adjust(s,{stress:-1});text=sincere?'They speak cautiously. You learn why they have been silent.':'They listen, but refuse to tell you what they really think.';}
 if(approach==='request'){const chance=clamp(.27+.035*s.relations[id]+.015*s.stats.network,.05,.75);if(random(s)<chance){adjust(s,{network:1});s.relations[id]=clamp(s.relations[id]-1,-20,20);text='They make an introduction, then remind you that a favor is remembered.';}else{text='They decline. Access and friendship are not the same thing.';s.relations[id]=clamp(s.relations[id]-1,-20,20);}}
 if(approach==='challenge'){const supported=!!(s.flags.verified_first||s.flags.backed_audit);const good=supported&&random(s)<.6;s.relations[id]=clamp(s.relations[id]+(good?1:-2),-20,20);if(good)worldEffect(s,{corridor_integrity:1});text=good?'Your documented objection makes them reconsider one detail.':'The confrontation changes little except the distance between you.';}
 n.memories.unshift({week:s.week,approach,text});n.memories=n.memories.slice(0,12);log(s,`${id}: ${text}`,'relationship');return {ok:true,text};}
function processConsequences(s){let arrived=s.pending.filter(p=>p.due<=s.week);s.pending=s.pending.filter(p=>p.due>s.week);for(const p of arrived){const c=CONFIG.delayed_consequences.find(x=>x.id===p.id);if(!c)continue;adjust(s,c.effects);worldEffect(s,c.world_effects);log(s,c.text,'consequence');s.resolved_consequences.push(c.id);}}
function processNPCs(s){for(const [id,n] of Object.entries(s.npcs)){const agenda=CONFIG.npc_agendas[id];if(!agenda)continue;const route=agenda.route||[agenda.home];n.district=route[Math.floor((s.week-1)/2)%route.length];if(s.week%4!==0)continue;
 const candidates=agenda.moves.filter(m=>(!m.when_flag||s.flags[m.when_flag])&&(!m.unless_flag||!s.flags[m.unless_flag]));if(!candidates.length)continue;
 const choice=candidates[Math.floor(random(s)*candidates.length)];n.last_move=s.week;worldEffect(s,choice.world_effects);log(s,choice.text,'news');}}
// Four bounded public milestones per principal NPC. Each exists independently of player input.
// They are not private motives, do not use a morality meter and never draw RNG.
function processCharacterArcs(s){
 if(!Array.isArray(s.life.npc_epochs))s.life.npc_epochs=[];
 for(const beat of CHARACTER_ARCS.beats){
  if(s.player.age<beat.at_age||s.life.npc_epochs.includes(beat.id))continue;
  // A migrated older life receives the current public state, not dozens of retrospective headlines.
  s.life.npc_epochs.push(beat.id);
  if(!s.npcs[beat.npc])continue;
  s.npcs[beat.npc].public_role=beat.role;
  if(s.player.age===beat.at_age && (s.week-1)%52===0)
   log(s,(beat.alternate?.when_flag&&s.flags[beat.alternate.when_flag])?beat.alternate.text:beat.public_text,'news');
 }
}
function lifeDocket(s,events,world){
 if(!alive(s))return [];
 return events.events.filter(e=>e.arc==='life'&&!s.seen_events.includes(e.id)).map(e=>{
  const candidate={...s,district:e.location};
  return {...e,available:eventEligible(candidate,e),location_label:world?.districts.find(d=>d.id===e.location)?.label||e.location};
 }).filter(e=>e.available||((e.age_min||0)>s.player.age&&(e.age_min-s.player.age)<=10))
  .sort((a,b)=>(a.available===b.available?0:a.available?-1:1)||(a.age_min-b.age_min)||(a.title.localeCompare(b.title)));
}
function weeklyBusiness(s){for(const id of s.finance.businesses){const b=CONFIG.businesses.find(x=>x.id===id);if(!b)continue;const managed=s.finance.weekly_business_managed.includes(id);const demand=(.64+random(s)*.75)*(s.economy.phase==='tight'?.80:s.economy.phase==='expanding'?1.12:1);
 const gross=Math.round(b.weekly_revenue*demand*(managed?1:.54));const expense=Math.round(b.weekly_cost*s.economy.price_index);const net=gross-expense;adjust(s,{money:net});ledger(s,`${b.name} ${managed?'managed':'unmanaged'} operating result`,net);
 log(s,`${b.name} received NC ${gross}, paid NC ${expense} and ${net>=0?'retained':'lost'} NC ${Math.abs(net)}.`, 'finance');}
 s.finance.weekly_business_managed=[];}
function storyChapter(s){return HARBOR.chapters.find(c=>s.week>=c.start_week&&s.week<=c.end_week)||null;}
function storyDocuments(s){return HARBOR.documents.filter(d=>s.week>=d.unlock_week&&(!d.when_any||d.when_any.some(k=>!!s.flags[k])));}
function storyProgress(s){const chapter=storyChapter(s);
 const decisions=s.story?.choices||[];
 return {chapter,outcome:s.story?.outcome||null,scenes:decisions.length,available:storyDocuments(s).length,deadline:HARBOR.resolution_week};}
function processHarbor(s){if(!s.story||!HARBOR.chapters.length)return;
 const current=storyChapter(s);
 if(current&&!s.story.chapter_announcements.includes(current.id)){
  s.story.chapter_announcements.push(current.id);
  if(current.number===1)log(s,'Public notices confirm that the harbor corridor will change the city’s southern wards.','news');
  else if(current.number===2)log(s,'The tender window opens. Contractors, workers and neighborhoods have begun making incompatible plans.','news');
  else if(current.number===3)log(s,'A public inquiry begins. Witness statements are not yet findings of fact.','news');
  else if(current.number===4)log(s,'The assembly schedules its final corridor vote. Every proposal leaves somebody exposed.','news');
 }
 if(s.story.outcome||s.week<HARBOR.resolution_week)return;
 // Institutional indicators are imperfect: no hidden moral score and no guaranteed reward.
 const flags=s.flags,e=s.economy;
 const auditWeight=(e.corridor_integrity>=59?2:0)+(flags.harbor_final_coalition?2:0)+(flags.harbor_hearing_oversight?2:0)+(flags.harbor_narrowed_powers?2:0)+(flags.harbor_final_systems_story?1:0);
 const suspendWeight=(e.civic_pressure>=58?2:0)+(e.public_confidence<=45?1:0)+(flags.harbor_hearing_suspend?2:0)+(flags.harbor_backed_critics?2:0)+(flags.harbor_early_resignation_call?1:0);
 const accelerateWeight=(e.public_confidence>=56?2:0)+(flags.harbor_hearing_finish?2:0)+(flags.harbor_backed_government?2:0)+(flags.harbor_supported_bill?1:0);
 let outcome='fractured_compromise';
 if(auditWeight>=4&&auditWeight>suspendWeight&&auditWeight>accelerateWeight)outcome='audited_continuation';
 else if(suspendWeight>=4&&suspendWeight>accelerateWeight)outcome='suspension';
 else if(accelerateWeight>=3&&accelerateWeight>=suspendWeight)outcome='rapid_completion';
 const result=HARBOR.outcomes[outcome];s.story.outcome=outcome;s.story.last_resolution={week:s.week,title:result.title,news:result.news,aftermath:result.aftermath};s.flags.harbor_resolved=true;
 worldEffect(s,result.world_effects);adjust(s,result.effects);
 log(s,`${result.title}. ${result.news}`,'news');log(s,result.aftermath,'consequence');
}
function phaseName(age){return age<30?'Becoming':age<45?'Building':age<62?'Consequences':'Reckoning';}
function endWeek(s){if(!alive(s))return {ok:false,error:'This life has ended.'};if(s.active_event)return {ok:false,error:'Resolve your conversation before ending the week.'};
 s.week++;s.player.age=22+Math.floor((s.week-1)/52);s.life_phase=phaseName(s.player.age);s.focus=s.max_focus;
 if(s.week%CONFIG.economy.economic_cycle_weeks===0){const r=random(s);s.economy.phase=r<.24?'tight':r>.76?'expanding':'steady';s.economy.annual_inflation=clamp(s.economy.annual_inflation+(r<.24?.025:r>.76?-.012:.003),.035,.24);
 log(s,`The economic outlook has shifted to ${s.economy.phase}; prices and business demand will respond.`,'news');}
 s.economy.price_index*=Math.pow(1+s.economy.annual_inflation,1/52);
 const cost=Math.round((CONFIG.economy.living_cost+LIFETIME.dependent_cost*s.life.bonds.dependents)*s.economy.price_index);s.economy.weekly_household_cost=cost;
 adjust(s,{money:-cost,energy:3,stress:-1});ledger(s,'Household expenses',-cost);
 if(s.stats.debt>0){const interest=Math.max(1,Math.ceil(s.stats.debt*CONFIG.economy.debt_weekly_interest));s.stats.debt+=interest;ledger(s,'Interest charged',-interest);
  if(s.stats.debt>18000&&s.stats.money<100){const defaulted=s.stats.debt;s.stats.debt=4000;s.finance.defaults=(s.finance.defaults||0)+1;s.finance.last_default_week=s.week;adjust(s,{stress:7,trust:-2,network:-1});log(s,`An insolvency proceeding restructures NC ${Math.round(defaulted)} in unpayable obligations. Credit and future wages remain restricted.`, 'finance');}}
 weeklyBusiness(s);processConsequences(s);processNPCs(s);processCharacterArcs(s);processHarbor(s);processStreetResponses(s);processPower(s);processCity(s);
 if(s.week%4===0&&s.counters.weeks_with_family===0)adjust(s,{family:-1});if(s.week%4===0)s.counters.weeks_with_family=0;
 if(s.week>3&&random(s)<.105){const occurrences=[{text:'A supplier disruption increases your household expenses.',fx:{money:-75}}, {text:'A neighbor recommends you for a paid assignment.',fx:{money:145}}, {text:'Someone you assisted introduces you to a useful contact.',fx:{network:1}}, {text:'A relative faces an emergency. You help with the costs.',fx:{money:-95,family:1}}];const x=occurrences[Math.floor(random(s)*occurrences.length)];adjust(s,x.fx);log(s,x.text,'chance');}
 if(s.flags.invested_stock&&!s.flags.stock_resolved&&s.week>=17){const good=random(s)<.57;adjust(s,{money:good?780:160});s.flags.stock_resolved=true;log(s,good?'Your delayed stock investment pays off.':'The stock clears below cost.','finance');}
 if(s.flags.contract_applied&&!s.flags.contract_resolved&&s.week>=9){const good=random(s)<(s.flags.paid_fee?.65:.37);adjust(s,{money:good?580:0,network:good?1:0});s.flags.contract_resolved=true;log(s,good?'Your corridor contract is awarded.':'Your contract application is declined.','story');}
 if(s.stats.stress>=70&&s.week%8===0)adjust(s,{health:-1});if(s.player.age>45&&s.week%52===0)adjust(s,{health:-1});
 if(s.stats.debt>=1000)s.counters.high_debt_weeks++;
 log(s,`Week ${s.week} begins. Household expenses: NC ${cost}.`,'finance');
 const milestone=processLifetime(s);return {ok:true,cost,death:!s.life.alive,milestone};}
// Stage 4: a finite life without a visible death timer or morality meter.
function bondOption(s,id){return s.npcs[id]&&LIFETIME.partnerable_ids.includes(id);}
function commitPartner(s,id){
 if(!bondOption(s,id))return {ok:false,error:'That relationship is not available.'};
 if(s.life.bonds.partner)return {ok:false,error:'You are already committed to someone.'};
 if(!npcAt(s,id))return {ok:false,error:'Visit this person first.'};
 const err=blocked(s,2);if(err)return {ok:false,error:err};
 if((s.relations[id]||0)<4)return {ok:false,error:'Trust has not grown sufficiently for such a commitment.'};
 if(s.player.age<23)return {ok:false,error:'You need more lived experience before this commitment.'};
 s.focus-=2;s.life.bonds.partner=id;adjust(s,{stress:-3,family:2});s.npcs[id].memories.unshift({week:s.week,approach:'commitment',text:'You chose to share the obligations of a life.'});
 log(s,`You committed to a shared future with ${id}. Your time is no longer entirely your own.`,'relationship');return {ok:true};
}
function endPartnership(s){if(!s.life.bonds.partner)return {ok:false,error:'There is no partnership to end.'};
 const err=blocked(s,1);if(err)return {ok:false,error:err};s.focus--;
 const id=s.life.bonds.partner;s.life.bonds.partner=null;s.relations[id]=clamp((s.relations[id]||0)-5,-20,20);
 adjust(s,{stress:9,family:-3});log(s,`You and ${id} separated. The relationship does not vanish from either life.`,'relationship');return {ok:true};}
function familyAction(s,kind){if(s.district!=='home')return {ok:false,error:'Go home to make this decision.'};
 const cost=kind==='guardian'?2:1;const payment=kind==='guardian'?220:kind==='school'?145:kind==='care'?45:0;
 const err=blocked(s,cost,{money:payment});if(err)return {ok:false,error:err};
 if(kind==='guardian'&&(s.player.age<25||s.life.bonds.dependents>=3))return {ok:false,error:'Guardianship is not available in these circumstances.'};
 if(kind==='school'&&s.life.bonds.dependents===0)return {ok:false,error:'Nobody is depending on you for schooling.'};
 if(kind==='care'&&!s.life.bonds.partner&&!s.life.bonds.dependents)return {ok:false,error:'You have no partner or dependent to care for in this way.'};
 if(!['guardian','school','care'].includes(kind))return {ok:false,error:'Unknown family decision.'};
 s.focus-=cost;adjust(s,{money:-payment,energy:-1});if(payment)ledger(s,'Family '+kind,-payment);
 if(kind==='guardian'){s.life.bonds.dependents++;adjust(s,{family:2,stress:4});log(s,'You accepted long-term responsibility for a younger relative. Their needs will follow you through good and bad years.','relationship');}
 if(kind==='school'){s.life.bonds.education_weeks++;adjust(s,{family:1});log(s,'You paid for a dependent’s learning. Its eventual value cannot be guaranteed.','relationship');}
 if(kind==='care'){s.life.bonds.care_weeks++;adjust(s,{family:2,stress:-3});if(s.life.bonds.partner)s.relations[s.life.bonds.partner]=clamp((s.relations[s.life.bonds.partner]||0)+1,-20,20);log(s,'You set aside a week’s ambitions to be present for someone who depends on you.','relationship');}
 return {ok:true};}
function processLifetime(s){
 const a=s.player.age,life=s.life;let milestone=false;
 if((s.week-1)%52===0&&s.week>1){
  if(LIFETIME.reflective_ages.includes(a)&&!life.milestones.includes(a)){
   life.milestones.push(a);milestone=true;
   const excerpts={25:'The years behind you are no longer merely preparation.',30:'The future contains fewer unclaimed paths than it once did.',40:'Old decisions have become other people’s circumstances.',50:'The people who remember your beginnings have their own versions of the story.',60:'You are increasingly living among the consequences of another generation’s promises.',70:'Some ambitions have outlived the people who first shared them.',80:'Not everything worth remembering can be entered on a balance sheet.',90:'The city has changed. Some of its old promises have not.',100:'Even a long life cannot contain every possible life.'};
   log(s,excerpts[a],'milestone');
  }
 }
 // Weekly background mortality: uncommon at young ages, escalating late in life;
 // values are fictional game design, NOT actuarial estimates.
 const ageRisk=a<45?.000003:a<60?.000012:a<70?.00009:a<80?.0006:a<90?.0022:a<100?.009:.028;
 const healthFactor=1+(100-clamp(s.stats.health,0,100))/90;
 const stressFactor=1+(clamp(s.stats.stress,0,100)/175);
 const chance=clamp(ageRisk*healthFactor*stressFactor,0,.85);
 const roll=random(s); // fixed number of RNG draws per week, stable for replay/debugging
 if(s.stats.health<=0)completeLife(s,'a severe health crisis');
 else if(a>=LIFETIME.max_age)completeLife(s,'advanced age');
 else if(roll<chance)completeLife(s,a<65?'an unexpected event':a<82?'a sudden illness':'the final years of an ordinary life');
 return milestone;
}
function completeLife(s,cause){if(!alive(s))return {ok:false,error:'This life is already complete.'};
 s.life.alive=false;s.life.death={week:s.week,age:s.player.age,cause};s.active_event=null;
 log(s,`The life of ${s.player.name} ended at age ${s.player.age} after ${cause}. What remains belongs to other people too.`,'death');
 s.life.legacy=makeLegacy(s);return {ok:true,legacy:s.life.legacy};}
function makeLegacy(s){const st=s.stats,b=s.life.bonds,relationships=Object.entries(s.relations).sort((a,c)=>c[1]-a[1]);
 const notable=s.log.filter(x=>['story','milestone','relationship','consequence','career','death'].includes(x.kind)).slice(0,9).map(x=>({week:x.week,age:x.age,text:x.text}));
 const voices=[];
 if(b.partner){voices.push({speaker:'A household recollection',text:b.care_weeks>=4?'They remembered the weeks you made room for them even when the world demanded more.':'They spoke of affection, and of the many years crowded by other obligations.'});}
 else voices.push({speaker:'A family recollection',text:st.family>=5?'Some relatives remember that you made room for them when choices were costly.':'Those closest to you do not agree about what your absences meant.'});
 if(b.dependents)voices.push({speaker:'A younger generation',text:b.education_weeks>=2?'You helped finance a future you could not control. Its possibilities outlast your plans.':'You assumed responsibility for others. They inherited needs as well as possibilities.'});
 if(s.story.outcome)voices.push({speaker:'A report in the city archive',text:`The harbor decision ended in ${s.story.last_resolution?.title||s.story.outcome}. Later historians dispute whom it helped most.`});
 if(st.enterprise_experience>=2||s.finance.businesses.length)voices.push({speaker:'A business ledger',text:`${s.finance.businesses.length} enterprise(s) remained under your name at the end. Their workers and creditors still face tomorrow.`});
 if(st.civic_experience>=2||st.press_experience>=2)voices.push({speaker:'A public argument',text:'Some remember a person who intervened. Others question the consequences of those interventions.'});
 if(s.street?.history?.length){voices.push({speaker:'The Old Market register',text:`Your street-level work left ${s.street.units_sold} recorded goods sold, ${s.street.press.publications} reports published and ${s.street.civic.petitions} petitions filed. These numbers cannot tell us who benefited.`});}
 if(s.city?.conversations?.length){voices.push({speaker:'The district conversations',text:`Your record contains ${s.city.conversations.length} neighborhood encounters and ${s.city.journeys.length} journeys. Those you never met would tell different stories.`});}
 if(s.power?.records?.length){const settled=s.power.obligations.filter(o=>o.status==='kept'||o.status==='settled').length;const broken=s.power.obligations.filter(o=>o.status==='broken'||o.status==='withdrawn').length;voices.push({speaker:'A register of promises',text:`The record holds ${settled} fulfilled obligations and ${broken} broken or withdrawn undertakings. It says little about promises never spoken.`});}
 if(s.life.story_choices?.length){const threads=[...new Set(s.life.story_choices.map(c=>c.thread))];voices.push({speaker:'The private and public archives',text:`${s.life.story_choices.length} significant later-life decisions appear in the record, across ${threads.join(', ')}. What was never chosen is absent.`});}
 if(relationships[0]?.[1]>=6)voices.push({speaker:'Someone who knew you',text:`${relationships[0][0]} recalls an act of trust that did not appear in any public account.`});
 if(!voices.length)voices.push({speaker:'A city register',text:'The archives say little about this life. An absence of public recognition cannot measure what mattered.'});
 voices.push({speaker:'The record closes',text:'No one living has access to the lives you might have led. The account is incomplete, and it will remain so.'});
 return {name:s.player.name,age:s.player.age,week:s.week,cause:s.life.death.cause,net_cash:st.money-st.debt,
  power_summary:{kept:s.power?.obligations?.filter(o=>['kept','settled'].includes(o.status)).length||0,broken:s.power?.obligations?.filter(o=>['broken','withdrawn'].includes(o.status)).length||0},
  work:s.finance.job_id,enterprises:[...s.finance.businesses],partner:b.partner,dependents:b.dependents,
  harbor:s.story.outcome,street_summary:{sales:s.street?.units_sold||0,publications:s.street?.press?.publications||0,petitions:s.street?.civic?.petitions||0},voices,moments:notable,later_life_choices:[...(s.life.story_choices||[])].slice(-10),stats:{...st}};
}
function advanceWeeks(s,weeks,events,routine='none'){
 if(!alive(s))return {ok:false,error:'This life has ended.'};
 if(s.active_event)return {ok:false,error:'Finish your open conversation first.'};
 if(!Number.isInteger(weeks)||weeks<1||weeks>52)return {ok:false,error:'Choose between 1 and 52 weeks.'};
 if(!['none','job'].includes(routine))return {ok:false,error:'Unknown routine.'};
 let progressed=0,earned=0,reason='The season passed.';
 for(let i=0;i<weeks;i++){
  if(routine==='job'&&s.finance.job_id){const job=CONFIG.jobs.find(x=>x.id===s.finance.job_id);if(job){
   // Routine work is possible only if physically present and sufficiently able.
   if(s.district===job.place&&s.focus>=job.time&&s.stats.energy>=job.energy){const result=workJob(s);if(result.ok)earned+=result.earned;}
  }}
  const result=endWeek(s);if(!result.ok)return {ok:false,error:result.error,progressed};progressed++;
  if(!alive(s)){reason='A life came to its end.';break;}
  if(result.milestone){reason='A significant birthday brought a moment of reflection.';break;}
  if(events&&availableEvents(s,events).length){reason='An unresolved story is waiting in this district.';break;}
 }
 return {ok:true,progressed,earned,reason,death:!alive(s)};
}

// Street-level gameplay. Three careers share the same constrained lifetime, not permanent classes.
// Every operation validates preconditions BEFORE mutating the save; simulation RNG is seed-based.
const STREET_ACTIONS={
 buy_basic:{place:'market',time:1,fee:180,description:'Eight everyday-goods bundles; profits depend on actual demand.'},
 buy_quality:{place:'market',time:1,fee:270,description:'Eight higher-cost bundles; more margin, but capital remains tied up.'},
 sell:{place:'market',time:1,fee:0,description:'Spend a market day selling at uncertain prices.'},
 join_coop:{place:'market',time:2,fee:95,description:'Join a traders’ buying circle. Suppliers may lower your costs for a while.'},
 source:{place:'press',time:1,fee:20,description:'Interview a potential source. Testimony is not verification.'},
 verify:{place:'press',time:1,fee:65,description:'Cross-check a lead at a cost of money and time.'},
 publish_verified:{place:'press',time:1,fee:0,description:'Publish a carefully checked report. Consequences remain uncertain.'},
 publish_early:{place:'press',time:1,fee:0,description:'Publish an unchecked allegation. It might be true—and still damage lives.'},
 correct:{place:'press',time:1,fee:45,description:'Publish a correction. You cannot undo the first publication.'},
 canvass:{place:'civic',time:1,fee:40,description:'Meet neighbors with conflicting needs and gather public support.'},
 petition:{place:'civic',time:2,fee:100,description:'File a proposal for public hearing; institutions answer later, if at all.'}
};
function streetAvailable(s,op){
 const a=STREET_ACTIONS[op];if(!a)return 'Unknown career activity.';
 if(!alive(s))return 'This life has ended.';
 if(s.active_event)return 'Finish your current story first.';
 if(s.district!==a.place)return `Travel to ${a.place} first.`;
 if(s.focus<a.time)return `Requires ${a.time} time this week.`;
 let fee=Math.round(a.fee*s.economy.price_index);
 if(op.startsWith('buy_')&&s.week<=s.street.cooperative_until)fee=Math.round(fee*.88);
 if(s.stats.money<fee)return `Requires NC ${fee} available cash.`;
 const t=s.street;
 if(op==='sell'&&t.inventory.basic+t.inventory.quality<1)return 'Buy stock before opening your stall.';
 if(op==='join_coop'&&s.week<=t.cooperative_until)return 'Your buying-circle membership is still active.';
 if(op==='source'&&t.press.raw+t.press.verified>=5)return 'Five leads are already waiting. Verify or publish one.';
 if(op==='verify'&&t.press.raw<1)return 'Find an unverified lead first.';
 if(op==='publish_verified'&&t.press.verified<1)return 'Cross-check a lead before publishing it.';
 if(op==='publish_early'&&t.press.raw<1)return 'Find a lead before publishing.';
 if(op==='correct'&&t.press.corrections_due<1)return 'No outstanding published mistake to correct.';
 if(op==='petition'&&t.civic.supporters<12)return 'At least twelve supporters must join first.';
 if(op==='petition'&&t.civic.pending.length>=2)return 'Two petitions are already before the council.';
 return null;
}
function streetMemory(s,op,text){
 s.street.history.unshift({week:s.week,age:s.player.age,op,text});s.street.history=s.street.history.slice(0,110);
 log(s,text,op.startsWith('publish')||op==='petition'?'news':'career');
}
function careerAction(s,op){
 const reason=streetAvailable(s,op);if(reason)return {ok:false,error:reason};
 const a=STREET_ACTIONS[op],t=s.street,fee=Math.round(a.fee*s.economy.price_index*(op.startsWith('buy_')&&s.week<=t.cooperative_until?.88:1));
 s.focus-=a.time;s.stats.money-=fee;if(fee)ledger(s,`${op} · street-level costs`,-fee);
 let text='',earned=0;
 if(op==='buy_basic'||op==='buy_quality'){
  const kind=op==='buy_basic'?'basic':'quality';t.inventory[kind]+=8;t.orders++;adjust(s,{enterprise_experience:1});s.flags.street_stocked=true;
  text=`You paid NC ${fee} for eight ${kind} bundles. The unsold goods are now your financial risk.`;
 }else if(op==='sell'){
  const phase=s.economy.phase==='tight'?.79:s.economy.phase==='expanding'?1.16:1;
  const demand=Math.max(1,Math.min(6,Math.floor((3+random(s)*4)*phase)));
  const basic=Math.min(demand,t.inventory.basic);const quality=Math.min(demand-basic,t.inventory.quality);
  t.inventory.basic-=basic;t.inventory.quality-=quality;
  earned=Math.round((basic*38+quality*59)*s.economy.price_index*(.84+random(s)*.24));
  t.units_sold+=basic+quality;t.sales_income+=earned;s.stats.money+=earned;ledger(s,'Stall receipts',earned);
  adjust(s,{enterprise_experience:1,energy:-1,stress:1});
  text=`Your stall sold ${basic+quality} bundles and took NC ${earned}. Unsold stock still ties up your capital.`;
 }else if(op==='join_coop'){
  t.cooperative_until=s.week+12;adjust(s,{network:1,enterprise_experience:1});s.flags.street_cooperative=true;
  text='You join a buying circle. A discount follows, but members expect you to assist when one of them falls behind.';
 }else if(op==='source'){
  t.press.raw++;adjust(s,{press_experience:1});s.flags.street_collected=true;
  text='Someone agrees to speak on record. One account is not the same as independently established truth.';
 }else if(op==='verify'){
  t.press.raw--;t.press.verified++;adjust(s,{press_experience:1});s.flags.street_verified=true;
  text='You compare testimony against documents and a second source. Verification costs an afternoon and NC '+fee+'.';
 }else if(op==='publish_verified'){
  t.press.verified--;t.press.publications++;adjust(s,{press_experience:1,network:1,stress:1});worldEffect(s,{civic_pressure:2,press_freedom:1});
  s.relations.ama=clamp((s.relations.ama||0)+1,-20,20);s.flags.street_report_issued=true;
  text='Your checked report enters the public record. It provokes scrutiny and costs one official a promotion. No court has yet ruled on wrongdoing.';
 }else if(op==='publish_early'){
  t.press.raw--;t.press.publications++;adjust(s,{press_experience:1,stress:3});
  const credible=random(s)<clamp(.40+.018*s.stats.press_experience,.4,.62);
  if(credible){worldEffect(s,{civic_pressure:3});adjust(s,{money:75});earned=75;ledger(s,'Publication fee',75);text='The allegation appears substantiated by subsequent reporting. The family named in it still faces threats.';}
  else {t.press.corrections_due++;adjust(s,{trust:-2});worldEffect(s,{public_confidence:-2,press_freedom:-1});s.flags.street_published_error=true;
   text='A key detail was wrong. An uninvolved contractor loses work before anyone reads the correction.';}
 }else if(op==='correct'){
  t.press.corrections_due--;t.press.corrections++;adjust(s,{trust:1,press_experience:1});s.flags.street_corrected=true;
  text='You publish a prominent correction and contact the wrongly named party. Some damage cannot be recalled.';
 }else if(op==='canvass'){
  const gained=2+Math.floor(random(s)*5)+Math.floor(Math.max(0,s.stats.network)/6);
  t.civic.supporters+=gained;adjust(s,{civic_experience:1,energy:-1,stress:1});s.flags.street_canvassed=true;
  text=`You hear residents debate relocation, jobs and rent. ${gained} sign a specific request; others refuse.`;
 }else if(op==='petition'){
  t.civic.supporters-=12;t.civic.petitions++;
  t.civic.pending.push({id:t.civic.petitions,due:s.week+8,backing:12+s.stats.civic_experience,filing_week:s.week});
  adjust(s,{civic_experience:1,stress:2});s.flags.street_petition_filed=true;
  text='You file twelve signatures and a proposed hearing. The committee must answer in eight weeks; agreement is not assured.';
 }
 streetMemory(s,op,text);return {ok:true,earned,text};
}
function processStreetResponses(s){
 if(!s.street)return;
 const t=s.street;
 // Spoilage and inventory carrying cost exist even when a player ignores the stall.
 if(s.week%4===0&&t.inventory.basic+t.inventory.quality>0){
  const lost=Math.min(t.inventory.basic,Math.floor(t.inventory.basic*.12));
  t.inventory.basic-=lost;if(lost)streetMemory(s,'waste',`${lost} everyday bundles deteriorate before sale. No money is returned.`);
 }
 const due=t.civic.pending.filter(p=>p.due<=s.week);
 t.civic.pending=t.civic.pending.filter(p=>p.due>s.week);
 for(const petition of due){
  const chance=clamp(.22+petition.backing*.012+s.economy.corridor_integrity*.003,.12,.72);
  const granted=random(s)<chance;
  t.civic.responses.unshift({id:petition.id,week:s.week,granted});
  if(granted){worldEffect(s,{corridor_integrity:2,civic_pressure:1});s.flags.street_petition_heard=true;
   streetMemory(s,'petition_response','The council agrees to a public hearing. This does not promise that the displacement proposal will change.');}
  else {worldEffect(s,{civic_pressure:2});s.flags.street_petition_refused=true;
   streetMemory(s,'petition_response','The council declines your petition. Residents disagree about whether continuing the campaign will help.');}
 }
}


// SOCIAL POWER IS CONSTRAINED. This ledger tracks an obligation, not a morality meter.
// Promises cost real future time; asking for favors creates duties with expiry dates.
function initialPower(){
 const links={};for(const link of POWER.links){links[[link.a,link.b].sort().join(':')]=link.strength;}
 return {obligations:[],contacts:{},links,turns:[],records:[],stories:[]};
}
function powerPerson(id){return POWER.people.find(p=>p.id===id)||null;}
function powerLinkKey(a,b){return [a,b].sort().join(':');}
function changeLink(s,a,b,delta){
 const key=powerLinkKey(a,b),value=s.power.links[key]||0;
 s.power.links[key]=clamp(value+delta,-10,10);
}
function powerMemory(s,id,op,text){
 const record={week:s.week,age:s.player.age,npc:id,op,text};
 s.power.records.unshift(record);s.power.records=s.power.records.slice(0,90);
 if(s.npcs[id]){s.npcs[id].memories.unshift({week:s.week,approach:op,text});s.npcs[id].memories=s.npcs[id].memories.slice(0,12);}
 log(s,text,'relationship');
}
function activePowerObligation(s,id){return s.power.obligations.find(o=>o.npc===id&&o.status==='open')||null;}
function powerAvailable(s,id,op){
 const p=powerPerson(id);if(!p)return 'Unknown person.';
 if(!alive(s))return 'This life has ended.';
 if(s.active_event)return 'Finish the current story first.';
 if(s.npcs[id]?.district!==s.district)return 'Find this person in their current district.';
 if(s.focus<(op==='fulfill'?2:1))return 'Insufficient time remaining this week.';
 const current=activePowerObligation(s,id);
 if(!['listen','pledge','fulfill','renegotiate','ask','settle','withdraw','question'].includes(op))return 'Unknown proposal.';
 if(op==='listen'&&s.power.contacts['listen:'+id]!=null&&s.power.contacts['listen:'+id]>s.week-8)return 'You spoke recently. Allow their circumstances to change.';
 if(op==='pledge'&&current)return 'An earlier undertaking must be resolved first.';
 if(op==='pledge'&&s.power.contacts['pledge:'+id]!=null&&s.power.contacts['pledge:'+id]>s.week-24)return 'You cannot repeatedly promise the same person everything.';
 if(['fulfill','renegotiate','settle','withdraw'].includes(op)&&!current)return 'There is no outstanding undertaking to address.';
 if(['fulfill','renegotiate'].includes(op)&&current?.kind!=='pledge')return 'This undertaking cannot be settled in that way.';
 if(op==='settle'&&current?.kind!=='favor')return 'This is a financial promise, not a returned favor.';
 if(op==='renegotiate'&&current?.revisions>=1)return 'The deadline has already been extended once.';
 if((op==='fulfill'||op==='settle')&&s.stats.money<current.amount)return `Requires NC ${current.amount} available cash.`;
 if(op==='ask'&&current)return 'This person already expects something from you.';
 if(op==='ask'&&(s.stats.network<2||(s.relations[id]||0)<2))return 'Requires network 2 and a relationship of at least 2.';
 if(op==='ask'&&s.power.contacts['ask:'+id]!=null&&s.power.contacts['ask:'+id]>s.week-26)return 'Another request so soon would strain the relationship.';
 if(op==='question'&&!(s.street?.press?.verified>0||s.flags.street_verified||s.flags.backed_audit))return 'A public challenge needs independently checked evidence.';
 return null;
}
function powerAction(s,id,op){
 const error=powerAvailable(s,id,op);if(error)return {ok:false,error};
 const p=powerPerson(id),n=s.npcs[id],current=activePowerObligation(s,id);
 s.focus-=op==='fulfill'?2:1;
 let text='';let result='';let amount=0;
 if(op==='listen'){
  s.power.contacts['listen:'+id]=s.week;s.relations[id]=clamp((s.relations[id]||0)+1,-20,20);
  text=`You listen to ${id}'s account of their work. Listening reveals a stated position, not their private motives.`;
 }else if(op==='pledge'){
  amount=Math.round(p.pledge*s.economy.price_index);
  s.power.obligations.push({id:'p'+(s.power.obligations.length+1),npc:id,kind:'pledge',made:s.week,due:s.week+8,amount,status:'open',revisions:0});
  s.power.contacts['pledge:'+id]=s.week;s.flags['power_pledged_'+id]=true;s.relations[id]=clamp((s.relations[id]||0)+2,-20,20);
  text=`You promise ${id} NC ${amount} in support within eight weeks. The gratitude comes now; the real expense is due later.`;
 }else if(op==='fulfill'){
  s.stats.money-=current.amount;amount=current.amount;current.status='kept';current.closed=s.week;
  s.relations[id]=clamp((s.relations[id]||0)+3,-20,20);adjust(s,{trust:1});
  ledger(s,`Fulfilled promise to ${id}`,-amount);s.flags['power_fulfilled_'+id]=true;
  text=`You keep your undertaking to ${id}, paying NC ${amount} and spending two portions of your week. The relationship may still change.`;
 }else if(op==='renegotiate'){
  current.due+=6;current.revisions++;s.relations[id]=clamp((s.relations[id]||0)-1,-20,20);
  text=`You ask ${id} for another six weeks. They agree to wait, but no longer expect the promise with the same confidence.`;
 }else if(op==='ask'){
  s.power.contacts['ask:'+id]=s.week;
  const probability=clamp(p.reliability+.025*(s.relations[id]||0)-.015*p.risk+(s.economy.phase==='tight'?-.1:0),.08,.83);
  if(random(s)<probability){
   const cost=Math.round((p.pledge*.48+25)*s.economy.price_index);
   s.power.obligations.push({id:'f'+(s.power.obligations.length+1),npc:id,kind:'favor',made:s.week,due:s.week+10,amount:cost,status:'open',revisions:0});
   adjust(s,p.benefit);s.flags['power_favor_'+id]=true;
   text=`${id} grants a limited introduction or professional opportunity. They expect a reciprocal contribution of NC ${cost} and an afternoon of your time within ten weeks.`;
   result='granted';
  }else{
   s.relations[id]=clamp((s.relations[id]||0)-1,-20,20);
   text=`${id} declines the request. Their own commitments matter more than your plans.`;
   result='refused';
  }
 }else if(op==='settle'){
  if(s.stats.money<current.amount){s.focus++;return {ok:false,error:`Requires NC ${current.amount} to meet this obligation.`};}
  amount=current.amount;s.stats.money-=amount;current.status='settled';current.closed=s.week;
  ledger(s,`Reciprocal contribution to ${id}`,-amount);s.relations[id]=clamp((s.relations[id]||0)+2,-20,20);
  s.flags['power_settled_'+id]=true;
  text=`You repay ${id}'s favor with NC ${amount} and your time. The introduction may still fail to produce results.`;
 }else if(op==='withdraw'){
  current.status='withdrawn';current.closed=s.week;s.relations[id]=clamp((s.relations[id]||0)-2,-20,20);
  text=`You openly withdraw your undertaking to ${id}. They can make plans without you; the disappointment remains.`;
 }else if(op==='question'){
  adjust(s,{civic_experience:1,stress:1});worldEffect(s,{civic_pressure:1});
  s.relations[id]=clamp((s.relations[id]||0)-2,-20,20);
  s.flags['power_questioned_'+id]=true;
  text=`You question ${id} on the record with independently checked material. It invites scrutiny; it is not a judicial finding.`;
 }
 if(['pledge','fulfill','ask','withdraw','question'].includes(op)){
  for(const edge of POWER.links){if(edge.a!==id&&edge.b!==id)continue;
   const other=edge.a===id?edge.b:edge.a;
   if(edge.strength<=-2&&['pledge','fulfill'].includes(op))s.relations[other]=clamp((s.relations[other]||0)-1,-20,20);
   if(op==='question'&&edge.strength>=4)s.relations[other]=clamp((s.relations[other]||0)-1,-20,20);
  }
 }
 powerMemory(s,id,op,text);return {ok:true,text,result,amount};
}
function processPower(s){
 if(!s.power)return;
 for(const o of s.power.obligations){if(o.status!=='open'||s.week<=o.due)continue;
  o.status='broken';o.closed=s.week;s.relations[o.npc]=clamp((s.relations[o.npc]||0)-3,-20,20);
  adjust(s,{trust:-1});s.flags.power_breach_any=true;
  powerMemory(s,o.npc,'missed',`An undertaking to ${o.npc} goes unfulfilled. The missed deadline reshapes other people's plans, not just your reputation.`);
 }
 for(const turn of POWER.independent_turns){if(s.week<turn.week||s.power.turns.includes(turn.id))continue;
  s.power.turns.push(turn.id);changeLink(s,turn.a,turn.b,turn.delta);worldEffect(s,turn.world_effects);log(s,turn.text,'news');
 }
}
function powerNetwork(s){return POWER.links.map(x=>({...x,current:s.power?.links?.[powerLinkKey(x.a,x.b)]??x.strength}));}

function scorecard(s){const st=s.stats;return {financial_resilience:st.money-st.debt,public_voice:st.influence+st.trust,learning:st.education,connections:st.network,relationships:st.family,entrepreneurship:st.enterprise_experience,journalism:st.press_experience,politics:st.civic_experience};}
function describe(s){const st=s.stats;if(st.debt>2000)return 'Debt has begun to make even ordinary decisions feel urgent.';if(st.stress>65)return 'You are achieving things, but your body is keeping a second ledger.';if(st.family<=0)return 'At home, the silence is not a problem that money can automatically fix.';if(st.influence>=5)return 'People are beginning to ask you to speak for them, whether you wish to or not.';if(st.education>=4)return 'Growing competence is opening doors, though not necessarily the ones you hoped for.';if(st.money>2500)return 'You have a financial cushion. The question now is what you are willing to spend it on.';return 'Nothing is settled. That is both your burden and your freedom.';}
function summary(s){return {week:s.week,age:s.player.age,life_phase:s.life_phase,decisions:s.seen_events.length,options:scorecard(s),narrative:describe(s),economy:s.economy};}
function safeLoad(raw,world){
 const p=JSON.parse(raw);
 if(!p||![1,2,3,4,5,6,7,8].includes(p.schema_version)||!p.player||!p.stats||!Array.isArray(p.log)||!world.backgrounds.some(b=>b.id===p.player.background_id))throw Error('Unsupported or corrupt saved life.');
 if(p.schema_version>=3){
  if(!p.economy||!p.finance||!p.npcs||!p.story||!Array.isArray(p.pending)||!p.relations||!Array.isArray(p.seen_events)||!Number.isInteger(p.week)||p.week<1)throw Error('Incomplete narrative save.');
  if(p.schema_version>=4&&(!p.life||typeof p.life.alive!=='boolean'||(p.life.alive===false&&!p.life.legacy)))throw Error('Incomplete lifetime save.');
 }
 const n=newGame(world,p.player.name,p.player.background_id,p.seed);
 // Keep every existing decision, balance, history and mortality outcome. Do not re-run past milestones.
 for(const key of ['player','week','district','focus','max_focus','stats','flags','relations','seen_events','active_event','recent','log','counters','news','pending','resolved_consequences','economy','finance','npcs','life_phase','story','life','street','power','city'])
  if(Object.hasOwn(p,key))n[key]=p[key];
 if(!n.city)n.city={journeys:[],conversations:[],seen:[],pending:[],replies:[]};
 for(const key of ['journeys','conversations','seen','pending','replies'])n.city[key]||=[];
 if(!n.power)n.power=initialPower();
 n.power.obligations||=[];n.power.records||=[];n.power.stories||=[];n.power.contacts||={};n.power.turns||=[];n.power.links||=initialPower().links;
 if(!n.story)n.story={outcome:null,choices:[],chapter_announcements:[],last_resolution:null};
 if(!n.life)n.life={alive:true,bonds:{partner:null,dependents:0,care_weeks:0,education_weeks:0},milestones:[],death:null,legacy:null};
 n.life.story_choices||=[];n.life.npc_epochs||=[];
 if(!n.street)n.street={inventory:{basic:0,quality:0},units_sold:0,sales_income:0,orders:0,cooperative_until:0,press:{raw:0,verified:0,publications:0,corrections_due:0,corrections:0},civic:{supporters:0,petitions:0,responses:[],pending:[]},stories:[],history:[]};
 n.street.inventory||={basic:0,quality:0};n.street.press||={raw:0,verified:0,publications:0,corrections_due:0,corrections:0};n.street.civic||={supporters:0,petitions:0,responses:[],pending:[]};
 n.street.civic.responses||=[];n.street.civic.pending||=[];n.street.stories||=[];n.street.history||=[];
 n.street.units_sold??=0;n.street.sales_income??=0;n.street.orders??=0;n.street.cooperative_until??=0;
 n.street.press.raw??=0;n.street.press.verified??=0;n.street.press.publications??=0;n.street.press.corrections_due??=0;n.street.press.corrections??=0;n.street.civic.supporters??=0;n.street.civic.petitions??=0;
 for(const c of world.cast){n.relations[c.id]??=c.starting_relationship||0;n.npcs[c.id]??={district:CONFIG.npc_agendas[c.id]?.home||'home',last_move:0,contact_week:0,memories:[],ambition:50,caution:50};n.npcs[c.id].public_role??=c.role;}
 if(p.schema_version<=2){n.player.age=22+Math.floor((n.week-1)/52);n.life_phase=phaseName(n.player.age);}
 if(p.schema_version===1){n.economy.price_index=Math.pow(1.1,(n.week-1)/52);queueConsequences(n);}
 n.schema_version=VERSION;
 // Older saved lives do not retroactively receive novel chronicle choices or headline spam.
 if(p.schema_version<5){processCharacterArcs(n);log(n,'Your saved life was upgraded to the expanded life chronicle without changing earlier choices.','system');}
 return n;
}
root.PriceOfTomorrowEngine={VERSION,routeOptions,journey,cityEncounter,cityChoice,processCity,powerAction,powerAvailable,processPower,powerNetwork,configure,careerAction,processStreetResponses,streetAvailable,lifeDocket,processCharacterArcs,newGame,alive,commitPartner,endPartnership,familyAction,advanceWeeks,completeLife,makeLegacy,storyChapter,storyDocuments,storyProgress,choiceBlocked,leaveEvent,processHarbor,random,log,adjust,travel,availableActions,perform,availableEvents,startEvent,choose,endWeek,scorecard,summary,describe,requirementMissing,safeLoad,jobs,businesses,applyJob,workJob,resign,openBusiness,manageBusiness,closeBusiness,creditLimit,borrow,repay,npcAt,interactNPC};
})(typeof window==='undefined'?globalThis:window);
