#include <Canvas/Canvas.mqh>

const int VP_PriceRows=24;
input int VP_BracketMinutes=30;
const double VP_ValueAreaPct=70;
const int VP_WidthPct=30;
const int VP_MaxMinutes=43200;
const int VP_PanelTop=35;
input color VP_UpTint=C'32,187,196';
input color VP_DownTint=C'221,86,135';
// Fixed ranges use closed bars. The same price grid is shared by all profiles.
struct VP_Profile {
   double bin[],up[];
   int peak,lower,upper;
   double total;
};
VP_Profile VP_legacy,VP_minute,VP_tpo;
double VP_basePrice,VP_ceilingPrice,VP_step;
int VP_rows,VP_gridRows;
double VP_area;
int VP_Bin(double p){return MathMax(0,MathMin(VP_rows-1,(int)MathFloor((p-VP_basePrice)/VP_step)));}
double VP_Mid(int b){return VP_basePrice+(b+0.5)*VP_step;}
void VP_ResetBins(VP_Profile &a){
   ArrayResize(a.bin,VP_rows); ArrayInitialize(a.bin,0.0);ArrayResize(a.up,VP_rows);ArrayInitialize(a.up,0.0);
   a.peak=0;a.total=0;
}
void VP_Summarize(VP_Profile &a){
   a.total=0;a.peak=0;
   for(int b=0;b<VP_rows;b++){
      a.total+=a.bin[b];
      if(a.bin[b]>a.bin[a.peak])a.peak=b;
   }
   a.lower=a.peak;a.upper=a.peak;
   double sum=a.bin[a.peak];
   while(sum<a.total*VP_area/100.0 && (a.lower>0||a.upper<VP_rows-1)){
      double l=a.lower>0?a.bin[a.lower-1]:-1;
      double r=a.upper<VP_rows-1?a.bin[a.upper+1]:-1;
      if(r>l){a.upper++;sum+=r;}
      else {a.lower--;sum+=l;}
   }
}
bool VP_Baseline(MqlRates &bars[]){
   int n=ArraySize(bars);if(n<3)return false;
   VP_basePrice=bars[0].low;VP_ceilingPrice=bars[0].high;
   for(int i=0;i<n;i++){
      if(bars[i].tick_volume<=0 || bars[i].high<bars[i].low)return false;
      VP_basePrice=MathMin(VP_basePrice,bars[i].low);
      VP_ceilingPrice=MathMax(VP_ceilingPrice,bars[i].high);
   }
   if(VP_ceilingPrice<=VP_basePrice)return false;
   VP_rows=VP_gridRows;VP_step=(VP_ceilingPrice-VP_basePrice)/VP_rows;
   VP_ResetBins(VP_legacy);
   for(int i=0;i<n;i++){
      int lo=VP_Bin(bars[i].low),hi=VP_Bin(bars[i].high);
      double part=(double)bars[i].tick_volume/(hi-lo+1);
      for(int b=lo;b<=hi;b++){VP_legacy.bin[b]+=part;if(bars[i].close>=bars[i].open)VP_legacy.up[b]+=part;}
   }
   VP_Summarize(VP_legacy);
   return true;
}
// Accept a tick-count discrepancy only for a complete VP_minute grid with matching extremes.
string VP_issue="";
int VP_different=0;
bool VP_Reject(string why,datetime t){
   VP_issue=why+" "+TimeToString(t,TIME_DATE|TIME_MINUTES);return false;
}
bool VP_Covered(MqlRates &bars[],MqlRates &m[],int seconds){
   VP_issue="";VP_different=0;
   int k=0,n=ArraySize(m);
   for(int i=0;i<ArraySize(bars);i++){
      datetime t=bars[i].time;
      if(k>=n||m[k].time>=t+seconds)return VP_Reject("Missing M1",t);
      if(m[k].time<t)return VP_Reject("Extra M1",m[k].time);
      double hi=m[k].high,lo=m[k].low;long ticks=0;int start=k;
      while(k<n && m[k].time<t+seconds){
         if(m[k].tick_volume<=0||m[k].low>m[k].high||m[k].time%60!=0||(k>0&&m[k].time<=m[k-1].time))return VP_Reject("Invalid M1",m[k].time);
         ticks+=m[k].tick_volume;hi=MathMax(hi,m[k].high);lo=MathMin(lo,m[k].low);k++;
      }
      bool price=MathAbs(hi-bars[i].high)>Point*0.1 || MathAbs(lo-bars[i].low)>Point*0.1;
      if((price||ticks!=bars[i].tick_volume)&&(k-start)*60!=seconds)return VP_Reject("M1 gap",t);
      if(price)return VP_Reject("High/Low diff",t);
      if(ticks!=bars[i].tick_volume)VP_different++;
   }
   if(k<n)return VP_Reject("Extra M1",m[k].time);
   return n>0;
}
void VP_Detailed(MqlRates &m[]){
   VP_ResetBins(VP_minute);VP_ResetBins(VP_tpo);
   long seen[];ArrayResize(seen,VP_rows);ArrayInitialize(seen,-1);
   for(int i=0;i<ArraySize(m);i++){
      double low=m[i].low,high=m[i].high,span=high-low;
      long block=(long)m[i].time/(60*VP_BracketMinutes);
      int lo=VP_Bin(low),hi=VP_Bin(high);
      for(int b=lo;b<=hi;b++){
         double edge=VP_basePrice+b*VP_step;
         double overlap=MathMin(high,edge+VP_step)-MathMax(low,edge);
         if(span>0 && overlap<=VP_step*1e-9)continue;
         double part=m[i].tick_volume*(span>0?overlap/span:1.0);
         VP_minute.bin[b]+=part;if(m[i].close>=m[i].open)VP_minute.up[b]+=part;
         if(seen[b]!=block){VP_tpo.bin[b]++;seen[b]=block;}
      }
   }
   VP_Summarize(VP_minute);VP_Summarize(VP_tpo);
}
// Most prominent interior trough between two populated peaks, never a tail.
int VP_Valley(VP_Profile &a){
   double best=0;int at=-1;
   for(int i=2;i<VP_rows-2;i++){
      if(a.bin[i]>a.bin[i-1]||a.bin[i]>a.bin[i+1])continue;
      double l=0,r=0;
      for(int k=0;k<i;k++)l=MathMax(l,a.bin[k]);
      for(int k=i+1;k<VP_rows;k++)r=MathMax(r,a.bin[k]);
      double height=MathMin(l,r);
      if(height<0.25*a.bin[a.peak]||a.bin[i]>height*0.65)continue;
      if(height-a.bin[i]>best){best=height-a.bin[i];at=i;}
   }
   return at;
}



