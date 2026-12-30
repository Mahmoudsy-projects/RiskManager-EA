// Run with Node. Exercise the actual integer geometry with mocked chart dimensions.
const fs=require('fs'),assert=require('node:assert/strict')
const read=f=>fs.readFileSync(__dirname+'/'+f,'utf8')
const dock=read('Docking.mqh'), ui=read('Vertical.mqh')
let hubWidth,hubBottomLimit,attached,folded,eaLeft,eaTop,eaW,eaH,hubPad,hubHeight,hubLeft,hubTop,boxW,boxH,stepY,slotCount,headH,g_effBtnGap,dpi
const PanelTopY=29,BtnHeight=22,HubPx=n=>Math.round(n*dpi/96),MathMin=Math.min,MathMax=Math.max
const geometry=eval(dock.slice(dock.indexOf('int Bound('))
 .replace('int Bound(int v,int hi)','function Bound(v,hi)')
 .replace('void VGeometry(int rows,int savedX,int savedY)','function VGeometry(rows,savedX,savedY)')
 .replace(/\bint /g,'let ').replace(/(available|boxW|stepY)\/(3|10|4)/g,'Math.floor($1/$2)')
 .replace('(available-headH)/2','Math.floor((available-headH)/2)')
 .replace('(available-headH)/MathMax(1,stepY)','Math.floor((available-headH)/MathMax(1,stepY))')+'\nVGeometry')
let cases=0
function check(rows,sx=-1,sy=-1){
 geometry(rows,sx,sy);cases++
 const msg=JSON.stringify({dpi,hubWidth,hubBottomLimit,attached,folded,eaLeft,eaTop,eaW,eaH,hubLeft,hubTop,boxW,boxH})
 assert(hubLeft>=0&&hubTop>=0&&hubLeft+boxW<=hubWidth&&hubTop+boxH<=hubBottomLimit,msg)
 assert(!eaW||!boxW||!boxH||hubLeft+boxW<=eaLeft||hubLeft>=eaLeft+eaW||hubTop+boxH<=eaTop||hubTop>=eaTop+eaH,msg)
 if(!folded&&boxH>2) assert(slotCount>=2 && headH+Math.min(rows,slotCount)*stepY===boxH,msg)
}
for(dpi of [96,120,144,192]){
 g_effBtnGap=HubPx(4)
 for(let width of [240,340,475,720,1350])for(let height of [200,370,600,900]){
  hubWidth=width;hubBottomLimit=height
  for(folded of [true,false])for(let rows of [5,7,18,23]){
   eaLeft=eaTop=eaW=eaH=0;attached=false;check(rows)
   assert.equal(hubLeft,hubWidth-HubPx(110)-HubPx(8))
   check(rows,10,5);assert.equal(hubLeft,10)
   eaW=HubPx(110)
   for(eaLeft of [0,Math.floor((width-eaW)/2),width-eaW])for(eaTop of [0,HubPx(30),Math.floor(height/2)]){
    eaH=Math.min(height-eaTop,HubPx(220))
    attached=true;check(rows)
    if(folded&&eaTop>=HubPx(24)+HubPx(1))assert.deepEqual([hubLeft,hubTop,boxW],[eaLeft,eaTop-HubPx(24)-HubPx(1),eaW])
    if(!folded&&eaLeft>=eaW+HubPx(4)&&height-eaTop>=HubPx(200))assert.deepEqual([hubLeft,hubTop],[eaLeft-HubPx(4)-eaW,eaTop])
    attached=false;check(rows,width-eaW,10)
   }
  }
 }
}
const main=read('ExecutiveHub_v1.35.mq4'),old=read('../Hub134/ExecutiveHub_v1.34.mq4')
assert.equal(main.match(/int HubAllButtons[^]*?\n}/)[0],old.match(/int HubAllButtons[^]*?\n}/)[0])
assert(!/CancelDrawing|CancelFiboArm|DisarmLabel|OrderModify|OrderSend/.test(ui+dock))
assert(!/EventChartCustom/.test(read('Migration.mqh')))
assert.deepEqual(main.match(/^input .*/gm),old.match(/^input .*/gm))
console.log(cases+' geometry checks passed; button inventory, inputs and UI isolation checked')

