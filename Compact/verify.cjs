// Run with node Compact/verify.cjs. Static source checks only.
const fs=require('fs'), assert=require('assert/strict'), path=require('path');
process.chdir(path.join(__dirname,'..'));
const read=f=>fs.readFileSync(f,'utf8'),base='MT4/RiskManager_EA/';
const code=s=>s.replace(/\/\/[^\n]*/g,'').replace(/\s+/g,'');
const orders=s=>[...code(s).matchAll(/Order(?:Send|Close|Modify|Delete|CloseBy)\([^;]*;/g)].map(m=>m[0]);
const body=(s,n)=>code(s.match(new RegExp('(?:void|bool|int|datetime|double) '+n+'\\([\\s\\S]*?\\n}'))[0]);
for(const v of [114,115,116,117]){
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

const h127=read('Compact/Hub127/ExecutiveHub_v1.27.mq4');
const q127=read('Compact/Hub127/PointerPreview.mqh');
const levels127=read('Compact/Hub127/Levels.mqh');
for(const f of ['CreateFiboRMultiple','CreateFiboMeasureMove'])assert.equal(body(levels127,f),body(levels,f));
assert.equal(body(h127,'PlaceLabel'),body(hub,'PlaceLabel'));
for(const f of ['Position.mqh','RM_News.mqh','RM_SessionTime.mqh'])assert.equal(read('Compact/Hub127/'+f),read('Compact/Hub126/'+f));
assert(!h127.includes('lastLabelMoveMs'));
assert(h127.includes('name == LABEL_PREVIEW_NAME ||'));
const queueCode=q127.match(/void QueuePreview[^]*?\n}/)[0].replace('void QueuePreview(int x,int y)','function QueuePreview(x,y)');
const resetCode=q127.match(/void ResetPreviewFrame[^]*?\n}/)[0].replace('void ResetPreviewFrame','function ResetPreviewFrame');
new Function('assert', 'let previewX,previewY,previewDirty,previewReady,hintReady,paintedTime,paintedPrice,previewFast=true;'+queueCode+resetCode+
 'for(let i=0;i<10000;i++)QueuePreview(i,i+5);assert(previewDirty && previewX===9999 && previewY===10004);ResetPreviewFrame();assert(!previewDirty && !previewReady);')(assert);
console.log('Hub 127: final geometry, label placement, pointer coalescing and cancellation checks passed');

const drag128=read('Compact/Hub128/Position.mqh');
const capture=drag128.match(/void CaptureDrag[^]*?\n}/)[0].replace('void CaptureDrag(int x,int y)','function capture(x,y)').replace('int oldX','let oldX').replaceAll('MathMax','Math.max').replaceAll('MathMin','Math.min');
new Function('assert','let dragX=0,dragY=0,dragDX=9,dragDY=6,dragMaxX=600,dragMaxY=400,dragDirty=false,outlineReady=true;'+capture+
 'for(let i=0;i<10000;i++)capture(i,i);assert(dragDirty && dragX===600 && dragY===400);capture(-1,-2);assert(dragX===0 && dragY===0);capture(352,216);assert(dragX===343 && dragY===210);dragDirty=false;capture(352,216);assert(!dragDirty);')(assert);
assert(!body(drag128,'PaintDragFrame').includes('ObjectFind'));
assert(body(drag128,'EndMove').includes('CHART_MOUSE_SCROLL,scrollBefore'));
for(const file of ['Migration.mqh','Levels.mqh','RM_News.mqh','RM_SessionTime.mqh'])assert.equal(read('Compact/Hub128/'+file),read('Compact/Hub127/'+file));
console.log('Hub 128: drag sampling, bounds, unchanged position and dependency comparisons passed');

const tools117=read('Compact/EA117/RM_Tools.mqh');
const filterSrc=tools117.match(/bool IsHubPanelPart[^]*?\n}/)[0].replace('bool IsHubPanelPart(string name)','function isPanel(name)');
const isPanel=new Function('StringFind',filterSrc+';return isPanel')((s,t)=>s.indexOf(t));
assert(body(tools117,'ToggleHideObjects').includes('IsHubPanelPart(nm)'));
const hub128=read('Compact/Hub128/ExecutiveHub_v1.28.mq4');
const parts=[...hub128.matchAll(/^#define BTN_\w+\s+PFX\+"([^"]+)"/gm)].map(m=>'DrawPanel_'+m[1]);
assert(parts.length>=25);
parts.push('DrawPanel_Btn_Grip','DrawPanel_Btn_Reset','DrawPanel_Btn_Theme_1','DrawPanel_LblBtn_17','DrawPanel_BTN_HLDAILY','DrawPanel_BTN_FIBRMULT');
for(const n of parts){assert(isPanel(n),n);assert(isPanel(n+'_SH'),n)}
assert(isPanel('DrawPanel_HubBg') && isPanel('RMDrag_Hub2'));
for(const n of ['DrawPanel_Lbl_test','DrawPanel_Path_1','DrawPanel_Line_1','DrawPanel_Range_1','RMH124LN_FIBO_RMULT_1','Trendline'])assert(!isPanel(n),n);
console.log('EA 117: Hub panel and shadow exclusions, drawing visibility filter passed');