struct VP_RangeData{
   datetime from,until;
   double low,unit,va;
   int bins,width,retries,diff;
   bool extend,vp,tp,vaLines,hist,nodes,useM1,available,localTpo;
   string note;
   VP_Profile hub,m1,timeProfile;
};
VP_RangeData VP_slot[3];
CCanvas VP_canvas[3];
int VP_cw[3],VP_ch[3];
string VP_prefix="EHVP138_",VP_notice="";
int VP_active=0,VP_picking=0;
bool VP_folded=false,VP_dirty=false;
uint VP_guard=0,VP_lastTry=0;
datetime VP_anchor=0;
double VP_scale=1;
string VP_Tag(int i){return VP_prefix+"P"+(string)i+"_";}
void VP_Defaults(VP_RangeData &r){
   r.from=0;r.until=0;r.retries=0;r.va=VP_ValueAreaPct;r.bins=VP_PriceRows;r.width=VP_WidthPct;
   r.extend=false;r.vp=true;r.vaLines=true;r.hist=true;r.tp=false;r.nodes=false;
   r.useM1=false;r.available=false;r.localTpo=false;r.diff=0;r.note="";
}
void VP_CopyProfile(VP_Profile &out,VP_Profile &src){
   ArrayResize(out.bin,VP_rows);ArrayResize(out.up,VP_rows);
   ArrayCopy(out.bin,src.bin);ArrayCopy(out.up,src.up);
   out.total=src.total;out.peak=src.peak;out.upper=src.upper;out.lower=src.lower;
}
double VP_At(VP_RangeData &r,int b){return r.low+(b+0.5)*r.unit;}
int VP_S(int v){return (int)MathRound(v*VP_scale);}
int VP_Width(){return (int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS);}
int VP_Height(){return (int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);}
string VP_Price(double v){return DoubleToString(v,Digits);}
void VP_Button(string key,string text,int x,int y,int w,color bg,string hint=""){
   string n=VP_prefix+key;
   if(ObjectFind(0,n)<0)ObjectCreate(0,n,OBJ_BUTTON,0,0,0);
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,n,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,n,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,n,OBJPROP_YSIZE,VP_S(22));
   ObjectSetInteger(0,n,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,n,OBJPROP_BORDER_COLOR,C'81,92,106');
   ObjectSetInteger(0,n,OBJPROP_COLOR,clrWhite);
   ObjectSetInteger(0,n,OBJPROP_FONTSIZE,8);
   ObjectSetInteger(0,n,OBJPROP_STATE,false);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,n,OBJPROP_ZORDER,9000);
   ObjectSetString(0,n,OBJPROP_FONT,"Arial Bold");
   ObjectSetString(0,n,OBJPROP_TEXT,text);
   ObjectSetString(0,n,OBJPROP_TOOLTIP,hint==""?text:hint);
}

