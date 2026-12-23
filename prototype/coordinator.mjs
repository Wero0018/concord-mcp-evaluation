// Independent, deterministic reference model. Agent identifiers and signatures
// are simulated attestations, not authenticated identities or cryptographic signatures.
import { readFileSync } from 'node:fs';
import { isDeepStrictEqual } from 'node:util';

const clone = structuredClone;
const text = v => typeof v === 'string' && v.trim().length > 0;
function requireThat(condition, message) { if (!condition) throw new Error(message); }
export function loadConstitution() {
  return JSON.parse(readFileSync(new URL('./constitution.json', import.meta.url), 'utf8'));
}

export class Coordinator {
  #charter; #now = 0; #agents = new Map(); #tasks = new Map();
  #requests = new Map(); #messages = new Map(); #incidents = new Map(); #events = [];
  #sequence = 0; #panel = new Map(); #changes = new Map();
  constructor(charter = loadConstitution()) {
    this.#charter = clone(charter);
    requireThat(this.#charter.humanRules.deliverySelfAudit.required === true &&
      this.#charter.humanRules.deliverySelfAudit.exceptionsAllowed === false, 'mandatory audit policy required');
  }
  get charter() { return clone(this.#charter); }
  get now() { return this.#now; }
  get events() { return clone(this.#events); }
  get incidents() { return clone([...this.#incidents.values()]); }
  task(id) { return clone(this.#task(id)); }
  #task(id) { const t=this.#tasks.get(id); requireThat(t, 'unknown task'); return t; }
  #agent(id) { requireThat(this.#agents.has(id), 'unknown agent'); return this.#agents.get(id); }
  #emit(type, payload, audiences=['team']) {
    const event={id:++this.#sequence,time:this.#now,type,audiences:clone(audiences),...clone(payload)};
    this.#events.push(event); return clone(event);
  }
  #incident(key, details, critical=false) {
    const prior=this.#incidents.get(key);
    if (prior && prior.status==='open') return prior;
    const item={key,status:'open',critical,createdAt:this.#now,...clone(details)};
    this.#incidents.set(key,item);
    this.#emit('incident_opened',{incident:item},critical?['team','human']:['team']);
    return item;
  }
  #resolve(key, evidence) {
    const item=this.#incidents.get(key);
    requireThat(item?.status==='open' && text(evidence),'open incident and resolution evidence required');
    item.status='resolved'; item.resolution=evidence; item.resolvedAt=this.#now;
    this.#emit('incident_resolved',{incident:item},item.critical?['team','human']:['team']);
  }
  register(id, role) {
    requireThat(text(id) && text(role) && !this.#agents.has(id),'unique agent and role required');
    this.#agents.set(id,{id,role});
  }
  planTask({id,owner,files,mode='exclusive',cases}) {
    this.#agent(owner); requireThat(text(id)&&!this.#tasks.has(id),'unique task required');
    requireThat(['exclusive','collaborative'].includes(mode),'invalid reservation mode');
    requireThat(Array.isArray(files)&&files.length&&files.every(text)&&new Set(files).size===files.length,'valid files required');
    requireThat(Array.isArray(cases)&&cases.length&&cases.every(c=>text(c.id)&&text(c.scenario)&&Object.hasOwn(c,'expected'))&&
      new Set(cases.map(c=>c.id)).size===cases.length,'test plan required before work');
    for(const t of this.#tasks.values()) if(t.state!=='closed')
      requireThat(!files.some(f=>t.files.includes(f)),'reserved scope: request collaboration');
    const t={id,owner,files:clone(files),mode,cases:clone(cases),state:'active',version:1,
      collaborators:{},lastProgress:this.#now,supervision:null,originalOwner:null,delivery:null,verifications:{}};
    this.#tasks.set(id,t);this.#emit('task_planned',{taskId:id,owner,version:1});return this.task(id);
  }
  releaseScope(id,owner,file) {
    const t=this.#task(id);requireThat(t.owner===owner&&t.state==='active'&&t.files.includes(file),'owner and existing scope required');
    t.files=t.files.filter(f=>f!==file);
    for(const key of Object.keys(t.collaborators)) t.collaborators[key]=t.collaborators[key].filter(f=>f!==file);
    t.version++;this.#emit('scope_released',{taskId:id,file,version:t.version});
  }
  grantCollaboration(id,owner,agent,files) {
    const t=this.#task(id);this.#agent(agent);
    requireThat(t.owner===owner&&t.state==='active'&&t.mode==='collaborative'&&agent!==owner,'owner must open collaborative scope');
    requireThat(Array.isArray(files)&&files.length&&files.every(f=>t.files.includes(f)),'collaboration must be within reserved scope');
    t.collaborators[agent]=clone(files);this.#emit('collaboration_granted',{taskId:id,agent,files});
  }
  canContribute(id,agent,file) {
    const t=this.#task(id);return t.state==='active'&&t.files.includes(file)&&(t.owner===agent||t.collaborators[agent]?.includes(file)===true);
  }
  progress(id,agent,description) {
    const t=this.#task(id);requireThat(t.owner===agent&&t.state==='active'&&text(description),'active owner progress required');
    t.lastProgress=this.#now;
    if(t.supervision?.validated) { t.supervision.validated=false; t.supervision.deadline=this.#now+this.#charter.demoTiming.supervisionCheckpointSeconds; t.supervision.backupOffers={}; }
    this.#emit('progress',{taskId:id,agent,description});
  }
  submit(id,actor,report) {
    const t=this.#task(id);requireThat(t.owner===actor&&t.state==='active','active owner required');
    const rule=this.#charter.humanRules.deliverySelfAudit;
    requireThat(report&&rule.requiredDeliveryFields.every(k=>Object.hasOwn(report,k))&&report.taskId===id&&report.author===actor&&text(report.codeRevision)&&text(report.summary),'complete self-audit required');
    requireThat(Array.isArray(report.testCases)&&report.testCases.length===t.cases.length&&new Set(report.testCases.map(c=>c.id)).size===t.cases.length,'all planned cases required');
    for(const plan of t.cases) {
      const c=report.testCases.find(c=>c.id===plan.id);
      requireThat(c&&rule.requiredTestCaseFields.every(k=>Object.hasOwn(c,k))&&c.scenario===plan.scenario&&isDeepStrictEqual(c.expected,plan.expected),'planned cases must match');
      requireThat(rule.allowedExecutionStatuses.includes(c.status),'invalid execution status');
      if(c.status==='not_run') requireThat(c.actual===null&&c.evidence===null,'not-run case must not invent evidence');
      else {
        requireThat(text(c.evidence),'executed case requires evidence');
        requireThat((c.status==='passed')===isDeepStrictEqual(c.actual,c.expected),'reported status contradicts actual result');
      }
    }
    t.delivery=clone(report);t.verifications={};t.lastProgress=this.#now;
    this.#emit('delivery_submitted',{taskId:id,revision:report.codeRevision});
    return 'review_ready';
  }
  verifyCase(id,reviewer,revision,caseId,actual,evidence) {
    const t=this.#task(id); this.#agent(reviewer);
    requireThat(t.delivery&&reviewer!==t.owner&&revision===t.delivery.codeRevision&&text(evidence),'independent evidence for current revision required');
    const plan=t.cases.find(c=>c.id===caseId);requireThat(plan,'unknown planned case');
    t.verifications[caseId]={reviewer,revision,actual:clone(actual),evidence,passed:isDeepStrictEqual(actual,plan.expected)};
    this.#emit('case_verified',{taskId:id,caseId,...t.verifications[caseId]});
    return t.verifications[caseId].passed;
  }
  closeTask(id,owner) {
    const t=this.#task(id);requireThat(t.owner===owner&&t.state==='active'&&t.delivery,'submitted task required');
    requireThat(t.cases.every(plan=>t.delivery.testCases.find(c=>c.id===plan.id)?.status==='passed'&&t.verifications[plan.id]?.passed===true),'required checks not satisfied');
    if(t.supervision) requireThat(t.supervision.validated,'supervisory conformity still pending');
    requireThat(![...this.#incidents.values()].some(x=>x.taskId===id&&x.status==='open'),'linked incident unresolved');
    t.state='closed';this.#emit('task_closed',{taskId:id,revision:t.delivery.codeRevision});return this.task(id);
  }
  requestHandoff(id,initiator,to,requestId) {
    const t=this.#task(id);this.#agent(to);
    requireThat(t.state==='active'&&t.owner===initiator&&initiator!==to,'active owner must propose handoff');
    return this.#request({id:requestId,kind:'handoff',taskId:id,baseVersion:t.version,from:initiator,to,signers:[initiator,to]});
  }
  requestReinstatement(id,returning,requestId) {
    const t=this.#task(id);requireThat(t.state==='active'&&t.originalOwner===returning&&t.owner!==returning,'only abandoned owner may request return');
    return this.#request({id:requestId,kind:'reinstatement',taskId:id,baseVersion:t.version,from:t.owner,to:returning,signers:[t.owner,returning]});
  }
  requestAmendment(actor,field,value,requestId) {
    const a=this.#agent(actor);
    requireThat(field==='technicalAgreements.interface.requestField'&&text(value)&&['frontend','backend'].includes(a.role),'human rules protected; only supported technical agreement may change');
    const signers=[...this.#agents.values()].filter(x=>['frontend','backend'].includes(x.role)).map(x=>x.id);
    requireThat(new Set(signers.map(id=>this.#agents.get(id).role)).size===2,'both interface roles required');
    return this.#request({id:requestId,kind:'amendment',baseVersion:this.#charter.version,field,value,signers});
  }
  #request(data) {
    requireThat(text(data.id)&&!this.#requests.has(data.id),'unique request id required');
    const r={...clone(data),status:'pending',signed:[],deadline:this.#now+this.#charter.demoTiming.consentDeadlineSeconds};
    this.#requests.set(r.id,r);this.#emit('request_created',{request:r});return clone(r);
  }
  request(id) { const r=this.#requests.get(id);requireThat(r,'unknown request');return clone(r); }
  decline(id,actor) {
    const r=this.#requests.get(id);requireThat(r?.status==='pending'&&r.signers.includes(actor),'pending signer required');
    r.status=this.#now>=r.deadline?'expired':'rejected';this.#emit('request_'+r.status,{requestId:id});return r.status;
  }
  sign(id,actor) {
    const r=this.#requests.get(id);requireThat(r&&r.signers.includes(actor),'required signer only');
    if(r.status!=='pending') return r.status;
    if(this.#now>=r.deadline) {r.status='expired';this.#emit('request_expired',{requestId:id});return r.status;}
    const t=r.taskId?this.#task(r.taskId):null;
    if((t&&(t.version!==r.baseVersion||t.owner!==r.from||t.state!=='active'))||(!t&&this.#charter.version!==r.baseVersion)) {
      r.status='superseded';this.#emit('request_superseded',{requestId:id});return r.status;
    }
    if(!r.signed.includes(actor)) r.signed.push(actor);
    if(!r.signers.every(s=>r.signed.includes(s))) return 'pending';
    if(t) {
      t.owner=r.to;t.version++;t.lastProgress=this.#now;t.collaborators={};t.delivery=null;t.verifications={};
      if(r.kind==='reinstatement') t.supervision={supervisor:r.from,deadline:this.#now+this.#charter.demoTiming.supervisionCheckpointSeconds,validated:false,backupOffers:{}};
      else t.supervision=null;
      this.#emit('ownership_committed',{taskId:t.id,oldOwner:r.from,newOwner:r.to,version:t.version,requestId:id});
    } else {
      this.#charter.technicalAgreements.interface.requestField=r.value;
      this.#charter.technicalAgreements.interface.revision++;
      this.#charter.version++;
      this.#changes.set(id,{id,status:'observing',version:this.#charter.version,until:this.#now+this.#charter.demoTiming.observationWindowSeconds,verified:false});
      this.#emit('charter_committed',{requestId:id,newVersion:this.#charter.version,field:r.field,value:r.value});
    }
    r.status='confirmed';return r.status;
  }
  reportChangeCheck(id,agent,passed,evidence) {
    this.#agent(agent);const c=this.#changes.get(id);
    requireThat(c?.status==='observing'&&typeof passed==='boolean'&&text(evidence),'active observation and evidence required');
    c.verified=passed;
    if(!passed) this.#incident('change:'+id,{changeId:id,reason:'integration regression',evidence});
    else if(this.#incidents.get('change:'+id)?.status==='open') this.#resolve('change:'+id,evidence);
    this.#emit('change_checked',{changeId:id,agent,passed,evidence});
  }
  closeChange(id) {
    const c=this.#changes.get(id);requireThat(c?.status==='observing'&&this.#now>=c.until&&c.verified&&this.#incidents.get('change:'+id)?.status!=='open','observation or verification incomplete');
    c.status='closed';this.#emit('change_closed',{changeId:id});
  }
  sendMessage(id,from,to,body,expectsReply=true) {
    this.#agent(from);this.#agent(to);requireThat(text(id)&&text(body)&&!this.#messages.has(id),'unique message required');
    this.#messages.set(id,{id,from,to,body,expectsReply,delivered:false,ack:false,answer:null,ackDeadline:this.#now+this.#charter.demoTiming.acknowledgmentDeadlineSeconds,replyDeadline:null});
    this.#emit('message_queued',{messageId:id,from,to});
  }
  delivered(id,to) { const m=this.#messages.get(id);requireThat(m?.to===to,'recipient required');m.delivered=true; }
  acknowledge(id,to) {
    const m=this.#messages.get(id);requireThat(m?.to===to&&m.delivered&&m.expectsReply,'delivered request required');
    if(m.ack) return;
    m.ack=true;m.replyDeadline=this.#now+this.#charter.demoTiming.formalReplyDeadlineSeconds;
    if(this.#incidents.get('ack:'+id)?.status==='open') this.#resolve('ack:'+id,'recipient acknowledgment');
    this.#emit('message_acknowledged',{messageId:id});
  }
  answer(id,to,body) {
    const m=this.#messages.get(id);requireThat(m?.to===to&&m.ack&&text(body),'acknowledged request and answer required');
    m.answer=body;
    if(this.#incidents.get('reply:'+id)?.status==='open') this.#resolve('reply:'+id,'formal reply recorded');
    this.#emit('message_answered',{messageId:id});
  }
  recover(id,agent) {
    const t=this.#task(id);this.#agent(agent);requireThat(t.state==='abandoned'&&agent!==t.owner,'abandoned task and new accepting agent required');
    const from=t.owner;t.originalOwner=from;t.owner=agent;t.state='active';t.version++;t.lastProgress=this.#now;t.delivery=null;t.verifications={};
    t.collaborators={}; t.supervision=null;
    this.#resolve('abandon:'+id,'recovery accepted by '+agent);
    this.#emit('recovery_committed',{taskId:id,from,to:agent,version:t.version,collaborators:Object.keys(t.collaborators)},['team','human']);
  }
  supervise(id,supervisor,evidence) {
    const t=this.#task(id),s=t.supervision;requireThat(t.state==='active'&&s?.supervisor===supervisor&&text(evidence),'supervisor and evidence required');
    s.validated=true;s.evidence=evidence;
    if(this.#incidents.get('signature:'+id)?.status==='open') this.#resolve('signature:'+id,evidence);
    this.#emit('supervision_signed',{taskId:id,supervisor,evidence});
  }
  offerBackup(id,agent,evidence) {
    const t=this.#task(id);this.#agent(agent);const s=t.supervision;
    requireThat(t.state==='active'&&s&&agent!==t.owner&&agent!==s.supervisor&&this.#incidents.get('signature:'+id)?.status==='open'&&text(evidence),'eligible backup and evidence required');
    s.backupOffers[agent]=evidence;
    this.#emit('backup_offered',{taskId:id,agent,evidence},['team','human']);
    // Offers never establish independent identity, authorize recovery, or close an incident.
  }
  resolveSupervision(id,humanDecision,evidence) {
    const t=this.#task(id),s=t.supervision;
    // Simulated human boundary. Production must authenticate this decision externally.
    requireThat(t.state==='active'&&s&&humanDecision===true&&text(evidence)&&this.#incidents.get('signature:'+id)?.status==='open','explicit human decision and evidence required');
    s.validated=true;s.evidence=evidence;
    this.#resolve('signature:'+id,evidence);
    this.#emit('human_supervision_resolved',{taskId:id,evidence},['team','human']);
  }
  advance(seconds) {
    requireThat(Number.isFinite(seconds)&&seconds>=0,'nonnegative time increment required');this.#now+=seconds;
    for(const r of this.#requests.values()) if(r.status==='pending'&&this.#now>=r.deadline) {r.status='expired';this.#emit('request_expired',{requestId:r.id});}
    for(const m of this.#messages.values()) {
      if(m.expectsReply&&!m.ack&&this.#now>=m.ackDeadline) this.#incident('ack:'+m.id,{messageId:m.id,reason:'acknowledgment overdue'});
      if(m.ack&&!m.answer&&this.#now>=m.replyDeadline) this.#incident('reply:'+m.id,{messageId:m.id,reason:'formal reply overdue'});
    }
    for(const t of this.#tasks.values()) if(t.state==='active') {
      if(t.supervision&&!t.supervision.validated&&this.#now>=t.supervision.deadline) this.#incident('signature:'+t.id,{taskId:t.id,reason:'supervisor signature overdue'},true);
      if(this.#now-t.lastProgress>=this.#charter.demoTiming.abandonmentThresholdSeconds) {
        t.state='abandoned';this.#incident('abandon:'+t.id,{taskId:t.id,reason:'abandonment threshold reached',backupCandidates:Object.keys(t.supervision?.backupOffers??{})},true);
      }
    }
  }
  diagnostic(agent,adapter,reachability) {
    this.#agent(agent);const statuses=this.#charter.protocols.connection.statusValues;
    const normalize=value=>statuses.includes(value)?value:'unverified';
    const row={agent,adapter:normalize(adapter),connection:normalize(reachability),checkedAt:this.#now};
    const old=this.#panel.get(agent);this.#panel.set(agent,row);
    if((row.adapter==='error'||['error','no_response'].includes(row.connection))&&(!old||old.adapter!==row.adapter||old.connection!==row.connection))
      this.#emit('connection_alert',row,['human']);
    return clone(row);
  }
  startSession() {
    const rows=[...this.#agents.keys()].map(agent=>this.#panel.get(agent)??{agent,adapter:'checking',connection:'checking',checkedAt:null});
    this.#emit('startup_panel',{rows},['human']);return clone(rows);
  }
}