// Execute the same row selection and chart-object reads with stub MQL primitives.
const TOOL_COUNT_ITEMS=12,THEME_COUNT=10,LABEL_COUNT=18,IND_COUNT=16,LabelList=Array(18).fill('x')
const IsSection=x=>String(x).startsWith('section'),GroupId=i=>'section'+i, VMaster=i=>['Indicators','Tools','Labels','Drawing','Theme'][i]
let chosen=-1
const VActive=()=>chosen
const build=eval(ui.match(/int VRows[^]*?\n}/)[0].replace(/int VRows.*\{/,'function VRows(all,rows){').replace(/\bint /g,'let ').replace('order[14]={','order=[').replace('8,4};','8,4];')+'\nVRows')
const ids=Array.from({length:64},(_,i)=>i)
const seen=new Set()
for(chosen=-1;chosen<=4;chosen++){
 const rows=[];assert.equal(build(ids,rows),[5,23,7,23,18,18][chosen+1])
 assert.deepEqual(rows.filter(x=>typeof x==='string'&&!x.startsWith('section')),[0,1,2,3,4].map(VMaster))
 rows.forEach(x=>seen.add(x))
 if(chosen===0)assert.deepEqual(rows.filter(Number.isInteger),[48,49,50,51,57,58,59,62,63,53,54,55,56,52])
 if(chosen===1)assert.deepEqual(rows.filter(Number.isInteger),[60,61])
 for(let slots=2;slots<25;slots++){
   const page=eval('(function(rows,totalRows,perPage,pageStart){let prevStart,nextStart;'+ui.slice(ui.indexOf('if(perPage==1)'),ui.indexOf('int x=hubLeft+hubPad')).replace('int starts[81]','let starts=[]').replaceAll('int ','let ')+'return [rows.slice(pageStart,starts[current+1]),nextStart,prevStart]})')
   let at=0,seenRows=[],last=0
   do{
     let [part,next,prev]=page([...rows],rows.length,rows.length>slots?slots-1:rows.length,at)
     if(at)assert.equal(prev,last)
     assert(!IsSection(part.at(-1)));seenRows.push(...part);last=at;at=next
   }while(at&&seenRows.length<=rows.length)
   assert.deepEqual(seenRows,slots===2?rows.filter(x=>!IsSection(x)):rows)
 }
}
assert.equal(seen.size,69)
const AUTO_DOCK=0,FREE_FLOAT=1
let missingFrames=0,HubPositionMode=0,hubChartH=650
const rects={}
const ReadRect=(name)=>rects[name]
const readEA=eval(dock.match(/bool ReadEaBounds[^]*?\n}/)[0].replace('bool ReadEaBounds','function ReadEaBounds')
 .replace(/ReadRect\(("[^"]+"),([a-z,]+)\)/g,'(ReadRect($1) && ([$2]=ReadRect($1)))')
 .replace(/\b(int|bool) /g,'let ')+'\nReadEaBounds')
eaW=0;hubWidth=860;folded=true;dpi=96;g_effBtnGap=4
readEA();check(20);assert.deepEqual([hubLeft,hubTop],[742,29])
rects.RM9_TITLEBAR=[720,25,110,68];rects.RM9_BG=[720,93,110,200];rects.RM9_COMPACT=[0,620,860,30]
readEA();check(20);assert.deepEqual([hubLeft,hubTop,boxW,boxH,eaH],[720,0,110,24,268])
folded=false;check(20);assert.deepEqual([hubLeft,hubTop],[606,25])
rects.RM9_TITLEBAR=[0,25,110,42];delete rects.RM9_BG
readEA();check(20);assert.deepEqual([hubLeft,hubTop,eaH],[114,25,42])
HubPositionMode=FREE_FLOAT;readEA();check(20,400,40);assert.equal(hubLeft,400)
HubPositionMode=AUTO_DOCK;readEA();delete rects.RM9_TITLEBAR;delete rects.RM9_COMPACT
readEA();readEA();assert(attached);readEA();assert(!attached)
check(20,400,40);assert.equal(hubLeft,400)
assert.equal(read('Levels.mqh'),read('../Hub129/Levels.mqh'))
assert.equal(read('RM_News.mqh'),read('../Hub129/RM_News.mqh'))
assert.equal(main.match(/int OnCalculate\([^]*?\n}/)[0],old.match(/int OnCalculate\([^]*?\n}/)[0])
console.log('All 69 control slots, navigation, attach/recreate/remove, free position, OnCalculate and unchanged tool modules passed')

assert(!ui.includes('Hub130Group'))
assert(ui.match(/void VInit[^]*?\n}/)[0].includes('VHome();'))
let toolsOpen,gIndicatorsMinimized,gLabelsMinimized,gDrawMinimized,gThemeMinimized,pageStart,foldedFlag
let hubTouch=0;const GetTickCount=()=>123;
let toggleCode=ui.match(/void VToggle[^]*?\n}/)[0].split('GlobalVariableSet')[0]+'}'
const actions=eval((ui.slice(ui.indexOf('void VCategory'),ui.indexOf('uint hubTouch'))+toggleCode).replaceAll('void ','function ').replace('int active','active')+';({VCategory,VToggle})')
for(let c=0;c<5;c++){
 folded=false;pageStart=4;actions.VCategory(c);actions.VToggle();actions.VToggle()
 assert.equal(folded,false);assert.equal(pageStart,0)
 assert(!toolsOpen&&gIndicatorsMinimized&&gLabelsMinimized&&gDrawMinimized&&gThemeMinimized)
}
console.log('Home reset passed for all five categories')

