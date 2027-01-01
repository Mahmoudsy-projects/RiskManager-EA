
string ModeKey(){return PFX+"MA139_"+Symbol()+"_";}
string FlagKey(){return ModeKey()+(string)(int)maMode;}
string ModeCaption(){return maMode==Mode_ActiveCloud?"Cloud":maMode==Mode_MomentumColor?"Momentum":"Ladder";}
void ModeCaptions(){
   ObjectSetString(0,BTN_MAMODE,OBJPROP_TEXT,ModeCaption());
   ObjectSetString(0,BTN_EMA10,OBJPROP_TEXT,"EMA"+(string)EMA1_Period);
   ObjectSetString(0,BTN_EMA20,OBJPROP_TEXT,maMode==Mode_ActiveCloud?"Cloud "+(string)EMA2_Period+"/"+(string)EMA3_Period:"EMA"+(string)EMA2_Period);
   ObjectSetString(0,BTN_EMA60,OBJPROP_TEXT,"EMA"+(string)EMA3_Period+(maMode==Mode_MomentumColor?" M":""));
   ObjectSetString(0,BTN_EMA240,OBJPROP_TEXT,"EMA"+(string)EMA4_Period);
}
void SaveModeFlags(){
   GlobalVariableSet(FlagKey(),(gShowEMA10?1:0)+(gShowEMA20?2:0)+(gShowEMA60?4:0)+(gShowEMA240?8:0));
}
void LoadModeFlags(){
   int mask=GlobalVariableCheck(FlagKey())?(int)GlobalVariableGet(FlagKey()):15;
   gShowEMA10=(mask&1)!=0;gShowEMA20=(mask&2)!=0;
   gShowEMA60=(mask&4)!=0;gShowEMA240=(mask&8)!=0;
   if(maMode==Mode_ActiveCloud)gShowEMA60=gShowEMA20;
}
void RestoreMode(){
   string key=ModeKey()+"Mode"+(string)(int)EMA_DisplayMode;
   int m=GlobalVariableCheck(key)?(int)GlobalVariableGet(key):(int)EMA_DisplayMode;
   maMode=m>=0 && m<=2?(ENUM_DISPLAY_MODE)m:EMA_DisplayMode;
   if(GlobalVariableCheck(FlagKey()) || maMode!=EMA_DisplayMode){LoadModeFlags();return;}
   gShowEMA10  = LoadPersistedBool("ShowEMA10_v3");
   gShowEMA20  = LoadPersistedBool("ShowEMA20_v3");
   gShowEMA60  = LoadPersistedBool("ShowEMA60_v3");
   gShowEMA240 = LoadPersistedBool("ShowEMA240_v3");
   // اولین‌بار (بدون هیچ کلید ذخیره‌شده‌ای)، پیش‌فرض true بمونه، نه false
   // (چون LoadPersistedBool وقتی چیزی ذخیره نشده false برمی‌گردونه - اینجا
   // چک می‌کنیم آیا واقعاً کلیدها وجود دارن یا نه)
   if(!GlobalVariableCheck(PFX + "ShowEMA10_v3_" + Symbol()))  gShowEMA10  = true;
   if(!GlobalVariableCheck(PFX + "ShowEMA20_v3_" + Symbol()))  gShowEMA20  = true;
   if(!GlobalVariableCheck(PFX + "ShowEMA60_v3_" + Symbol()))  gShowEMA60  = true;
   if(!GlobalVariableCheck(PFX + "ShowEMA240_v3_" + Symbol())) gShowEMA240 = true;
   if(maMode==Mode_ActiveCloud)gShowEMA20=gShowEMA60=(gShowEMA20 && gShowEMA60);
   SaveModeFlags();
}
void ApplyMode(){
   EMA_ApplyIndexStyles();
   SetEMAButtonColors();

   if(maMode == Mode_ActiveCloud)
   {
      SetIndexLabel(0, "EMA " + IntegerToString(EMA2_Period));
      SetIndexLabel(1, "EMA " + IntegerToString(EMA3_Period));
      SetIndexLabel(2, "EMA " + IntegerToString(EMA4_Period));
      SetIndexLabel(3, NULL); SetIndexLabel(4, NULL); SetIndexLabel(5, NULL); SetIndexLabel(6, NULL);
   }
   else if(maMode == Mode_MomentumColor)
   {
      SetIndexLabel(0, "EMA " + IntegerToString(EMA1_Period));
      SetIndexLabel(1, "EMA " + IntegerToString(EMA2_Period));
      SetIndexLabel(2, NULL);
      SetIndexLabel(3, "EMA " + IntegerToString(EMA4_Period));
      SetIndexLabel(4, "EMA " + IntegerToString(EMA3_Period) + " (Bullish)");
      SetIndexLabel(5, "EMA " + IntegerToString(EMA3_Period) + " (Bearish)");
      SetIndexLabel(6, "EMA " + IntegerToString(EMA3_Period) + " (Neutral)");
   }
   else
   {
      SetIndexLabel(0, "EMA " + IntegerToString(EMA1_Period));
      SetIndexLabel(1, "EMA " + IntegerToString(EMA2_Period));
      SetIndexLabel(2, "EMA " + IntegerToString(EMA3_Period));
      SetIndexLabel(3, "EMA " + IntegerToString(EMA4_Period));
      SetIndexLabel(4, NULL); SetIndexLabel(5, NULL); SetIndexLabel(6, NULL);
   }
   EMA_ApplyGrayscaleColors();
}
void SwitchMode(int delta){
   maMode=(ENUM_DISPLAY_MODE)(((int)maMode+delta)%3);
   GlobalVariableSet(ModeKey()+"Mode"+(string)(int)EMA_DisplayMode,(int)maMode);
   LoadModeFlags();ApplyMode();
   int count=MathMin(Bars,ArraySize(Ema10Buffer));
   if(count>0)EMA_Recalculate(count,0);
   FollowMACloud(true);PositionButtons();ChartRedraw();
}
CCanvas maLayer;
int maW=0,maH=0,maFirst=-1;
bool maDirty=true;
uint maAt=0;
void DropMACloud(){
   if(maW>0)maLayer.Destroy();
   maW=maH=0;maFirst=-1;
}
void FollowMACloud(bool force){
   if(maMode!=Mode_ActiveCloud || !gShowEMA20 || !gShowEMA60){if(maW>0)DropMACloud();return;}
   uint now=GetTickCount();
   if(now-maAt<16){if(force)maDirty=true;return;}
   int first=(int)ChartGetInteger(0,CHART_FIRST_VISIBLE_BAR);
   if(!force && !maDirty && first==maFirst)return;
   maDirty=true;maAt=now;
   int w=VP_Width(),h=VP_Height(),visible=(int)ChartGetInteger(0,CHART_WIDTH_IN_BARS);
   double top=WindowPriceMax(0),bottom=WindowPriceMin(0);
   if(top<=bottom && h>2 && w>2){
      datetime stamp;int pane=0;
      if(!ChartXYToTimePrice(0,w/2,0,pane,stamp,top) || pane!=0 ||
         !ChartXYToTimePrice(0,w/2,h-1,pane,stamp,bottom) || pane!=0)return;
   }
   int a=MathMin(MathMin(Bars,ArraySize(Ema10Buffer))-1,first),b=MathMax(0,first-visible+2);
   int ax,bx,y;
   if(w<2||h<2||top<=bottom||a<=b||!ChartTimePriceToXY(0,0,Time[a],top,ax,y)||!ChartTimePriceToXY(0,0,Time[b],top,bx,y))return;
   string name="Exec139_MACloud";
   if(w!=maW || h!=maH || ObjectFind(0,name)<0){
      DropMACloud();
      if(!maLayer.CreateBitmapLabel(0,0,name,0,0,w,h,COLOR_FORMAT_ARGB_NORMALIZE))return;
      ObjectSetInteger(0,name,OBJPROP_BACK,true);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,name,OBJPROP_ZORDER,0);
      ObjectSetString(0,name,OBJPROP_TOOLTIP,"\n");
      maW=w;maH=h;
   }
   maLayer.Erase(0);
   double step=(double)(bx-ax)/(a-b);
   uint fill=ColorToARGB(Hub_ChartFg(),46);
   int px=0,pa=0,pb=0;
   bool linked=false;
   for(int i=MathMin(a+1,ArraySize(Ema10Buffer)-1);i>=MathMax(0,b-4);i--){
      double sa=Ema10Buffer[i],sb=Ema20Buffer[i];
      if(sa==0||sb==0||sa==EMPTY_VALUE||sb==EMPTY_VALUE){linked=false;continue;}
      int x=(int)MathRound(ax+(a-i)*step);
      int ya=(int)MathRound(MathMax(-h,MathMin(2*h,(top-sa)*h/(top-bottom))));
      int yb=(int)MathRound(MathMax(-h,MathMin(2*h,(top-sb)*h/(top-bottom))));
      if(linked && x>px && x>=0 && px<w){
         for(int col=MathMax(0,px+1);col<=MathMin(w-1,x);col++){
            double t=(double)(col-px)/(x-px);
            int u=(int)MathRound(pa+t*(ya-pa)),v=(int)MathRound(pb+t*(yb-pb));
            int hi=MathMax(0,MathMin(u,v)+1),lo=MathMin(h-1,MathMax(u,v)-1);
            if(hi<=lo)maLayer.LineVertical(col,hi,lo,fill);
         }
      }
      px=x;pa=ya;pb=yb;linked=true;
      if(x>=w)break;
   }
   maLayer.Update(true);maFirst=first;maDirty=false;
}


