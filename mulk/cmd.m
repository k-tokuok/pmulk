command interpreter
$Id: mulk cmd.m 1671 2026-10-08 Thu 20:35:06 kt $
#ja コマンドインタプリタ

*[man]
**#en
.caption SYNOPSIS
	cmd [SCRIPT]
.caption DESCRIPTION
Read a Unix-like command line from standard input and execute it.
If a SCRIPT is specified, read from the SCRIPT file.


Command-line expressions support comments (#), redirection (<, <<, >, >>), pipes (|), and sequential execution (;).
These are interpreted as a sequence of tokens separated by whitespace, with the first token treated as the command name and the remaining tokens as arguments.
Redirection, pipes, and sequential execution specifications must appear at the beginning of a token.
If a token begins with a quote character (', ", `), the portion of the token up to the next matching quote character excluding the quote characters themselves is treated as a single token.
Any characters other than quotation marks including the backslash (\) are passed to the command as arguments exactly as they are.
Variables and wildcards are not expanded.

Commands may have options.
These are command arguments that begin with a '-'; each character represents a single function, and multiple functions can be specified at once.
Some options have option arguments, which are specified as a subsequent string or as the next argument.
Command arguments that are not options, or arguments following '--', are not considered options even if they begin with a '-'.

Many commands that handle files allow you to omit arguments or accept a list of files from standard input using specific options, so you can use the output of 'ls' piped into the command to serve as a substitute for wildcards.

A command is a class named "Cmd.CommandName" and must have a `main:` method.
When a command is executed, an instance of that class is created, standard input and output (In, Out) are configured based on redirection and pipe specifications, and the `main:` method is called with the arguments passed as an array of strings.

If no class is specified, the system module with the command name is automatically imported.

You can specify a subcommand name by following the command name with a "." to separate it.
In this case, the "main.subcommand-name:" method is executed instead of the "main:" method.
.caption SEE ALSO
.summary icmd
.summary pipe
.summary optparse

**#ja
.caption 書式
	cmd [スクリプト]
.caption 説明
標準入力からUnix-likeなコマンド行を読み込み、実行する。
スクリプトが指定された場合は、スクリプトファイルから読み込みを行う。

コマンド行記述はコメント(#)、リダイレクト(<, <<, >, >>)、パイプ(|)及び逐次実行(;)に対応する。
これは空白で区切られたトークン列として解釈され、最初のトークンがコマンド名、それ以外が引数として解釈される。
リダイレクト、パイプ、逐次実行指定はトークンの先頭に無くてはならない。
トークンの先頭が引用符(', ", `)の場合は後続の対応する引用符までを、引用符を除いた上で一つのトークンと見做す。
引用符以外の文字はバックスラッシュ(\)を含めてそのまま引数としてコマンドに渡される。
変数やワイルドカードの引数展開は行われない。

コマンドはオプションを持つ場合がある。
これは'-'で始まるコマンド引数で、一つの文字で一つの機能を表し、一度に複数の機能を指定出来る。
オプション引数を持つオプションがあり、これは後続の文字列あるいは次の引数として指定する。
オプションで無いコマンド引数や'--'の後の引数は'-'で始まっていてもオプションとはみなされない。

ファイルを扱うコマンドの多くは引数を省略したり特定のオプションでファイル列を標準入力から受けとることが出来、lsの出力をパイプで入力することでワイルドカードを代替できる。

コマンドは"Cmd.コマンド名"と言うクラスで、main:メソッドを持つ必要がある。
コマンドを実行すると当該クラスのインスタンスを構築し、標準入出力(In, Out)をリダイレクト及びパイプ指定に基いて設定、引数を文字列のArrayとしてmain:を起動する。

クラスが無い場合、コマンド名のシステムモジュールを自動的にインポートする。

コマンド名に続け"."で区切って副コマンド名を指定する事が出来る。
この場合、"main:"メソッドの代わりに"main.副コマンド名:"メソッドが実行される。
.caption 関連項目
.summary icmd
.summary pipe
.summary optparse

*Cmd.Reader class.@
	AheadReader addSubclass: #Cmd.Reader
**Cmd.Reader >> token?
	self skipSpace;
	#(';' '>' '<' '|') includes?: nextChar, ifTrue: [false!];
	nextChar nil? ifTrue: [false!];
	true!
**Cmd.Reader >> nextChar
	self skipSpace;
	nextChar!

*ExitException class.@
	Exception addSubclass: #ExitException
**[man.c]
***#en
An exception that terminates the command.

If this exception is raised while executing a command, the command is terminated and subsequent processing continues.
***#ja
コマンドを終了させる例外。

コマンドを実行中にこの例外を起こすと、コマンドを終了させ後続の処理を続行する。

*cmd tool.@
	Mulk import: #("pipe" "optparse");
	Object addSubclass: #Cmd.cmd instanceVars: "reader"
**Cmd.cmd >> exec: cmd args: args
	cmd indexOf: '.' ->:dotpos, nil?
		ifTrue:
			[cmd ->:module;
			"main:" ->:cmdName]
		ifFalse:
			[cmd copyUntil: dotpos ->module;
			"main." + (cmd copyFrom: dotpos + 1) + ':' ->cmdName];
	Mulk at: ("Cmd." + module) asSymbol in: module, new ->:cmdObject;

	[cmdObject perform: cmdName asSymbol with: args]
		on: ExitException do: [:quit self]
**Cmd.cmd >> hereDocument: in until: sepr
	MemoryStream new ->:out;
	in contentLinesDo:
		[:ln
		ln = sepr ifTrue: [out seek: 0!];
		out putLn: ln];
	self error: "clip by << failed"
**Cmd.cmd >> runIn: inArg out: outArg
	inArg ->:in;
	outArg ->:out;
	
	reader token? ifFalse: [self!];
	reader getToken ->:cmd;
	Array new ->:args;
	[reader token?] whileTrue: [args addLast: reader getToken];

	reader nextChar = '<' ifTrue:
		[reader skipChar;
		reader nextChar = '<'
			ifTrue:
				[reader skipChar;
				self hereDocument: in until: reader getToken]
			ifFalse: [reader getToken asFile] ->in];
	false ->:append?;
	reader nextChar = '>' ifTrue:
		[reader skipChar;
		reader nextChar = '>' ->append?, ifTrue: [reader skipChar];
		reader getToken asFile ->out];
	reader nextChar = '|' ifTrue:
		[reader skipChar;
		MemoryStream new ->out ->:pipe];

	in perform: (append? ifTrue: [#pipe:appendTo:] ifFalse: [#pipe:to:])
		with: [self exec: cmd args: args] with: out;
	
	pipe notNil? ifTrue:
		[pipe seek: 0;
		self runIn: pipe out: outArg!];
	reader nextChar = ';' ifTrue:
		[reader skipChar;
		self runIn: inArg out: outArg!];
	reader nextChar notNil? ifTrue:
		[self error: "illegal command at " + reader nextChar]
**Cmd.cmd >> run: cmdString
	cmdString empty? or: [cmdString first = '#'], ifTrue: [self!];
	Cmd.Reader new init: cmdString ->reader;
	self runIn: In out: Out
**Cmd.cmd >> mainLoop
	In contentLinesDo: [:s self run: s]
**Cmd.cmd >> main: args
	args empty?
		ifTrue: [self mainLoop]
		ifFalse: [args first asFile pipe: [self mainLoop] to: Out]

*String >> runCmd
	Cmd.cmd new run: self
**[man.m]
***#en
Run a string as a command line.
***#ja
文字列をコマンド行として実行する。
