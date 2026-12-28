// Run with node Compact/verify.cjs. Static source checks only.
const fs=require('fs'), assert=require('assert/strict'), path=require('path');
process.chdir(path.join(__dirname,'..'));
const read=f=>fs.readFileSync(f,'utf8'),base='MT4/RiskManager_EA/';
const code=s=>s.replace(/\/\/[^\n]*/g,'').replace(/\s+/g,'');
const orders=s=>[...code(s).matchAll(/Order(?:Send|Close|Modify|Delete|CloseBy)\([^;]*;/g)].map(m=>m[0]);
const body=(s,n)=>code(s.match(new RegExp('(?:void|bool|int|datetime|double) '+n+'\\([\\s\\S]*?\\n}'))[0]);
for(const v of [114,115,116]){
 const d='Compact/EA'+v+'/',main=read(d+'RiskManager_EA_v'+v+'.mq4'),original=read(base+'RiskManager_EA_v112.mq4');
 let same=0;
 for(const f of fs.readdirSync(base).filter(n=>n.endsWith('.mqh'))){
  const before=read(base+f),after=read(d+f);
  assert.deepEqual(orders(after),orders(before),f);
  if(!['RM_Dashboard.mqh','RM_TradeExecution.mqh','RM_Tools.mqh'].includes(f)){assert.equal(after,before,f);same++}
 }
 assert.deepEqual(orders(main),orders(original));
 assert.equal(body(main,'RM_OnTickImpl'),body(original,'RM_OnTickImpl'));
 for(const f of ['Compact.mqh','Position.mqh','ReportWindow.mqh',...(v>=115?['ChartTags.mqh']:[])])assert.equal(orders(read(d+f)).length,0);
 assert.equal(body(read(d+'RM_Dashboard.mqh'),'UpdateReportsDisplay').split('ObjectFind')[1],body(read(base+'RM_Dashboard.mqh'),'UpdateReportsDisplay').split('ObjectFind')[1]);
 if(v>=115)assert.equal((main.match(/if\(!DirectSaveAllowed\(\)\) return;/g)||[]).length,4);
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

const hub=read('Compact/Hub126/ExecutiveHub_v1.26.mq4');
const migration=read('Compact/Hub126/Migration.mqh');
const levels=read('Compact/Hub126/Levels.mqh');
const tools=read(base+'RM_Tools.mqh');
for(const n of ['UpdateDailyHL','UpdateWeeklyHL','UpdateMonthlyHL','KeyTime_CalculateTime','UpdateKeyTimeWindow','SessionLevel_GetHL','SessionLevel_ComputeServerTime','KeyTime_GetLine'])assert.equal(body(levels,n),body(tools,n),n);
for(const n of ['CreateFiboRMultiple','CreateFiboMeasureMove']){
 const normal=s=>body(s,n).replaceAll('!isPreview);','true);').replace('if(!isPreview)ChartRedraw();','ChartRedraw();');
 assert.equal(normal(levels),normal(tools));
}
assert(migration.includes('ObjectMove(0,preview,1,dt,price)'));
assert(!migration.includes('CHARTEVENT_CHART_CHANGE'));
assert(!body(hub,'UsableChartWidth').includes('RM9'));
assert.equal((hub.match(/BTN_EMA240, PFX\+"BTN_HLDAILY"/g)||[]).length,3);
assert.equal((hub.match(/BTN_DASH, PFX\+"BTN_HLDAILY"/g)||[]).length,0);
const avoid=hub.match(/void AvoidEa[^]*?\n}/)[0].replace('void AvoidEa','function AvoidEa').replace(/int (header|rows|gaps)/g,'$1').replaceAll('int ','let ');
const place=new Function('hubWidth','hubBottomLimit','eaLeft','eaTop','eaW','eaH','hubLeft','hubTop','width', 'const HubPx=x=>x,hubPad=4,hubHeight=22,PanelContentWidth=()=>width;'+avoid+';AvoidEa(16,2,4);return [hubLeft-4,hubTop-20]');
let cases=0;
for(const w of [680,960,1280,1920])for(const x of [0,120,300,w-110])for(const y of [0,30,180,450])for(const width of [244,Math.min(800,w-8)]){
 const [left,top]=place(w,900,x,y,110,400,4,30,width);
 assert(left>=0 && top>=0 && left+width+8<=w && top+68<=900);
 assert(left+width+8<=x || left>=x+110 || top+68<=y || top>=y+400);
 cases++;
}
console.log('Hub 126: 10 calculation/drawing checks, Ind routing and',cases,'placement cases passed');
