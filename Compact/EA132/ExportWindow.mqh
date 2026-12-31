#define EXPORT_UI "RM128Export_"
bool exportVisible=false;
string exportFile,exportTitle,exportHint;
bool exportOK=false;
void DrawExport(){
   ObjectsDeleteAll(0,EXPORT_UI);
   int w=MathMin(dashboardW,SC(340)),h=SC(192);
   int x=MathMax(0,(dashboardW-w)/2),y=MathMax(0,(barY-h)/2);
   RectC(EXPORT_UI+"BG",x,y,w,h,TH_PANEL_BG,0);
   ObjectSetInteger(0,EXPORT_UI+"BG",OBJPROP_ZORDER,2500000);
   string lines[6];
   lines[0]=exportTitle;
   lines[1]="1. MT4 menu: File > Open Data Folder";
   lines[2]="2. Open MQL4 > Files";
   lines[3]=exportOK?"3. Double-click this file:":"Target file:";
   lines[4]=exportFile;
   lines[5]=exportHint;
   for(int i=0;i<6;i++){
      string n=EXPORT_UI+(string)i;
      color ink=i==0?(exportOK?clrTeal:clrRed):TH_WHITE;
      LblCC(n,x+GP,y+SC(5+24*i),w-2*GP,SC(23),lines[i],ink,i==4?9:8,true,0);
      ObjectSetInteger(0,n,OBJPROP_ZORDER,2500001);
      if(i==4)ObjectSetString(0,n,OBJPROP_TOOLTIP,RM_DashPath(exportFile));
   }
   BtnC(EXPORT_UI+"Close",x+w/4,y+SC(153),w/2,SC(28),"Close",TH_TAB_ACTIVE,0,8);
   ObjectSetInteger(0,EXPORT_UI+"Close",OBJPROP_ZORDER,2500002);
   ChartRedraw();
}
void ShowExport(string sp){
   ObjectSetInteger(0,sp,OBJPROP_STATE,false);
   bool html=sp==P+"BTN_HTML";
   string filename="RM_TradeJournal_"+(string)MagicNumber+".csv";
   if(html)RM_EnsureDashboardFiles();
   exportOK=JRead() && ExportTradeJournalCSV(filename);
   if(html)exportOK=exportOK && dashDataOK && RM_DashHtmlIsCurrent();
   exportFile=html?RM_DASH_HTML_NAME:filename;
   exportTitle=(html?"HTML Dashboard":"CSV Journal")+(exportOK?"  |  Updated":"  |  Export failed");
   exportHint=!exportOK?"Check file permissions and close open files.":html?"Bookmark once. Refresh after each export.":"Use UTF-8. Pin the folder for quick access.";
   Print(exportTitle," ",RM_DashPath(exportFile));
   exportVisible=true;DrawExport();
}
bool ExportEvent(int id,long lp,string sp){
   if(!exportVisible)return false;
   if((id==CHARTEVENT_KEYDOWN && lp==27)||(id==CHARTEVENT_OBJECT_CLICK && sp==EXPORT_UI+"Close")){
      exportVisible=false;ObjectsDeleteAll(0,EXPORT_UI);ChartRedraw();return true;
   }
   if(id==CHARTEVENT_CHART_CHANGE){DrawExport();return false;}
   return id==CHARTEVENT_CLICK||id==CHARTEVENT_OBJECT_CLICK||id==CHARTEVENT_KEYDOWN||id==CHARTEVENT_MOUSE_MOVE||id==CHARTEVENT_OBJECT_ENDEDIT;
}