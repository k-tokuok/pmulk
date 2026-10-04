open a console for the Windows environment
$Id: mulk viewopen.m 1669 2026-10-04 Sun 20:28:39 kt $
#ja Window環境向けのコンソールを開く

*[man]
**#en
.caption SYNOPSIS
	viewopen [OPTION]
.caption DESCRIPTION
Open the main screen with the appropriate font settings and size for Windows and large-screen environments.
.caption OPTION
	s -- Sets the console size to 80x25.
	u -- Non-DPI-aware mode (fixed at 96 DPI, using the OS's screen scaling)
	f FONTHEIGHT -- Font height.
	F FONTHEIGHT -- Font height after DPI adjustment.
.caption LIMITATION
Works only on Windows.
.caption SEE ALSO
.summary c-view		
**#ja
.caption 書式
	viewopen [OPTION]
.caption 説明
Windows/大画面環境向けに、適切なフォント設定と大きさで主画面を開く。
.caption オプション
	s -- コンソールサイズを80x25に固定する。
	u -- DPI非対応モード (96 DPI固定でOSの画面拡大を使用する)
	f FONTHEIGHT -- フォントの高さ。
	F FONTHEIGHT -- DPIによる補正後のフォントの高さ。
.caption 制限事項
Windowsでのみ動作可。
.caption 関連項目
.summary c-view

*viewopen tool.@
	Object addSubclass: #Cmd.viewopen instanceVars: 
		"fontWidth fontHeight font";
	Mulk import: #("win32" "c-view" "optparse")
**Cmd.viewopen >> setupFont: arg
	Dictionary new ->font;
	arg ->fontHeight;
	arg // 2 ->fontWidth;
	"Consolas," + fontHeight ->:fontName;
	Mulk.lang = "ja" ifTrue:
		[fontName + ",Meiryo," + (fontHeight + 5) ->fontName;
		font at: #woffx put: 1,
			at: #woffy put: -2];
	font at: #font put: fontName
**Cmd.viewopen >> main: args
	OptionParser new init: "suf:F:" ->:op, parse: args ->args;
	op at: 's' ->:std?;
	op at: 'u', ifFalse: [Win32 dpiSystemAware];

	op at: 'F' ->:opt, nil?
		ifTrue:
			[16 ->:fw;
			op at: 'f' ->opt, notNil? ifTrue: [opt asInteger ->fw];
			fw * Win32 dpi // 96]
		ifFalse: [opt asInteger] ->fw;
	self setupFont: fw;
	
	0 ->:bottomGap;
	
	std? 
		ifTrue:
			[80 ->:w;
			25 ->:h]
		ifFalse:
			[Win32 workArea ->:workArea;
			workArea width // (81 * fontWidth) ->:track;
			81 * track - 1 ->w;
			workArea height - Win32 frameReserveHeight - bottomGap 
				// fontHeight - 1 ->h];
	
	View openWidth: fontWidth * w height: h * fontHeight + bottomGap;
	View font: font;
	View fontWidth ->fw, <> fontWidth ifTrue:
		[fw ->fontWidth;
		View size: (fontWidth * w coordY: h * fontHeight + bottomGap)];
	View frameSize ->:fs;

	std? ifFalse:
		[workArea height - fs coordY // 2 ->:gap;
		View position: (workArea left + gap, coordY: workArea top + gap)];

	Console.view new switch;
	Console width: w
	
