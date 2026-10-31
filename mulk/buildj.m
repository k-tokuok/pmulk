standard build script for the Japanese version
$Id: mulk buildj.m 1692 2026-10-26 Mon 21:30:34 kt $
#ja 日本語版標準ビルドスクリプト

*[man]
**#en
.caption DESCRIPTION
A build script specified during the 'make' process.

It is identical to 'build.m', except that 'Mulk.lang' is set to 'ja' and the character encoding on DOS/Windows is SJIS.
.caption SEE ALSO
.summary build
**#ja
.caption 説明
make時に指定するビルドスクリプト。

Mulk.langをjaとし、DOS/Windowsでは文字コードセットがSJISとなる以外はbuild.mと同じ。
.caption 関連項目
.summary build

*save base.mi from base.wk @
	Mulk load: "base.wk";
	Mulk save: "base.mi"

*setup cmd.@
	"." asFile ->Mulk.systemDirectory;
	Mulk import: "cmd"
	
*make nm.wk, nmdef.wk, build.wk.@
	reader getLn;
	reader pipe: [Cmd.cmd new main: #()] to: Out
**
grep -e ^; <nm.d | nmut.cg >nm.wk
grep ^NM <nm.wk >nmdef.wk
echo "*@" >build0.wk
cat <<_ >>build0.wk
	"ja" ->Mulk.lang;
	Mulk.hostOS = #windows | (Mulk.hostOS = #dos)
		ifTrue: [Mulk import: #("crlf" "cp932")];
	Mulk import: "icmd";
	#Cmd.icmd ->Mulk.defaultMainClass;
	nil ->Mulk.systemDirectory ->Mulk.workDirectory;
_
nmut.mkld <nmdef.wk >build.wk
cat build0.wk >>build.wk
echo 'Mulk save: "mulk0.mi"' >>build0.wk
echo 'Mulk save: "mulk.mi"' >>build.wk
