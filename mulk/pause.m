pause
$Id: mulk pause.m 1708 2026-11-19 Thu 18:43:44 kt $
#ja 一時停止

*[man]
**#en
.caption SYNOPSIS
	pause.m [MESSAGE...]
.caption DESCRIPTION
Output a message and stop until the enter key is pressed.
**#ja

.caption 書式
	pause [MESSAGE]...
.caption 説明
メッセージを出力して、エンターキーが入力されるまで停止する。

*pause tool.@
	Object addSubclass: #Cmd.pause
**Cmd.pause >> main: args
	args empty? 
		ifTrue: ["--pause. press enter key?"]
		ifFalse: [args asString] ->:msg;
	Prompt getString: msg
