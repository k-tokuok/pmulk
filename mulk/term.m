character-based terminal control
$Id: mulk term.m 1673 2026-10-10 Sat 21:08:59 kt $
#ja キャラクタ端末制御

*[man]
**#en
.caption DESCRIPTION
A class that defines the accessor object (Term) for a character-based terminal.

Since screen control is typically handled through ScreenConsole, there is no need to interact with this class directly.
Term is a global object and must not be reconstructed.
.caption SEE ALSO
.summary c-term
**#ja
.caption 説明
キャラクタ端末のアクセサオブジェクト(Term)を定義するクラス。

通常、画面制御はScreenConsoleを経由して行うので、本クラスを直接扱う必要は無い。
Termはグローバルオブジェクトであり、再構築してはならない。
.caption 関連項目
.summary c-term

*Term.class class.@
	Mulk import: "coord";
	Object addSubclass: #Term.class instanceVars: 
		"width height inaccurateWideCharWidth?"
	
**primitives.
***Term.class >> basicStart
	$term_start
***Term.class >> finish
	$term_finish
***Term.class >> get
	$term_get
***Term.class >> putWideCode: code
	$term_put
***Term.class >> hit?
	$term_hit_p
***Term.class >> gotoX: x Y: y
	$term_goto_xy
***Term.class >> clear
	$term_clear

**Term.class >> init
	true ->inaccurateWideCharWidth?
**Term.class >> start
	self basicStart ->:coord, coordX ->width;
	coord coordY ->height
**Term.class >> width
	width!
**Term.class >> height
	height!
**Term.class >> put: wchar
	self putWideCode: wchar code
	
**Term.class >> autoLineFeedIfLineFilled?
	Mulk.hostOS ->:os, = #windows or: [os = #cygwin], or: [os = #dos]!

**Term.class >> inaccurateWideCharWidth?
	inaccurateWideCharWidth?!
***[man.m]
****#en
Returns 'true' if there is a discrepancy between the width and glyph of the WideChar recognized by the terminal and the value of 'WideChar >> width'.
In this case, 'c-term.m' attempts to render the character appropriately.
****#ja
端末の認識するWideCharの幅とグリフ、及びWideChar >> widthの値に整合性が取れていない場合にtrueを返す。
この場合、c-term.mは適切な描画を試みる。

**Term.class >> inaccurateWideCharWidth: arg
	arg ->inaccurateWideCharWidth?
***[man.m]
****#en
Set 'inaccurateWideCharWidth?'.
****#ja
inaccurateWideCharWidth?を設定する。

*constract.@
	Mulk at: #Term put: Term.class new
