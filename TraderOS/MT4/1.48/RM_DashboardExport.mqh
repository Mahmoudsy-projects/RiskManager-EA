#include "RM_DashboardHtml.mqh"
#define RM_DASH_HTML_NAME "RM_Dashboard_128.html"


int RM_B64Val(int c)
{
   if(c>='A' && c<='Z') return c-'A';
   if(c>='a' && c<='z') return c-'a'+26;
   if(c>='0' && c<='9') return c-'0'+52;
   if(c=='+') return 62;
   if(c=='/') return 63;
   return -1;
}

// دیکد Base64 همه‌ی تکه‌ها به آرایه‌ی بایت (UTF-8 خام)
int RM_DashDecodeHtml(uchar &out[])
{
   int cap = 0;
   for(int k=0; k<RM_DASH_B64_COUNT; k++) cap += StringLen(g_rmDashB64[k]);
   ArrayResize(out, cap/4*3 + 4);
   int n = 0, acc = 0, bits = 0;
   for(int k=0; k<RM_DASH_B64_COUNT; k++)
   {
      string s = g_rmDashB64[k];
      int len = StringLen(s);
      for(int i=0; i<len; i++)
      {
         int c = StringGetChar(s, i);
         if(c == '=') break;
         int v = RM_B64Val(c);
         if(v < 0) continue;
         acc = (acc << 6) | v;
         bits += 6;
         if(bits >= 8)
         {
            bits -= 8;
            out[n] = (uchar)((acc >> bits) & 0xFF);
            n++;
            acc = acc & ((1 << bits) - 1);
         }
      }
   }
   return n;
}

bool RM_DashHtmlIsCurrent()
{
   if(!FileIsExist(RM_DASH_HTML_NAME)) return false;
   int h = FileOpen(RM_DASH_HTML_NAME, FILE_READ|FILE_BIN);
   if(h == INVALID_HANDLE) return false;
   uchar head[];
   ArrayResize(head, 40);
   int got = (int)FileReadArray(h, head, 0, 40);
   FileClose(h);
   if(got <= 0) return false;
   string s = CharArrayToString(head, 0, got, CP_ACP);
   return (StringFind(s, RM_DASH_VERSION_MARK) >= 0);
}

string RM_DashPath(string name)
{
   return TerminalInfoString(TERMINAL_DATA_PATH) + "\\MQL4\\Files\\" + name;
}

// Single-file report. Stream UTF-8 data into a fresh template on every export.
bool dashDataOK=false;
bool DashBytes(int h,string s){
   uchar buf[];
   int size=StringToCharArray(s,buf,0,-1,CP_UTF8)-1;
   return size>=0 && (size==0 || (int)FileWriteArray(h,buf,0,size)==size);
}
void RM_WriteDashboardData(string csvName){
   dashDataOK=false;
   int hin=FileOpen(csvName,FILE_READ|FILE_TXT|FILE_ANSI,0,CP_UTF8);
   if(hin<0)return;
   uchar bytes[];int n=RM_DashDecodeHtml(bytes);
   string page=CharArrayToString(bytes,0,n,CP_UTF8),slot="<!--JOURNAL128-->";
   int pos=StringFind(page,slot);
   if(pos<0){FileClose(hin);return;}
   string temp=RM_DASH_HTML_NAME+".tmp";
   int h=FileOpen(temp,FILE_WRITE|FILE_BIN);
   if(h<0){FileClose(hin);return;}
   bool ok=DashBytes(h,StringSubstr(page,0,pos)+"<script>window.RM_DASH_META={account:\"" + IntegerToString(AccountNumber()) + "\",generated:\"" +
                         TimeToString(TimeLocal(), TIME_DATE|TIME_MINUTES) + "\"};\r\nwindow.RM_CSV_LINES=[\r\n");
   while(ok && !FileIsEnding(hin)){
      string line=FileReadString(hin);
      if(line=="")continue;
      StringReplace(line,"\\","\\\\");StringReplace(line,"\"","\\\"");
      StringReplace(line,"<","\\u003c");StringReplace(line,">","\\u003e");
      ok=DashBytes(h,"\""+line+"\",\r\n");
   }
   ok=ok && DashBytes(h,"\"\"];</script>"+StringSubstr(page,pos+StringLen(slot)));
   FileClose(hin);FileClose(h);
   if(ok)dashDataOK=FileMove(temp,0,RM_DASH_HTML_NAME,FILE_REWRITE);
}
void RM_EnsureDashboardFiles(){
   if(RM_DashHtmlIsCurrent())return;
   string csv="RM_TradeJournal_"+(string)MagicNumber+".csv";
   if(FileIsExist(csv))RM_WriteDashboardData(csv);
}