color VP_dark=C'48,59,72',VP_teal=C'6,119,130',VP_off=C'74,82,92';
void VP_SwitchBtn(string key,string title,bool state,int x,int y,int w){
   VP_Button(key,title+(state?" ON":" OFF"),x,y,w,state?VP_teal:VP_off);
}
void VP_Adjust(string key,string title,int x,int y,int w){
   int a=VP_S(23);
   VP_Button(key+"-", "-",x,y,a,VP_dark);
   VP_Button(key,title,x+a,y,w-2*a,VP_off);
   VP_Button(key+"+", "+",x+w-a,y,a,VP_dark);
}
void VP_Panel(VP_RangeData &r){
   if(!pocActive)return;
   int x=VP_S(8),y=VP_S(VP_PanelTop),w=MathMin(VP_S(288),VP_Width()-2*x),h=VP_S(23);
   if(w<VP_S(160))return;
   int b=w/3;
   VP_Button("Fold",VP_folded?"VOLUME PROFILE   +":"VOLUME PROFILE   -",x,y,VP_folded?VP_S(152):w,VP_dark);
   if(VP_folded){ChartRedraw();return;}
   y+=h;
   for(int i=0;i<3;i++)VP_Button("Slot"+(string)i,"P"+(string)(i+1)+(VP_slot[i].from>0?"  *":"  +"),x+i*b,y,b,VP_active==i?VP_teal:VP_dark);
   y+=h;
   VP_Button("Range",VP_picking?"Cancel":"Set Range",x,y,b,VP_picking?clrSaddleBrown:VP_teal);
   VP_Button("Refresh","Refresh",x+b,y,b,VP_dark);
   VP_Button("Clear","Clear P"+(string)(VP_active+1),x+2*b,y,b,VP_dark);
   y+=h;
   VP_Button("Source",r.useM1?(r.available?(r.diff>0?"M1*":"M1"):r.from>0?"M1 > Hub":"M1"):"Hub",x,y,b,clrSteelBlue,"Click to switch Hub / M1");
   VP_SwitchBtn("VP","VPOC",r.vp,x+b,y,b);
   VP_SwitchBtn("TP",r.localTpo?"TPO*":"TPO",r.tp,x+2*b,y,b);
   y+=h;
   VP_SwitchBtn("VA","VA",r.vaLines,x,y,b);
   VP_SwitchBtn("Hist","Bars",r.hist,x+b,y,b);
   VP_SwitchBtn("Nodes","Nodes",r.nodes,x+2*b,y,b);
   y+=h;
   VP_SwitchBtn("Extend","Extend",r.extend,x,y,w);y+=h;
   VP_Adjust("Rows","Rows "+(string)r.bins,x,y,w/2);
   VP_Adjust("Width","W "+(string)r.width+"%",x+w/2,y,w/2);
   y+=h;
   VP_Adjust("Area","VA "+DoubleToString(r.va,0)+"%",x,y,w/2);
   bool use=r.available&&r.useM1;
   string value=r.from>0?VP_Price(VP_At(r,use?r.m1.peak:r.hub.peak)):"--";
   VP_Button("Price",(use?"M1 ":"Hub ")+value,x+w/2,y,w/2,clrSteelBlue);
   y+=h;
   string msg=r.from==0?"Set Range: select two closed candles":r.note;
   if(r.tp && (r.available||r.localTpo) && r.from>0)msg="TPO "+VP_Price(VP_At(r,r.timeProfile.peak))+" | "+msg;
   if(VP_notice!="")msg=VP_notice;
   VP_Button("Status",msg,x,y,w,VP_notice!=""||r.retries>0?clrSaddleBrown:VP_dark);
   ChartRedraw();
}
void VP_Panel(){VP_Panel(VP_slot[VP_active]);}
void VP_Drop(int i){
   if(VP_cw[i]>0)VP_canvas[i].Destroy();
   VP_cw[i]=0;VP_ch[i]=0;
}
void VP_Mark(int i,string key,datetime t){
   string n=VP_Tag(i)+"L"+key;
   ObjectCreate(0,n,OBJ_VLINE,0,t,0);
   ObjectSetInteger(0,n,OBJPROP_STYLE,STYLE_DOT);
   ObjectSetInteger(0,n,OBJPROP_COLOR,clrSlateGray);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,true);
   ObjectSetInteger(0,n,OBJPROP_SELECTED,true);
   ObjectSetString(0,n,OBJPROP_TOOLTIP,"Drag "+key+" | P"+(string)(i+1));
}
void VP_Level(int i,string key,double p,color c,int style,int thick){
   string n=VP_Tag(i)+"L"+key;
   ObjectCreate(0,n,OBJ_TREND,0,VP_slot[i].from,p,VP_slot[i].until,p);
   ObjectSetInteger(0,n,OBJPROP_RAY_RIGHT,VP_slot[i].extend);
   ObjectSetInteger(0,n,OBJPROP_COLOR,c);ObjectSetInteger(0,n,OBJPROP_WIDTH,thick);
   ObjectSetInteger(0,n,OBJPROP_STYLE,style);ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   ObjectSetString(0,n,OBJPROP_TOOLTIP,"P"+(string)(i+1)+" "+key+" "+VP_Price(p));
}
void VP_Levels(int i,VP_RangeData &r,VP_Profile &a){
   VP_rows=r.bins;VP_area=r.va;VP_Summarize(a);
   if(r.vp)VP_Level(i,"VPOC",VP_At(r,a.peak),clrDodgerBlue,STYLE_SOLID,2);
   if(r.tp&&(r.available||r.localTpo)){
      bool same=r.vp&&a.peak==r.timeProfile.peak;
      VP_Level(i,"TPOC",VP_At(r,r.timeProfile.peak),clrOrange,same?STYLE_DASH:STYLE_SOLID,same?1:2);
   }
   if(r.vaLines){
      VP_Level(i,"VAH",r.low+(a.upper+1)*r.unit,clrSteelBlue,STYLE_DASH,1);
      VP_Level(i,"VAL",r.low+a.lower*r.unit,clrSteelBlue,STYLE_DASH,1);
   }
   if(!r.nodes)return;
   int v=VP_Valley(a),node=-1;
   for(int b=1;b<VP_rows-1;b++)
      if(MathAbs(b-a.peak)>=MathMax(3,VP_rows/12)&&a.bin[b]>a.bin[b-1]&&a.bin[b]>=a.bin[b+1]&&a.bin[b]>=a.bin[a.peak]*0.35&&(node<0||a.bin[b]>a.bin[node]))node=b;
   if(v>=0)VP_Level(i,"LVN",VP_At(r,v),clrOrchid,STYLE_DOT,1);
   if(node>=0)VP_Level(i,"HVN",VP_At(r,node),clrSilver,STYLE_DOT,1);
}
void VP_Redraw(int i){
   ObjectsDeleteAll(0,VP_Tag(i)+"L");
   if(VP_slot[i].from>0){
      if(i==VP_active){VP_Mark(i,"Start",VP_slot[i].from);VP_Mark(i,"End",VP_slot[i].until);}
      if(VP_slot[i].useM1&&VP_slot[i].available)VP_Levels(i,VP_slot[i],VP_slot[i].m1);
      else VP_Levels(i,VP_slot[i],VP_slot[i].hub);
   }
   VP_dirty=true;
}
void VP_DrawBins(int i,VP_RangeData &r,VP_Profile &a,int left,int full,int h,double top,double ratio){
   int origin=MathMax(0,left),w=MathMin(VP_Width(),left+full)-origin;
   if(w<1||h<1){VP_Drop(i);return;}
   string n=VP_Tag(i)+"Bars";
   if(VP_cw[i]!=w||VP_ch[i]!=h)VP_Drop(i);
   if(VP_cw[i]==0){
      if(!VP_canvas[i].CreateBitmapLabel(0,0,n,origin,0,w,h,COLOR_FORMAT_ARGB_NORMALIZE))return;
      VP_cw[i]=w;VP_ch[i]=h;
      ObjectSetInteger(0,n,OBJPROP_BACK,true);ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
      ObjectSetString(0,n,OBJPROP_TOOLTIP,"\n");
   }
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,origin);
   VP_canvas[i].Erase(0);
   for(int b=0;b<r.bins;b++){
      if(a.bin[b]<=0)continue;
      int y=(int)MathRound((top-r.low-(b+1)*r.unit)*ratio);
      int bottom=(int)MathRound((top-r.low-b*r.unit)*ratio);
      if(bottom<0||y>=h)continue;
      bottom=MathMin(h-1,MathMax(y,bottom-2));y=MathMax(0,y);
      int x=left-origin;
      int len=MathMax(1,(int)MathRound(full*a.bin[b]/a.bin[a.peak]));
      int split=x+(int)MathRound(len*a.up[b]/a.bin[b]),end=x+len;
      uchar alpha=(uchar)(r.vaLines&&(b<a.lower||b>a.upper)?65:155);
      if(split>0&&split>x)VP_canvas[i].FillRectangle(MathMax(x,0),y,MathMin(w,split)-1,bottom,ColorToARGB(VP_UpTint,alpha));
      if(end>0&&split<end&&split<w)VP_canvas[i].FillRectangle(MathMax(0,split),y,MathMin(w,end)-1,bottom,ColorToARGB(VP_DownTint,alpha));
   }
   VP_canvas[i].Update(false);
}
void VP_Paint(){
   VP_dirty=false;
   int h=VP_Height();double top=WindowPriceMax(0),bottom=WindowPriceMin(0);
   for(int i=0;i<3;i++){
      if(VP_slot[i].from==0||!VP_slot[i].hist){VP_Drop(i);continue;}
      int x=0,end=0,y=0;
      if(h<1||top<=bottom||!ChartTimePriceToXY(0,0,VP_slot[i].from,top,x,y)||!ChartTimePriceToXY(0,0,VP_slot[i].until,top,end,y)){
         VP_Drop(i);continue;
      }
      int full=MathMax(1,(int)MathRound((end-x)*VP_slot[i].width/100.0));
      if(VP_slot[i].useM1&&VP_slot[i].available)VP_DrawBins(i,VP_slot[i],VP_slot[i].m1,x,full,h,top,h/(top-bottom));
      else VP_DrawBins(i,VP_slot[i],VP_slot[i].hub,x,full,h,top,h/(top-bottom));
   }
   ChartRedraw();
}
bool VP_CanTpo(MqlRates &bars[],int sec){
   int block=60*VP_BracketMinutes;
   if(sec>block||block%sec!=0)return false;
   for(int i=0;i<ArraySize(bars);i++)if((long)bars[i].time%block+sec>block)return false;
   return true;
}
bool VP_Evaluate(VP_RangeData &r,MqlRates &bars[],MqlRates &m[],int sec,int size){
   VP_gridRows=size;VP_area=r.va;
   if(!VP_Baseline(bars))return false;
   r.bins=VP_rows;r.low=VP_basePrice;r.unit=VP_step;
   VP_CopyProfile(r.hub,VP_legacy);
   r.available=false;r.localTpo=false;r.diff=0;
   r.note=(string)ArraySize(bars)+" bars | Hub";
   if(!r.useM1 && !r.tp){r.retries=0;return true;}
   VP_issue="";
   if(ArraySize(m)>0 && VP_Covered(bars,m,sec)){
      VP_Detailed(m);r.available=true;r.retries=0;r.diff=VP_different;
      VP_CopyProfile(r.m1,VP_minute);VP_CopyProfile(r.timeProfile,VP_tpo);
      r.note=VP_different>0?"M1* ticks differ "+(string)VP_different:(string)ArraySize(bars)+" bars";
   }else{
      if(r.retries>0)r.retries--;
      if(r.tp && VP_CanTpo(bars,sec)){
         VP_Detailed(bars);VP_CopyProfile(r.timeProfile,VP_tpo);r.localTpo=true;
      }
      r.note=r.retries>0?"Loading M1":VP_issue==""?"No M1":StringSubstr(VP_issue,0,12);
      if(r.useM1)r.note+=" | Hub";
      if(r.localTpo)r.note+=" | TPO*";
      if(!r.retries)Print("Executive Hub VP ",Symbol()," ",VP_issue," ",r.note);
   }
   return true;
}
bool VP_Compute(int i,datetime first,datetime until,int size,bool fresh){
   int sec=PeriodSeconds();
   if(first<=0||until<=first||until>iTime(NULL,0,0)||until-first>VP_MaxMinutes*60){
      VP_notice="Invalid range or open candle";return false;
   }
   MqlRates bars[],m[];
   int n=CopyRates(NULL,Period(),first,(datetime)(until-1),bars);
   if(n<3||bars[0].time!=first||bars[n-1].time+sec!=until){VP_notice="Choose at least 3 closed bars";return false;}
   if(VP_slot[i].useM1||VP_slot[i].tp){
      int got=CopyRates(NULL,PERIOD_M1,first,(datetime)(until-1),m);
      if(got<=0)ArrayResize(m,0);
   }
   if(fresh)VP_slot[i].retries=8;
   if(!VP_Evaluate(VP_slot[i],bars,m,sec,size)){VP_slot[i].retries=0;VP_notice="Invalid chart data";return false;}
   VP_slot[i].from=first;VP_slot[i].until=until;VP_Redraw(i);return true;
}
void VP_ClearSlot(int i){
   VP_Drop(i);ObjectsDeleteAll(0,VP_Tag(i));VP_Defaults(VP_slot[i]);
}
void VP_CancelPick(){VP_picking=0;ObjectDelete(0,VP_prefix+"Anchor");VP_notice="";}
// Compare screen coordinates, including around session gaps and the live edge.
int VP_NearestClosed(int x,datetime t,double price){
   int last=iBars(NULL,0)-1;
   if(last<1)return -1;
   int seed=iBarShift(NULL,0,t,false);
   if(seed<0)return -1;
   seed=MathMax(1,MathMin(seed,last));
   int best=-1,dist=2147483647;
   for(int i=MathMax(1,seed-1);i<=MathMin(last,seed+1);i++){
      int cx=0,cy=0;
      datetime stamp=iTime(NULL,0,i);
      if(stamp<=0 || !ChartTimePriceToXY(0,0,stamp,price,cx,cy))continue;
      int d=(int)MathAbs(cx-x);
      if(d<dist){best=i;dist=d;}
   }
   return best;
}
void VP_Pick(int x,datetime t,double price){
   int b=VP_NearestClosed(x,t,price);
   if(b<1){VP_notice="No closed bars available";VP_Panel();return;}
   datetime at=iTime(NULL,0,b);
   if(VP_picking==1){
      VP_anchor=at;VP_picking=2;VP_notice="Click end | Esc cancels";
      ObjectCreate(0,VP_prefix+"Anchor",OBJ_VLINE,0,at,0);
      ObjectSetInteger(0,VP_prefix+"Anchor",OBJPROP_COLOR,clrSilver);
      ObjectSetInteger(0,VP_prefix+"Anchor",OBJPROP_SELECTABLE,false);
   }else if(VP_Compute(VP_active,MathMin(at,VP_anchor),MathMax(at,VP_anchor)+PeriodSeconds(),VP_slot[VP_active].bins,true))VP_CancelPick();
   VP_Panel();
}
void VP_Drag(string key){
   datetime t=(datetime)ObjectGetInteger(0,key,OBJPROP_TIME,0);
   bool left=key==VP_Tag(VP_active)+"LStart";
   int b=iBarShift(NULL,0,left?t:t-1,false);
   if(!left && t==iTime(NULL,0,b))b++;
   datetime first=left?iTime(NULL,0,b):VP_slot[VP_active].from;
   datetime until=left?VP_slot[VP_active].until:iTime(NULL,0,b)+PeriodSeconds();
   VP_notice="";
   if(!VP_Compute(VP_active,first,until,VP_slot[VP_active].bins,true))VP_Redraw(VP_active);
   VP_Panel();
}
void VP_Action(string key,VP_RangeData &r){
   VP_notice="";
   if(key=="Fold"){VP_CancelPick();VP_folded=!VP_folded;ObjectsDeleteAll(0,VP_prefix,0,OBJ_BUTTON);return;}
   if(key=="Range"){if(VP_picking)VP_CancelPick();else{VP_picking=1;VP_notice="Click start | Snap to nearest bar";}return;}
   if(key=="Clear"){VP_CancelPick();VP_ClearSlot(VP_active);return;}
   if(StringFind(key,"Slot")==0){
      VP_CancelPick();int old=VP_active;VP_active=(int)StringToInteger(StringSubstr(key,4));VP_Redraw(old);VP_Redraw(VP_active);return;
   }
   if(VP_picking){VP_notice="Finish range or press Esc";return;}
   bool compute=false;
   int size=r.bins;
   if(key=="Source"){r.useM1=!r.useM1;compute=true;}
   else if(key=="TP"){r.tp=!r.tp;compute=true;}
   else if(key=="Extend")r.extend=!r.extend;
   else if(key=="VP")r.vp=!r.vp;
   else if(key=="VA")r.vaLines=!r.vaLines;
   else if(key=="Hist")r.hist=!r.hist;
   else if(key=="Nodes")r.nodes=!r.nodes;
   else if(key=="Refresh")compute=true;
   else if(key=="Rows+"||key=="Rows-"){size=MathMin(300,MathMax(10,size+(key=="Rows+"?2:-2)));compute=true;}
   else if(key=="Width+"||key=="Width-")r.width=MathMin(100,MathMax(5,r.width+(key=="Width+"?5:-5)));
   else if(key=="Area+"||key=="Area-")r.va=MathMin(100,MathMax(5,r.va+(key=="Area+"?5:-5)));
   else return;
   if(r.from==0){r.bins=size;return;}
   if(compute){
      if(!VP_Compute(VP_active,r.from,r.until,size,true)){
         if(key=="Source")r.useM1=!r.useM1;
         if(key=="TP")r.tp=!r.tp;
      }
   }else VP_Redraw(VP_active);
}
int VP_OnInit(){
   if(VP_PriceRows<10||VP_PriceRows>300||VP_BracketMinutes<1||VP_BracketMinutes>1440||VP_ValueAreaPct<5||VP_ValueAreaPct>100||VP_MaxMinutes<3||VP_MaxMinutes>100800||VP_PanelTop<0||VP_WidthPct<5||VP_WidthPct>100)return INIT_PARAMETERS_INCORRECT;
   int dpi=(int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   VP_scale=dpi>=72&&dpi<=480?dpi/96.0:1;
   for(int i=0;i<3;i++)VP_Defaults(VP_slot[i]);

   return INIT_SUCCEEDED;
}
void VP_OnDeinit(const int reason){
   for(int i=0;i<3;i++)VP_Drop(i);
   ObjectsDeleteAll(0,VP_prefix);ChartRedraw();
}
void VP_OnTimer(){
   if(GetTickCount()-VP_lastTry>=1000){
      VP_lastTry=GetTickCount();
      for(int i=0;i<3;i++)if(VP_slot[i].from>0&&VP_slot[i].retries>0){
         if(!VP_Compute(i,VP_slot[i].from,VP_slot[i].until,VP_slot[i].bins,false))VP_slot[i].retries=0;
         if(i==VP_active)VP_Panel();
      }
   }
   if(VP_dirty)VP_Paint();
}
void VP_Tick(int n,int prev){
   if(!VP_slot[0].from && !VP_slot[1].from && !VP_slot[2].from)return;
   static double lastTop=0,lastBottom=0;
   double top=WindowPriceMax(0),bottom=WindowPriceMin(0);
   if(prev!=n || top!=lastTop || bottom!=lastBottom)VP_dirty=true;
   lastTop=top;lastBottom=bottom;
   return;
}
void VP_OnChartEvent(const int id,const long &lp,const double &dp,const string &sp){
   if(id==CHARTEVENT_CHART_CHANGE){VP_dirty=true;VP_Panel();return;}
   if(id==CHARTEVENT_KEYDOWN && lp==27){VP_CancelPick();VP_Panel();return;}
   if(id==CHARTEVENT_OBJECT_DRAG&&(sp==VP_Tag(VP_active)+"LStart"||sp==VP_Tag(VP_active)+"LEnd")){
      VP_CancelPick();VP_Drag(sp);return;
   }
   if(id==CHARTEVENT_OBJECT_CLICK&&StringFind(sp,VP_prefix)==0&&ObjectGetInteger(0,sp,OBJPROP_TYPE)==OBJ_BUTTON){
      VP_guard=GetTickCount();VP_Action(StringSubstr(sp,StringLen(VP_prefix)),VP_slot[VP_active]);VP_Panel();return;
   }
   if((id!=CHARTEVENT_CLICK && id!=CHARTEVENT_OBJECT_CLICK)||!VP_picking||GetTickCount()-VP_guard<110)return;
   if(id==CHARTEVENT_OBJECT_CLICK){
      int kind=(int)ObjectGetInteger(0,sp,OBJPROP_TYPE);
      if(kind==OBJ_BUTTON || kind==OBJ_EDIT || kind==OBJ_RECTANGLE_LABEL || kind==OBJ_LABEL || HubInside((int)lp,(int)dp))return;
   }
   if(lp>=VP_S(8)&&lp<=VP_S(296)&&dp>=VP_S(VP_PanelTop)&&dp<=VP_S(VP_PanelTop)+9*VP_S(23))return;
   int sub=0;datetime t=0;double p=0;
   if(ChartXYToTimePrice(0,(int)lp,(int)dp,sub,t,p)&&sub==0){VP_guard=GetTickCount();VP_Pick((int)lp,t,p);}
}




