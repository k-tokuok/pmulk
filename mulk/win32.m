win32 api wrapper
$Id: mulk win32.m 1670 2026-10-05 Mon 21:00:14 kt $
#ja

*[man]
**#en
.caption DESCRIPTION
A wrapper for the Win32 API.
It primarily provides GUI-related functions.
**#ja
.caption 説明
Win32APIのwrapper。
主にGUI関連の機能を提供する。

*import.@
	Mulk import: #("dl" "math");
	Mulk addGlobalVar: #Win32
*import api calls.@
	DL import: "kernel32" procs: #(
		#GetCurrentProcessId 0
		#SetConsoleTitleA 101
		#GetConsoleTitleA 102);
	DL import: "user32" procs: #(
		#FindWindowA 102
		#SetForegroundWindow 101
		#GetWindowRect 102
		#GetSystemMetrics 101
		#SendInput 103
		#GetDpiForSystem 100
		#SetThreadDpiAwarenessContext 101
		#SystemParametersInfoA 104)
	
*Win32.Rect class.@
	DL.Struct addSubclass: #Win32.Rect
**[man.c]
***#en
A wrapper for the Win32 API's RECT structure.
***#ja
Win32APIのRECT構造体のwrapper。

**Win32.Rect >> init
	super init;
	super init: 16
**Win32.Rect >> left
	buffer i32At: 0!
***[man.m]
****#en
The X-coordinate of the leftmost point.
****#ja
左端のX座標。

**Win32.Rect >> top
	buffer i32At: 4!
***[man.m]
****#en
The Y-coordinates of the top edge.
****#ja
上端のY座標。

**Win32.Rect >> right
	buffer i32At: 8!
***[man.m]
****#en
The X-coordinates of the rightmost point.
****#ja
右端のX座標。

**Win32.Rect >> bottom
	buffer i32At: 12!
***[man.m]
****#en
The Y-coordinates of the bottom edge.
****#ja
下端のY座標。

**Win32.Rect >> pixelScale
	buffer i32At: 0 put: (Win32 pixelScale: self left);
	buffer i32At: 4 put: (Win32 pixelScale: self top);
	buffer i32At: 8 put: (Win32 pixelScale: self right);
	buffer i32At: 12 put: (Win32 pixelScale: self bottom)

**Win32.Rect >> width
	self right - self left!
***[man.m]
****#en
The width of the rectangle.
****#ja
矩形の幅。

**Win32.Rect >> height
	self bottom - self top!
***[man.m]
****#en
The height of the rectangle.
****#ja
矩形の高さ。

*Win32.Input class.@
	DL.Struct addSubclass: #Win32.Input
**Win32.Input >> init
	super init: 40

**mouse input.
***Win32.Input >> mouse: flagArg
	buffer i32At: 0 put: 0 {INPUT_MOUSE};
	buffer i32At: 20 put: flagArg
***Win32.Input >> moveX: xArg Y: yArg
	self mouse: 0x8001 {MOVE+ABSOLUTE};
	buffer i32At: 8 put: xArg;
	buffer i32At: 12 put: yArg
***Win32.Input >> ldown
	self mouse: 0x2
***Win32.Input >> lup
	self mouse: 0x4
	
**keyboard input.
***Win32.Input >> keybd: flagArg vk: vkArg
	buffer i32At: 0 put: 1 {INPUT_KEYBORD};
	buffer i16At: 8 put: vkArg;
	buffer i32At: 12 put: flagArg
***Win32.Input >> keydown: vkArg
	self keybd: 0 vk: vkArg
***Win32.Input >> keyup: vkArg
	self keybd: 2 {KEYUP} vk: vkArg

*Win32.class class.@
	Object addSubclass: #Win32.class instanceVars: "screenFactor vkDict"
**[man.c]
***#en
A class that defines Win32.

Win32 is a global object and must not be reconstructed.
***#ja
Win32を定義するクラス。

Win32はグローバルオブジェクトであり、再構築してはならない。

**Win32.class >> init
	DL call: #SetThreadDpiAwarenessContext with: -2 {SYSTEM_AWARE} ->:prev;
	self dpi ->:dpi;
	DL call: #SetThreadDpiAwarenessContext with: prev;
	dpi / 96 ->screenFactor;
	Dictionary new ->vkDict;
	#(	#shift	0x10
		#ctrl	0x11
		#down	0x28
		'V'		0x56
		) ->:table;
	0 until: table size by: 2, do:
		[:i vkDict at: (table at: i) put: (table at: i + 1)]
		
**Win32.class >> pixelScale: arg
	arg * screenFactor, asInteger!

**Win32.class >> foreground: hWnd
	DL call: #SetForegroundWindow with: hWnd
***[man.m]
****#en
Bring the window with hWnd to the front and give it focus.
****#ja
hWndのウィンドウを再前面に表示しフォーカスする。

**Win32.class >> getWindowRect: hWnd
	Win32.Rect new ->:result;
	DL call: #GetWindowRect with: hWnd with: result ->:st;
	st = 0 ifTrue: [self error: "Win32.class >> getWindowRect: failed"];
	result pixelScale!
**Win32.class >> systemMetrics: arg
	DL call: #GetSystemMetrics with: arg!
**Win32.class >> cxscreen
	self pixelScale: (self systemMetrics: 0 {SM_CXSCREEN})!
**Win32.class >> cyscreen
	self pixelScale: (self systemMetrics: 1 {SM_CYSCREEN})!
**Win32.class >> sendInput: inputArg
	DL call: #SendInput with: 1 with: inputArg with: 40
**Win32.class >> sleep
	0.1 sleep
	
