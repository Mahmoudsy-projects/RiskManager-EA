// Run with node Compact/verify.cjs. Static source checks only.
const fs=require('fs'), assert=require('assert/strict'), path=require('path');
process.chdir(path.join(__dirname,'..'));
const read=f=>fs.readFileSync(f,'utf8'),base='MT4/RiskManager_EA/';
const code=s=>s.replace(/\/\/[^\n]*/g,'').replace(/\s+/g,'');
const orders=s=>[...code(s).matchAll(/Order(?:Send|Close|Modify|Delete|CloseBy)\([^;]*;/g)].map(m=>m[0]);
const body=(s,n)=>code(s.match(new RegExp('(?:void|bool|int|datetime|double) '+n+'\\([\\s\\S]*?\\n}'))[0]);
for(const v of [114,115]){
 const d='Compact/EA'+v+'/',main=read(d+'RiskManager_EA_v'+v+'.mq4'),original=read(base+'RiskManager_EA_v112.mq4');
 let same=0;
 for(const f of fs.readdirSync(base).filter(n=>n.endsWith('.mqh'))){
  const before=read(base+f),after=read(d+f);
  assert.deepEqual(orders(after),orders(before),f);
  if(!['RM_Dashboard.mqh','RM_TradeExecution.mqh','RM_Tools.mqh'].includes(f)){assert.equal(after,before,f);same++}
 }
 assert.deepEqual(orders(main),orders(original));
 assert.equal(body(main,'RM_OnTickImpl'),body(original,'RM_OnTickImpl'));
 for(const f of ['Compact.mqh','Position.mqh','ReportWindow.mqh',...(v===115?['ChartTags.mqh']:[])])assert.equal(orders(read(d+f)).length,0);
 assert.equal(body(read(d+'RM_Dashboard.mqh'),'UpdateReportsDisplay').split('ObjectFind')[1],body(read(base+'RM_Dashboard.mqh'),'UpdateReportsDisplay').split('ObjectFind')[1]);
 if(v===115)assert.equal((main.match(/if\(!DirectSaveAllowed\(\)\) return;/g)||[]).length,4);
 console.log(v,same,'identical headers, order calls, tick and report checks passed');
}
for(const v of [124,125]){
 const t=read('Compact/Hub'+v+'/Levels.mqh');
 for(const n of ['UpdateDailyHL','UpdateWeeklyHL','UpdateMonthlyHL','CreateFiboRMultiple','CreateFiboMeasureMove','SessionLevel_BuildWindows','KeyTime_CalculateTime','UpdateKeyTimeWindow','BuildSessionWindows'])assert.equal(body(t,n),body(read(base+'RM_Tools.mqh'),n),n);
 console.log(v,'nine migrated function comparisons passed');
}
let count=0;
for(const dpi of [96,120,144,192])for(const scale of [80,90,100])for(const [w,h] of [[800,480],[1280,720],[1920,1080],[3840,2160]]){
 const sc=x=>Math.round(x*Math.min(scale*dpi/9600,Math.max(.5,Math.min(h/470,w/130))));
 let step=sc(28)+sc(4),baseY=sc(68)+sc(4)+2*step+2*(sc(42)+sc(4));
 assert(baseY+sc(18)+5*step+sc(30)<=h);
 assert(sc(68)+sc(4)+7*step+sc(30)<=h);
 assert(sc(110)+sc(300)+sc(4)<=w);
 assert(sc(17)*2<=sc(42));count++;
}
console.log(count,'nominal geometry cases passed');
