import { Coordinator } from './coordinator.mjs';
import assert from 'node:assert/strict';

const c=new Coordinator();
for(const [id,role] of [['frontend','frontend'],['backend','backend'],['reviewer','qa'],['backup','coordination']]) c.register(id,role);
const cases=[{id:'valid',scenario:'valid email',expected:200},{id:'missing',scenario:'missing email',expected:400}];
c.planTask({id:'api',owner:'backend',files:['api.mjs'],mode:'collaborative',cases});
c.grantCollaboration('api','backend','frontend',['api.mjs']);

console.log('1. Startup diagnostic panel');
c.diagnostic('frontend','ok','ok');c.diagnostic('backend','ok','ok');c.diagnostic('reviewer','error','no_response');
console.table(c.startSession());

console.log('\n2. Shared interface amendment');
c.requestAmendment('frontend','technicalAgreements.interface.requestField','correo','rename');
assert.equal(c.sign('rename','frontend'),'pending');
console.log('Only Frontend signed:',c.charter.technicalAgreements.interface.requestField);
assert.equal(c.sign('rename','backend'),'confirmed');
console.log('Both signed:',c.charter.technicalAgreements.interface.requestField);

const expectedField=c.charter.technicalAgreements.interface.requestField;
// Independent miniature fixture, not user or upstream source code.
const api = data => typeof data[expectedField]==='string'&&data[expectedField].includes('@')?200:400;
const oldResult=api({email:'test@example.com'});assert.equal(oldResult,400);
c.reportChangeCheck('rename','reviewer',false,'old frontend field returned '+oldResult);
const fixedResult=api({correo:'test@example.com'});assert.equal(fixedResult,200);
c.reportChangeCheck('rename','reviewer',true,'aligned interface returned '+fixedResult);
c.advance(c.charter.demoTiming.observationWindowSeconds);
c.closeChange('rename');

console.log('\n3. Mandatory self-audit and acceptance');
try {c.submit('api','backend',{});throw new Error('missing audit should fail');}
catch(err) {assert.match(err.message,/self-audit/);console.log('Missing self-audit rejected:',err.message);}
const input={valid:{[expectedField]:'test@example.com'},missing:{}};
const report={taskId:'api',author:'backend',codeRevision:'demo-fixture-v1',summary:'Aligned the request interface to the agreed contract',testCases:cases.map(t=>{const actual=api(input[t.id]);return {...t,actual,status:actual===t.expected?'passed':'failed',evidence:'Local fixture invocation, demo-fixture-v1'};})};
c.submit('api','backend',report);
console.table(report.testCases.map(({id,scenario,expected,actual,status})=>({id,scenario,expected,actual,status})));
for(const t of cases)c.verifyCase('api','reviewer',report.codeRevision,t.id,api(input[t.id]),'Repeated fixture invocation as simulated QA');
assert.equal(c.closeTask('api','backend').state,'closed');
console.log('Closed after verified outputs:',c.task('api').state);
console.log('\n4. Audit events:');
console.table(c.events.map(({id,type,audiences})=>({id,type,audiences:audiences.join(', ')})));
