// Keep only the newest pointer sample. Click coordinates never pass through
// this queue. The chart timer also runs maintenance on its original schedule.
bool previewDirty=false,previewFast=false,previewReady=false,hintReady=false;
int previewX=0,previewY=0;
datetime paintedTime=0;
double paintedPrice=0;

bool RectPreviewActive(){
   return clickState==CLICK_WAIT_SECOND &&
      (drawMode==MODE_FILL_A || drawMode==MODE_FILL_B || drawMode==MODE_FILL_C ||
       drawMode==MODE_FILL_D || drawMode==MODE_HOLLOW_A || drawMode==MODE_HOLLOW_B);
}

bool PreviewActive(){ return RectPreviewActive() || armedLabel!="" || g_fiboArmedRR || g_fiboArmedMeasure; }

void ResetPreviewFrame(){
   previewDirty=false;
   previewReady=false;
   hintReady=false;
   paintedTime=0;
   paintedPrice=0;
}

void StartPreviewClock(){
   ResetPreviewFrame();
   UseFastClock();
}

void UseFastClock(){
   if(!previewFast){
      EventKillTimer();
      previewFast=EventSetMillisecondTimer(16);
      if(!previewFast && !EventSetMillisecondTimer(60)) EventSetTimer(1);
   }
}

void QueuePreview(int x,int y){
   previewX=x;
   previewY=y;
   previewDirty=true;
   if(!previewFast) PumpPreview();
}

void PumpPreview(){
   if(!PreviewActive()){
      if(previewFast){
         EventKillTimer();
         previewFast=false;
         if(!EventSetMillisecondTimer(60)) EventSetTimer(1);
      }
      return;
   }
   if(!previewDirty || dragKey!="") return;
   previewDirty=false;
   int x=previewX,y=previewY;
   if(RectPreviewActive()){
      int pane; datetime stamp; double price;
      if(!ChartXYToTimePrice(0,x,y,pane,stamp,price)) return;
      if(previewReady && stamp==paintedTime && price==paintedPrice) return;
      // The first corner and outline stay fixed until the second click.
      if(!previewReady || !ObjectMove(0,PREVIEW_NAME,1,stamp,price)){
         UpdatePreview(firstTime,firstPrice,stamp,price);
         previewReady=ObjectFind(0,PREVIEW_NAME)>=0;
      }
      paintedTime=stamp;
      paintedPrice=price;
      ChartRedraw();
      return;
   }
   bool label=(armedLabel!="");
   if(!label){
      if(y>=hubBottomLimit || (x>=eaLeft && x<eaLeft+eaW && y>=eaTop && y<eaTop+eaH)) return;
      if(HubInside(x,y)) return;
      if(!hintReady){
         hintReady=ObjectCreate(0,LN_FIBOCURSOR,OBJ_LABEL,0,0,0) || ObjectFind(0,LN_FIBOCURSOR)>=0;
         ObjectSetInteger(0,LN_FIBOCURSOR,OBJPROP_SELECTABLE,false);
         ObjectSetString(0,LN_FIBOCURSOR,OBJPROP_FONT,"Arial Bold");
         ObjectSetInteger(0,LN_FIBOCURSOR,OBJPROP_FONTSIZE,10);
         ObjectSetInteger(0,LN_FIBOCURSOR,OBJPROP_COLOR,GetFiboToolGrayColor());
         ObjectSetString(0,LN_FIBOCURSOR,OBJPROP_TEXT,(g_fiboArmedRR?"R/R":"Measure Move")+(g_fiboWaitingP2?": click end point":": click start point"));
      }
      ObjectSetInteger(0,LN_FIBOCURSOR,OBJPROP_XDISTANCE,x+18);
      ObjectSetInteger(0,LN_FIBOCURSOR,OBJPROP_YDISTANCE,MathMax(0,y-18));
      if(!g_fiboWaitingP2){ChartRedraw();return;}
   }
   int sub=0; datetime t; double p;
   if(!ChartXYToTimePrice(0,x,y,sub,t,p) || (!label && sub!=0)) return;
   if(!previewReady || t!=paintedTime || p!=paintedPrice){
      string n=label?LABEL_PREVIEW_NAME:(g_fiboArmedRR?FIBO_RMULT_PREVIEW:FIBO_MEASURE_PREVIEW);
      if(previewReady) previewReady=ObjectMove(0,n,label?0:1,t,p);
      if(!previewReady){
         if(label){
            if(!ObjectCreate(0,n,OBJ_TEXT,0,t,p) && ObjectFind(0,n)<0) return;
            ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
            ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
            ObjectSetInteger(0,n,OBJPROP_BACK,false);
            ObjectSetString(0,n,OBJPROP_TEXT,armedLabel);
            ObjectSetInteger(0,n,OBJPROP_COLOR,Theme_ContrastSafe(gLabelColor));
            ObjectSetInteger(0,n,OBJPROP_FONTSIZE,gLabelFontSize);
         }else if(g_fiboArmedRR) CreateFiboRMultiple(n,g_fiboP1Time,g_fiboP1Price,t,p,true);
         else CreateFiboMeasureMove(n,g_fiboP1Time,g_fiboP1Price,t,p,true);
         previewReady=ObjectFind(0,n)>=0;
      }
      paintedTime=t;
      paintedPrice=p;
   }else if(label) return;
   ChartRedraw();
}