**mouse input.
***Win32.class >> moveX: xArg Y: yArg
	self sendInput: 
		(Win32.Input new moveX: (xArg * 65535 / self cxscreen) asInteger
			Y: (yArg * 65535 / self cyscreen) asInteger)
****[man.m]
*****#en
Move the pointer of the pointing device to (xArg, yArg).
*****#ja
ポインティグデバイスのポインタを(xArg,yArg)に移動する。

***Win32.class >> clickX: xArg Y: yArg
	self moveX: xArg Y: yArg;
	self sleep;
	self sendInput: Win32.Input new ldown;
	self sleep;
	self sendInput: Win32.Input new lup;
	self sleep
****[man.m]
*****#en
Click at the (xArg, yArg) position on the screen.
*****#ja
画面上の(xArg,yArg)の位置でクリックする。

***Win32.class >> dragX: x0arg Y: y0arg X: x1arg Y: y1arg
	(x1arg - x0arg) sqr + (y1arg - y0arg) sqr, sqrt ->:len;
	x1arg - x0arg / len ->:dx;
	y1arg - y0arg / len ->:dy;
	
	self moveX: x0arg Y: y0arg;
	self sleep;
	self sendInput: Win32.Input new ldown;
	100 ->:t;
	[t < len] whileTrue:
		[self moveX: x0arg + (dx * t) Y: y0arg + (dy * t);
		self sleep;
		t + 100 ->t];
	self moveX: x1arg Y: y1arg;
	self sendInput: Win32.Input new lup;
	self sleep
****[man.m]
*****#en
Drag the pointer from (x0arg, y0arg) to (x1arg, y1arg).
*****#ja
ポインタを(x0arg,y0arg)から(x1arg,y1arg)までドラッグする。

**keyboard.
***Win32.class >> keyin: arg
	vkDict at: arg ->:vk;
	self sendInput: (Win32.Input new keydown: vk);
	self sendInput: (Win32.Input new keyup: vk)

***Win32.class >> downArrow
	self keyin: #down
****[man.m]
*****#en
Send the down arrow key event.
*****#ja
下矢印キーのイベントを送信する。

***Win32.class >> ctrlv
	vkDict at: #ctrl ->:c;
	vkDict at: 'V' ->:v;
	self sendInput: (Win32.Input new keydown: c);
	self sendInput: (Win32.Input new keydown: v);
	self sendInput: (Win32.Input new keyup: v);
	self sendInput: (Win32.Input new keyup: c)
****[man.m]
*****#en
Send the Ctrl+V key event.
*****#ja
Ctrl+Vキーのイベントを送信する。

***Win32.class >> ctrlshiftv
	vkDict at: #shift ->:s;
	vkDict at: #ctrl ->:c;
	vkDict at: 'V' ->:v;
	self sendInput: (Win32.Input new keydown: c);
	self sendInput: (Win32.Input new keydown: s);
	self sendInput: (Win32.Input new keydown: v);
	self sendInput: (Win32.Input new keyup: v);
	self sendInput: (Win32.Input new keyup: s);
	self sendInput: (Win32.Input new keyup: c)
****[man.m]
*****#en
Send the Ctrl+Shift+V key event.
*****#ja
Ctrl+Shift+Vキーのイベントを送信する。

**Win32.class >> consoleWindow
	--ref: https://learn.microsoft.com/ja-jp/troubleshoot/windows-server/performance/obtain-console-window-handle
	FixedByteArray basicNew: 256 ->:oldname;
	DL call: #GetConsoleTitleA with: oldname with: oldname size;
	"mulk-" + (DL call: #GetCurrentProcessId) ->:name;
	DL call: #SetConsoleTitleA with: name;
	[DL call: #FindWindowA with: 0 with: name ->:result, = 0] whileTrue:
		[0.01 sleep];
	DL call: #SetConsoleTitleA with: oldname;
	result!	
***[man.m]
****#en
Returns the handle value of the current console window.
****#ja
現在のコンソールウィンドウのハンドル値を返す。

**Win32.class >> dpi
	DL call: #GetDpiForSystem!
***[man.m]
****#en
Returns the display's DPI value.
****#ja
ディスプレイのDPI値を返す。
**Win32.class >> workArea
	Win32.Rect new ->:result;
	DL call: #SystemParametersInfoA with: 0x30 {SPI_GETWORKAREA} with: 0 
		with: result with: 0;
	result!
***[man.m]
****#en
Returns a Win32.Rect representing the desktop workspace rectangle based on the current DPI settings.
****#ja
現在のDPI認識に依存したデスクトップの作業領域の矩形をWin32.Rectとして返す。

**Win32.class >> frameReserveHeight
	self systemMetrics: 4 {SM_CYCAPTION},
		+ (self systemMetrics: 33 {SM_CYFRAME}, * 2)
		+ (self systemMetrics: 92 {SM_CXPADDEDBORDER})!
***[man.m]
****#en
Returns the height of the area reserved by the system in a standard application window, excluding the client area.
****#ja
一般的なアプリケーションウィンドウでクライアント領域以外にシステムが確保する領域の高さを返す。

**Win32.class >> dpiSystemAware
	DL call: #SetThreadDpiAwarenessContext with: -2 {SYSTEM_AWARE}
***[man.m]
****#en
Switch DPI recognition to System DPI.

Note that applications are expected to recognize the DPI value and render correctly, and Windows will no longer scale the display.
****#ja
DPI認識をシステムDPIに切り替える。

アプリケーションがDPI値を認識して適切に描画することを期待され、Windowsが画面拡大を行わなくなることに注意。

*@
	Win32.class new ->Win32
