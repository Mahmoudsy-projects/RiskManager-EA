# راهنمای EXEC HUB ۱٫۴۴ برای MT4

در Navigator روی Indicators راست‌کلیک کنید و Refresh را بزنید. از پوشه RM Compact 144 فایل ExecutiveHub_v1.44 را روی چارت قرار دهید. روی هر چارت فقط یک نسخه از این هاب را اجرا کنید.

## دسترسی سریع

با EXEC HUB فهرست اصلی باز می‌شود. Indicators برای اندیکاتورها، Tools برای اندازه‌گیری، Labels برای برچسب‌ها، Drawing برای ترسیم و Theme برای ظاهر چارت است. کنار Risk Manager پنل‌ها را از دستگیره اکسپرت جابه‌جا کنید. در حالت مستقل از دستگیره هاب استفاده کنید. پس از یک دقیقه بدون تعامل، پنل جمع می‌شود.

## میانگین‌های متحرک

در Indicators با فلش‌های کنار نام حالت بین Ladder، Cloud و Momentum جابه‌جا شوید. برای دیدن خطوط جداگانه Ladder را انتخاب کنید. در Cloud دکمه مشترک دو دوره میانی، به‌صورت پیش‌فرض ۲۰ و ۶۰، ابر را کنترل می‌کند. در Momentum رنگ خط سوم تغییر می‌کند. برای تغییر دوره‌ها از EMA1_Period تا EMA4_Period در Inputs استفاده کنید.

## محدوده آغاز سشن

دکمه SOB نمایش باکس را تغییر می‌دهد. سه‌نقطه کنار آن برای انتخاب بازار و تعداد روزهاست. صفر یا یک فقط امروز، دو امروز و دیروز و سه امروز و دو روز قبل را نشان می‌دهد. شمارش تقویمی است و تعطیلات را هم در بر می‌گیرد.

مبنای ساعت با Session مشترک است. شروع محلی توکیو ساعت ۹، لندن ۸ و نیویورک ۹ است. روی M5 با داده پیوسته، ۱۳ کندل از دقیقه صفر تا کندل شروع‌شده در دقیقه ۶۰ وارد محاسبه می‌شوند. باکس در پایان دقیقه ۶۵ کامل می‌شود. تعداد سطوح پیش‌فرض سه است.

## پروفایل حجم

از Indicators گزینه Volume Profile را باز کنید. یکی از P1 تا P3 را انتخاب کنید، Set Range را بزنید و ابتدا و انتهای بازه را روی چارت مشخص کنید. ارتفاع کلیک مهم نیست. نزدیک‌ترین کندل بسته‌شده به محل افقی کلیک انتخاب می‌شود. برای لغو Esc را بزنید. Clear فقط محدوده انتخابی را پاک می‌کند. Rows تعداد ردیف‌های قیمت، W عرض نمایش و VA درصد محدوده ارزش را تعیین می‌کند.

VPOC ردیف دارای بیشترین حجم تخمینی را نشان می‌دهد. TPO بر حضور قیمت در بازه‌های زمانی تکیه دارد. اختلاف این دو طبیعی است. پیام ticks differ از اختلاف جمع تیک‌ها بین تایم‌فریم‌ها خبر می‌دهد. هنگام مقایسه با پلتفرم دیگر، منبع قیمت، بازه و تعداد ردیف‌ها را یکسان کنید.

## تغییرات ورودی‌ها در نسخه ۱٫۴۳

تعداد ورودی‌ها از ۶۹ به ۳۹ رسید. ابعاد قدیمی پنل، بخشی از رنگ‌ها و ضخامت‌ها و محل اولیه پنل پروفایل ثابت شدند.

## ورودی‌های قابل ویرایش و پیش‌فرض سورس (39)

- HubPositionMode = AUTO_DOCK
- DefaultColorA = clrSilver
- DefaultColorB = clrDimGray
- DefaultColorC = clrTurquoise
- DefaultColorD = clrLightPink
- DefaultPathColor = clrBlue
- DefaultLineColor = clrRed
- DefaultPath2Color = clrRed
- DefaultLine2Color = clrBlue
- LabelDefaultFontSize = 10
- WMAP_ShowInnerLevels = true
- WMAP_ShowExtensions = true
- WMAP_ShowLabels = true
- SOB_TokyoColor = clrYellow
- SOB_LondonColor = clrLimeGreen
- SOB_NewYorkColor = clrBlue
- SOB_ProjectionLevels = 3
- SOB_ShowOpeningBox = true
- SOB_ShowProjectionLevels = true
- SOB_OpeningFillTransparency = 70
- SOB_BaseTimeframe = PERIOD_M5
- NYE_NewYorkStart = "09:00"
- NYE_NewYorkEnd = "18:00"
- NYE_EdgeColor = clrDodgerBlue
- NYE_BaseTimeframe = PERIOD_M5
- EMA1_Period = 10
- EMA2_Period = 20
- EMA3_Period = 60
- EMA4_Period = 240
- EMA_Mode3_GapFilter = 0.001
- EMA_Mode3_BullishColor = clrSeaGreen
- EMA_Mode3_BearishColor = clrIndianRed
- EMA_Mode3_NeutralColor = clrGray
- HubDesign = HUB_DESIGN_MONO
- InpKeyTimeIntensity = 30
- InpServerUtcOffsetMin = 180
- VP_BracketMinutes = 30
- VP_UpTint = C'32,187,196'
- VP_DownTint = C'221,86,135'

## موارد ثابت‌شده (30)

مقادیر سفارشی این موارد از فایل تنظیمات قبلی اعمال نمی‌شوند. برای گزینه‌هایی که دکمه دارند، وضعیت را روی خود پنل بررسی کنید.

- DefaultBorderWidth = 2
- DefaultPathWidth = 2
- DefaultLineWidth = 3
- DefaultPath2Width = 2
- DefaultLine2Width = 3
- PanelTopY = 29
- PanelWidth = 195
- BtnHeight = 22
- BtnGap = 4
- MasterBtnWidth = 58
- BtnWidth = 90
- HubMaxWidthFraction = 0.60
- LabelDefaultColor = clrDimGray
- LabelBtnHeight = 18
- LabelBtnWidth = 52
- WMAP_ColorExtreme = clrSilver
- WMAP_ColorExtreme_Light = clrDimGray
- WMAP_ColorInner = clrDimGray
- WMAP_ColorInner_Light = clrGray
- WMAP_ColorExtension = clrGainsboro
- WMAP_ColorExtension_Light = C'40,40,40'
- WMAP_LabelXOffset = 6
- WMAP_FontSize = 8
- SOB_ProjectionLineWidth = 1
- SOB_EdgeLineWidth = 2
- NYE_EdgeLineWidth = 1
- HubBgColor = C'22,25,35'
- HubBorderColor = C'50,54,68'
- VP_MaxMinutes = 43200
- VP_PanelTop = 35
