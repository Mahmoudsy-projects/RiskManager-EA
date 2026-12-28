string migratedNames[7]={PFX+"BTN_HLDAILY", PFX+"BTN_HLWEEKLY", PFX+"BTN_HLMONTHLY", PFX+"BTN_FIBRMULT", PFX+"BTN_FIBMEASURE", PFX+"BTN_SESSLVL", PFX+"BTN_SW"};
bool migratedOwner=false;
bool CanOwnTools(){
   return ObjectFind(0,"RM9_TITLEBAR")<0 || ObjectFind(0,"RM9_COMPACT")>=0;
}
void MigratedButtons(){
   string titles[7]={"D H/L","W H/L","M H/L","R/R","Measure Move","Session","Key Time"};
   for(int i=0;i<7;i++) CreateOneButton(migratedNames[i],titles[i],CLR_INACTIVE_GRAY);
}
void MigratedColors(){
   bool flags[7];
   flags[0]=g_hlDailyOn; flags[1]=g_hlWeeklyOn; flags[2]=g_hlMonthlyOn;
   flags[3]=g_fiboArmedRR; flags[4]=g_fiboArmedMeasure; flags[5]=g_sessLvlOn; flags[6]=g_swOn;
   for(int i=0;i<7;i++) HubSetBg(migratedNames[i],flags[i]?CLR_SUBTOGGLE_ACTIVE:CLR_INACTIVE_GRAY);
   ObjectSetString(0,migratedNames[5],OBJPROP_TEXT,g_sessLvlOn && g_slMode==SL_MODE_EXPANDED?"Session E":"Session");
   ObjectSetString(0,migratedNames[6],OBJPROP_TEXT,!g_swOn?"Key Time":g_swMode==2?"Key Time W":g_swMode==1?"Key Time C":"Key Time F");
   HubFitButtons();
}
void MigratedStop(){
   CancelFiboArm(); RemoveDailyHL(); RemoveWeeklyHL(); RemoveMonthlyHL();
   RemoveSessionWindows(); SessionLevel_RemoveWindows();
   for(int i=0;i<7;i++) ObjectDelete(0,migratedNames[i]);
}
bool IsOnPanel(int x,int y){
   int left=hubLeft-hubPad;
   if(ObjectFind(0,"RM9_COMPACT")==0 && y>=ObjectGetInteger(0,"RM9_COMPACT",OBJPROP_YDISTANCE)) return true;
   if(ObjectFind(0,"RM9_REPORT_FRAME")==0){
      int rx=(int)ObjectGetInteger(0,"RM9_REPORT_FRAME",OBJPROP_XDISTANCE);
      int ry=(int)ObjectGetInteger(0,"RM9_REPORT_FRAME",OBJPROP_YDISTANCE);
      if(x>=rx && x<rx+ObjectGetInteger(0,"RM9_REPORT_FRAME",OBJPROP_XSIZE) &&
         y>=ry && y<ry+ObjectGetInteger(0,"RM9_REPORT_FRAME",OBJPROP_YSIZE)) return true;
   }
   return (x>=left && x<=left+PanelContentWidth()+2*hubPad && y>=hubTop-hubPad-HubPx(16) && y<=hubTop+2*hubHeight+g_effBtnGap+hubPad)
       || (ObjectFind(0,"RM9_TITLEBAR")==0 && x>=ObjectGetInteger(0,"RM9_TITLEBAR",OBJPROP_XDISTANCE)
          && x<ObjectGetInteger(0,"RM9_TITLEBAR",OBJPROP_XDISTANCE)+ObjectGetInteger(0,"RM9_TITLEBAR",OBJPROP_XSIZE));
}
void MigratedTick(bool refresh){
   static datetime day=0;
   bool enabled=CanOwnTools();
   if(!enabled){
      if(migratedOwner){ MigratedStop(); MigratedButtons(); ApplyDrawMinimizedState(); }
      migratedOwner=false;
      return;
   }
   if(!migratedOwner){
      LoadSessionWindowsState(); SessionLevel_LoadState(); migratedOwner=true; refresh=true;
   }
   if((g_fiboArmedRR || g_fiboArmedMeasure) && (int)(GetTickCount()-g_fiboArmDeadline)>=0){ CancelFiboArm(); MigratedColors(); }
   if(g_hlDailyOn) UpdateDailyHL();
   if(g_hlWeeklyOn) UpdateWeeklyHL();
   if(g_hlMonthlyOn) UpdateMonthlyHL();
   if(refresh || day!=iTime(NULL,PERIOD_D1,0)){
      day=iTime(NULL,PERIOD_D1,0);
      if(g_swOn) BuildSessionWindows();
      if(g_sessLvlOn) SessionLevel_BuildWindows();
      MigratedColors();
   }
   if(g_swOn && ObjectFind(0,"RM9_COMPACT")>=0) EventChartCustom(0,124,0,0,"RMH124_NEWS");
   UpdateKeyTimeWindow(); RM_NewsTick(); UpdateSessionWindowsVertical(); SessionLevel_UpdateVertical();
}
bool MigratedEvent(int id,int mx,int my,string sp){
   if(id==CHARTEVENT_CHART_CHANGE) MigratedTick(true);
   if(id==CHARTEVENT_OBJECT_CLICK){
      for(int i=0;i<7;i++) if(sp==migratedNames[i]){
         ObjectSetInteger(0,sp,OBJPROP_STATE,false);
         if(!CanOwnTools()){Alert("Use Utility in legacy Risk Manager");return true;}
         gHubLastInteraction=TimeCurrent();
         if(i==0){ g_hlDailyOn=!g_hlDailyOn; UpdateDailyHL(); }
         if(i==1){ g_hlWeeklyOn=!g_hlWeeklyOn; UpdateWeeklyHL(); }
         if(i==2){ g_hlMonthlyOn=!g_hlMonthlyOn; UpdateMonthlyHL(); }
         if(i==3 || i==4){
            if(ObjectFind(0,"RM9_COMPACT")==0 && ObjectGetString(0,"RM9_COMPACT",OBJPROP_TOOLTIP)=="Order placement active"){
               Alert("Finish or cancel order placement first."); return true;
            }
            CancelDrawing(); DisarmLabel();
            if((i==3 && g_fiboArmedRR)||(i==4 && g_fiboArmedMeasure)) CancelFiboArm();
            else ArmFiboTool(i-2);
         }
         if(i==5){
         if(!g_sessLvlOn)                           { g_sessLvlOn = true;  g_slMode = SL_MODE_COMPACT; }
         else if(g_slMode == SL_MODE_COMPACT)       { g_slMode = SL_MODE_EXPANDED; }
         else                                       { g_sessLvlOn = false; g_slMode = SL_MODE_COMPACT; }
         SessionLevel_SaveState();
         SessionLevel_BuildWindows();

         }
         if(i==6){
         if(!g_swOn)                               { g_swOn = true;  g_swMode = KEYTIME_MODE_FULL; }
         else if(g_swMode == KEYTIME_MODE_FULL)    { g_swMode = KEYTIME_MODE_COMPACT; }
         else if(g_swMode == KEYTIME_MODE_COMPACT) { g_swMode = KEYTIME_MODE_WINDOW; }
         else                                      { g_swOn = false; g_swMode = KEYTIME_MODE_FULL; }
         SaveSessionWindowsState();
         BuildSessionWindows();  // ON: (re)builds today + history; OFF: BuildSessionWindows() calls RemoveSessionWindows() and returns

         }
         MigratedColors();ChartRedraw();return true;
      }
      if((g_fiboArmedRR || g_fiboArmedMeasure) && (StringFind(sp,PFX)==0 || StringFind(sp,"RM9_")==0)){CancelFiboArm(); MigratedColors();}
   }
   if(!g_fiboArmedRR && !g_fiboArmedMeasure) return false;
   if(!CanOwnTools() || (id==CHARTEVENT_KEYDOWN && mx==27)){CancelFiboArm();return false;}
   if(id == CHARTEVENT_MOUSE_MOVE && (g_fiboArmedRR || g_fiboArmedMeasure) && !g_fiboWaitingP2 && !IsOnPanel(mx,my))
   {
      string tagTxt1 = (g_fiboArmedRR ? "R/R: click start point" : "Measure Move: click start point");
      color  tagClr1 = g_fiboArmedRR ? GetFiboRRColor() : GetFiboMeasureColor();  // v42 follow-up (Mahmoud feedback): now matches the tool's actual line color, not an arbitrary fixed one
      if(ObjectFind(0,LN_FIBOCURSOR)<0)
      {
         ObjectCreate(0,LN_FIBOCURSOR,OBJ_LABEL,0,0,0);
         ObjectSetInteger(0,LN_FIBOCURSOR,OBJPROP_CORNER,CORNER_LEFT_UPPER);
         ObjectSetInteger(0,LN_FIBOCURSOR,OBJPROP_SELECTABLE,false);
         ObjectSetString (0,LN_FIBOCURSOR,OBJPROP_FONT,"Arial Bold");
         ObjectSetInteger(0,LN_FIBOCURSOR,OBJPROP_FONTSIZE,10);
      }
      ObjectSetInteger(0,LN_FIBOCURSOR,OBJPROP_XDISTANCE,mx+18);
      ObjectSetInteger(0,LN_FIBOCURSOR,OBJPROP_YDISTANCE,my-18);
      ObjectSetString (0,LN_FIBOCURSOR,OBJPROP_TEXT,tagTxt1);
      ObjectSetInteger(0,LN_FIBOCURSOR,OBJPROP_COLOR,tagClr1);
      ChartRedraw();
      return true;
   }

   if(id == CHARTEVENT_MOUSE_MOVE && (g_fiboArmedRR || g_fiboArmedMeasure) && g_fiboWaitingP2 && !IsOnPanel(mx,my))
   {
      datetime dt; double price; int win;
      if(ChartXYToTimePrice(0,mx,my,win,dt,price))
      {
         price = NormalizeDouble(price,Digits);
         if(g_fiboArmedRR)
            CreateFiboRMultiple(FIBO_RMULT_PREVIEW, g_fiboP1Time, g_fiboP1Price, dt, price, true);
         else
            CreateFiboMeasureMove(FIBO_MEASURE_PREVIEW, g_fiboP1Time, g_fiboP1Price, dt, price, true);
      }
      string tagTxt2 = (g_fiboArmedRR ? "R/R: click end point" : "Measure Move: click end point");
      color  tagClr2 = g_fiboArmedRR ? GetFiboRRColor() : GetFiboMeasureColor();  // v42 follow-up (Mahmoud feedback): now matches the tool's actual line color, not an arbitrary fixed one
      if(ObjectFind(0,LN_FIBOCURSOR)<0)
      {
         ObjectCreate(0,LN_FIBOCURSOR,OBJ_LABEL,0,0,0);
         ObjectSetInteger(0,LN_FIBOCURSOR,OBJPROP_CORNER,CORNER_LEFT_UPPER);
         ObjectSetInteger(0,LN_FIBOCURSOR,OBJPROP_SELECTABLE,false);
         ObjectSetString (0,LN_FIBOCURSOR,OBJPROP_FONT,"Arial Bold");
         ObjectSetInteger(0,LN_FIBOCURSOR,OBJPROP_FONTSIZE,10);
      }
      ObjectSetInteger(0,LN_FIBOCURSOR,OBJPROP_XDISTANCE,mx+18);
      ObjectSetInteger(0,LN_FIBOCURSOR,OBJPROP_YDISTANCE,my-18);
      ObjectSetString (0,LN_FIBOCURSOR,OBJPROP_TEXT,tagTxt2);
      ObjectSetInteger(0,LN_FIBOCURSOR,OBJPROP_COLOR,tagClr2);
      ChartRedraw();
      return true;
   }
   if(id == CHARTEVENT_CLICK && (g_fiboArmedRR || g_fiboArmedMeasure) && !IsOnPanel(mx,my))
   {
      datetime dt; double price; int win;
      if(ChartXYToTimePrice(0,mx,my,win,dt,price))
      {
         price = NormalizeDouble(price,Digits);
         if(!g_fiboWaitingP2)
         {
            g_fiboP1Time  = dt;
            g_fiboP1Price = price;
            g_fiboWaitingP2 = true;
            g_fiboArmDeadline = GetTickCount() + FIBO_ARM_MS;  // fresh window for the 2nd click (v54: 10s, was 5s)
            SetStatus(g_fiboArmedRR ? "R/R: click target point on chart" : "Measure Move: click target point on chart",
                      g_fiboArmedRR ? GetFiboRRColor() : GetFiboMeasureColor());  // v42 follow-up (Mahmoud feedback): matches the tool's actual line color
         }
         else
         {
            do { g_fiboInstanceSeq++; } while(ObjectFind(0,(g_fiboArmedRR?FIBO_RMULT_OBJ:FIBO_MEASURE_OBJ)+"_"+IntegerToString(g_fiboInstanceSeq))>=0);
            if(g_fiboArmedRR)
            {
               ObjectDelete(0, FIBO_RMULT_PREVIEW);  // v42 follow-up: swap the temp drag preview for the final, uniquely-named instance
               CreateFiboRMultiple(FIBO_RMULT_OBJ+"_"+IntegerToString(g_fiboInstanceSeq), g_fiboP1Time, g_fiboP1Price, dt, price);
            }
            else
            {
               ObjectDelete(0, FIBO_MEASURE_PREVIEW);  // v42 follow-up: swap the temp drag preview for the final, uniquely-named instance
               CreateFiboMeasureMove(FIBO_MEASURE_OBJ+"_"+IntegerToString(g_fiboInstanceSeq), g_fiboP1Time, g_fiboP1Price, dt, price);
            }
            CancelFiboArm();  // placement done - button back to grey, ready for a fresh arm next time
         }
         ChartRedraw();
      }
      return true;
   }

   return false;
}