// Exercise the actual pointer queue and rectangle branch with stub chart primitives.
const pointer=read('PointerPreview.mqh')
const CLICK_WAIT_SECOND=2,MODE_FILL_A=1,MODE_FILL_B=2,MODE_FILL_C=3,MODE_FILL_D=4,MODE_HOLLOW_A=5,MODE_HOLLOW_B=6
let clickState=2,drawMode,dragKey='',armedLabel='',g_fiboArmedRR=false,g_fiboArmedMeasure=false
const firstTime=3,firstPrice=4,PREVIEW_NAME='rect',EventKillTimer=()=>{},EventSetMillisecondTimer=()=>true
let paints=[],redraws=0,exists=false
const UpdatePreview=(...p)=>{exists=true;paints.push(p)},ObjectFind=()=>exists?0:-1,ChartRedraw=()=>redraws++
const ObjectMove=(chart,name,i,x,y)=>{assert.equal(i,1);if(exists)paints.push([3,4,x,y]);return exists}
const queue=eval(pointer.split('   bool label=')[0].replace(/(bool|void) (\w+)\(/g,'function $2(').replace('int x,int y','x,y').replace(/\b(bool|int|datetime|double) /g,'let ').replace(/if\(!ChartXYToTimePrice.*return;/,'stamp=x;price=y;')+'};({StartPreviewClock,QueuePreview,PumpPreview,ResetPreviewFrame,RectPreviewActive})')
for(drawMode=1;drawMode<=6;drawMode++){
 clickState=2;exists=false;paints=[];redraws=0;queue.StartPreviewClock()
 for(let x=0;x<100;x++)queue.QueuePreview(x,12)
 queue.PumpPreview();assert.deepEqual(paints,[[3,4,99,12]])
 for(let x of [99,100,101]){if(x===101)exists=false;queue.QueuePreview(x,12);queue.PumpPreview()}
 assert.equal(redraws,3);assert.deepEqual(paints.at(-1),[3,4,101,12])
 queue.QueuePreview(200,30);queue.ResetPreviewFrame();clickState=0;queue.PumpPreview();assert.equal(redraws,3)
}
assert.equal(main.slice(main.indexOf('else if(clickState == CLICK_WAIT_SECOND)')).split('void CancelDrawing()')[0],old.slice(old.indexOf('else if(clickState == CLICK_WAIT_SECOND)')).split('void CancelDrawing()')[0])
assert.equal(main.slice(main.indexOf('void FinalizeRectangle(')),old.slice(old.indexOf('void FinalizeRectangle(')))
console.log('Six rectangle modes passed queue, idle, recovery, cancel and finalizer checks')

let clock=0
const runIdle=eval('(function(){const GetTickCount=()=>clock;let folded=false,hubTouch=0;function VToggle(){folded=!folded}'+ui.match(/void CheckHubIdle[^]*?\n}/)[0].replace('void ','function ')+';return (now,touch)=>{clock=now;hubTouch=touch;CheckHubIdle();return folded}})()')
assert.equal(runIdle(59999,0),false)
assert.equal(runIdle(60000,1),false)
assert.equal(runIdle(60001,1),true)
assert.equal(runIdle(120002,1),true)
console.log('Idle boundary, reset and no repeated toggle passed')
