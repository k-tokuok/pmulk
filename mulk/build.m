standard build script
$Id: mulk build.m 1692 2026-10-26 Mon 21:30:34 kt $
#ja 標準ビルドスクリプト

*[man]
**#en
.caption DESCRIPTION
The build script referenced by default during the 'make' process.

Builds a standard configuration in which the command interpreter is executed.

Since Mulk.systemDirectory and Mulk.workDirectory are stored as nil, they are set to the image file directory at startup.
Since mulk.exe loads mulk.mi from the same folder as itself upon startup, you can simply run it from the directory where you extracted and compiled the system.
If you run it from a different directory, set the PATH accordingly, but specify the executable file directly.

Other settings are as follows:

	Mulk.lang		"en"
	Mulk.charset	#utf8
	Mulk.newline	#lf (Windows/DOSでは#crlf)

The source code and other files in the system directory must use the end-of-line character and character encoding specified here.

**#ja
.caption 説明
make時にデフォルトで参照されるビルドスクリプト。

コマンドインタプリタが実行される標準的な構成をビルドする。

Mulk.systemDirectoryとMulk.workDirectoryはnilとして保存するため、起動時にイメージファイルのディレクトリに設定される。
mulk.exeは起動時に自身と同じフォルダにあるmulk.miを読み込むので、システムを展開し、コンパイルしたディレクトリでそのまま運用することが出来る。
他ディレクトリから実行する場合はPATHを通すが、実行ファイルを直接指定する。

その他の設定は以下の通り。

	Mulk.lang		"en"
	Mulk.charset	#utf8
	Mulk.newline	#lf (Windows/DOSでは#crlf)
	
システムディレクトリのソースコード他は、ここで指定された行末コードと文字コードである必要がある。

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
	Mulk.hostOS = #windows | (Mulk.hostOS = #dos)
		ifTrue: [Mulk import: "crlf"];
	Mulk import: "icmd";
	#Cmd.icmd ->Mulk.defaultMainClass;
	nil ->Mulk.systemDirectory ->Mulk.workDirectory;
_
nmut.mkld <nmdef.wk >build.wk
cat build0.wk >>build.wk
echo 'Mulk save: "mulk0.mi"' >>build0.wk
echo 'Mulk save: "mulk.mi"' >>build.wk
