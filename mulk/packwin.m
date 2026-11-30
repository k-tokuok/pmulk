create Mulk/Windows binary package
$Id: mulk packwin.m 1711 2026-11-22 Sun 21:07:45 kt $
#ja Mulk/Windowsバイナリパッケージを作成する

*[man]
**#en
.caption SYNOPSIS
	packwin [OPTION] ZIP
.caption DESCRIPTION
Create a Mulk binary package for Windows.

.caption OPTION
	c -- Build mulk.exe and mulk.mi from source.
	    Requires Visual C++ on Windows and the Wine and MinGW toolchains on Unix.
	    If omitted, the versions in the system directory are used as-is.
 	j -- Create the Japanese version.
.caption SEE ALSO
.summary package
**#ja
.caption 書式
	packwin [OPTION] ZIP
.caption 説明
Windows向けMulkバイナリパッケージを作成する。

.caption オプション
	c -- mulk.exeとmulk.miをソースから構築する。
		WindowsではVisual-C++、Unixではwineとmingwツールチェインが必要。
		省略時はシステムディレクトリのそれをそのまま使用する。
	j -- 日本語版を作成する。
.caption 関連項目
.summary package

*packwin tool.@
	Mulk import: "tempfile";
	Object addSubclass: #Cmd.packwin instanceVars: 
		"ja? ctrdst baseDir compileDir"

**->Cmd.packwin.install.bat
cd /d "%~dp0"
install\mulk -mCmd.eval "Mulk load: \"install/install.m\""

**->Cmd.packwin.install.m
installer for Windows binary kit.

***installer.@
	Object addSubclass: #Installer 
****Installer >> readString: arArg
	StringWriter new ->:wr;
	[arArg getByte ->:b, <> 0] whileTrue: 
		[b = -1 ifTrue: [nil!];
		wr putByte: b];
	wr asString!
****Installer >> extract
	"install/mulk.ar" asFile ->:arFile;
	"mulk" asFile ->:dest;
	dest directory? ifTrue: [dest decendantFiles do: [:f f remove]];
	arFile readDo:
		[:ar
		[self readString: ar ->:fn, notNil?] whileTrue:
			[self readString: ar, asInteger ->:sz;
			FixedByteArray basicNew: sz ->:bytes;
			ar read: bytes;
			dest + fn writeDo: [:wr wr write: bytes]]]
****Installer >> make_mulk_mi
	Out putLn: "\"mulk\" asFile ->Mulk.systemDirectory;",
		putLn: "\"work\" asFile ->Mulk.workDirectory;",
		putLn: "Mulk save: \"bin/mulk.mi\""
****Installer >> make_icmd_mc
	Out putLn: "set.home",
		putLn: "ld -s h.m",
		putLn: "ld -s clipw.m"
****Installer >> make_mulkv_mc
	Out putLn: "cd ~",
		putLn: "viewopen";
	Mulk.lang = "ja" ifTrue: [Out putLn: "skk"];
	Out putLn: "hidecnsl",
		putLn: "wb -s wbv"
****Installer >> make_mulkv_bat
	Out putLn: "start \"\" " + "bin/mulk.exe" asFile quotedHostPath 
		+ " cmd " + "work/mulkv.mc" asFile quotedPath
****Installer >> customFile: fileArg
	fileArg readableFile? ifTrue:
		[fileArg + ".." + (fileArg name + ".new") ->fileArg];
	fileArg!
****Installer >> start
	self extract;
	"mulk" asFile ->Mulk.systemDirectory;
	"work" asFile ->Mulk.workDirectory;
	"mkdir bin" runCmd;
	"mkdir work" runCmd;
	"cp install/mulk.exe bin" runCmd;
	[self make_mulk_mi] pipe: "os -i install\\mulk -mCmd.eval";
	[self make_icmd_mc] pipeTo: (self customFile: "work/icmd.mc" asFile);
	[self make_mulkv_mc] pipeTo: (self customFile: "work/mulkv.mc" asFile);
	[self make_mulkv_bat] pipeTo: (self customFile: "bin/mulkv.bat" asFile)
	
***@
Installer new start

**->Cmd.packwin.dllsetup.bat
rem dllsetup [/a] -- download dll from github, /a to download all
cd /d "%~dp0"
set url=https://raw.githubusercontent.com/k-tokuok/pmulk/master/dll
curl -o ../bin/zlib1.dll %url%/zlib1.dll
if "%1"=="/a" for %%i in (libbz2.dll libjpeg-9.dll libpng16.dll readme.txt sqlite3.dll) do curl -o ..\bin\%%i %url%/%%i
**->Cmd.packwin.compile.bat
call "C:\Program Files (x86)\Microsoft Visual Studio\18\BuildTools\VC\Auxiliary\Build\vcvars64.bat"
nmake /fvc.mak build=%1

**Cmd.packwin >> make_mulk_ar: destArg
	TempFile create ->:dir, mkdir quotedPath ->:qdir;
	"pw" ->:expr;
	ja? ifFalse: [expr + "-ja" ->expr];
	
	"package " + expr + '#' + (ja? ifTrue: ["ja"] ifFalse: ["en"]) + '@' 
		+ ctrdst + ' ' + qdir, runCmd;
	"ar.c " + qdir, pipeTo: destArg;
	"rm " + qdir, runCmd
**Cmd.packwin >> compile
	TempFile create mkdir ->compileDir ->baseDir, chdirDo:
		["package vm+pws@" + ctrdst + " .", runCmd;
		[Out put: Cmd.packwin.compile.bat] pipeTo: "compile.bat" asFile;
		"build" + (ja? ifTrue: ['j'] ifFalse: [""]) + ".m" ->:buildm;
		"os -o " 
			+ (Mulk.hostOS = #windows 
				ifTrue: ["compile " + buildm] 
				ifFalse: ["make hostos=windows cross=wine build=" + buildm]),
			runCmd]
**Cmd.packwin >> main: args
	OptionParser new init: "jc" ->:op, parse: args ->args;
	
	op at: 'j' ->ja?,
		ifTrue: ["sc"] ifFalse: ["uc"] ->ctrdst;
		
	Mulk.systemDirectory ->baseDir;
	
	TempFile create ->:topDir;
	[Out put: Cmd.packwin.install.bat] pipe: "ctr = " + ctrdst, 
		pipeTo: topDir + "install.bat";
	[Out put: Cmd.packwin.install.m] pipe: "ctr = " + ctrdst,
		pipeTo: topDir + "install/install.m";
	[Out put: Cmd.packwin.dllsetup.bat] pipe: "ctr = " + ctrdst,
		pipeTo: topDir + "install/dllsetup.bat";
	self make_mulk_ar: topDir + "install/mulk.ar";
	op at: 'c', ifTrue: [self compile];
	baseDir + "mulk.exe" pipeTo: topDir + "install/mulk.exe";
	baseDir + "mulk.mi" pipeTo: topDir + "install/mulk.mi";

	"zip.c " + args first + ' ' + topDir quotedPath, runCmd;
	"rm " + topDir quotedPath, runCmd;
	compileDir notNil? ifTrue: ["rm " + compileDir quotedPath, runCmd]
	
