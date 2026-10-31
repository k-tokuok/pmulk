Windows script host
$Id: mulk wsh.m 1433 2025-06-03 Tue 21:15:38 kt $
#ja
*[man]
**#en
.caption SYNOPSIS
	wsh
.caption DESCRIPTION
Read JavaScript from standard input and execute with cscript command.
.caption LIMITATION
Works only on Windows.
**#ja
.caption 書式
	wsh
.caption 説明
JavaScriptを標準入力から読み込み、cscriptコマンドで実行する。
.caption 制限事項
Windowsでのみ動作。

*wsh tool.@
	Mulk import: "tempfile";
	Object addSubclass: #Cmd.wsh
**Cmd.wsh >> main: args
	TempFile create: "js" ->:jsfile;
	"cat" pipeTo: jsfile;
	"os cscript " + jsfile quotedHostPath + " //Nologo", runCmd;
	jsfile remove
