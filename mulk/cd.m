change current directory
$Id: mulk cd.m 1671 2026-10-08 Thu 20:35:06 kt $
#ja カレントディレクトリの変更

*[man]
**#en
.caption SYNOPSIS
	cd [-m] DIR
.caption DESCRIPTION
Change the current directory to DIR.
.caption OPTION
	m -- create directory if DIR doesn't exist.
**#ja
.caption 書式
	cd [-m] DIR
.caption 説明
カレントディレクトリをDIRへ変更する。
.caption オプション
	m -- DIRがない場合はディレクトリを作成する。
	
*cd tool.@
	Object addSubclass: #Cmd.cd
**Cmd.cd >> main: args
	OptionParser new init: "m" ->:op, parse: args ->args;
	args first asFile ->:dir;
	op at: 'm', ifTrue: [dir mkdir];
	dir chdir
