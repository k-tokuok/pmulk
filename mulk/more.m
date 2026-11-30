text browse filter
$Id: mulk more.m 1702 2026-11-07 Sat 21:16:13 kt $
#ja テキスト閲覧フィルタ

*[man]
**#en
.caption SYNOPSIS
	more
.caption DESCRIPTION
Output standard input page by page to the screen.

You can choose whether to continue at the page break.

**#ja
.caption 書式
	more
.caption 説明
標準入力をページ単位で画面に出力する。

ページの切れ目で継続するか否かを選択出来る。

*more tool.@
	Mulk at: #PageWriter in: "pagewr", addSubclass: #Cmd.more
**Cmd.more >> pause
	Prompt getBoolean: "more?" default: true, 
		ifFalse: [ExitException new signal];
	0 ->y
**Cmd.more >> main: args
	[In getChar ->:ch, notNil?] whileTrue: [self put: ch]
