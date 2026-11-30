command library
$Id: mulk cmdlib.m 1711 2026-11-22 Sun 21:07:45 kt $
#ja コマンドライブラリ

*[man]
**#en
.caption DESCRIPTION
Common routines for commands and a command interpreter.

In Mulk, commands are implemented as classes named "Cmd.CommandName".

When a command is executed, an instance of the corresponding class is created.
Standard input and output (In, Out) are configured based on redirection and pipe specifications, and the "main:" method is executed with the arguments passed as an array of strings.
If the class is not present in memory, the system module with the command name is automatically imported.
You can specify a subcommand name by appending it to the command name, separated by a "."; in this case, a method named "main.subcommand_name:" is executed.
.caption SEE ALSO
.summary cmd

.index

**#ja
.caption 説明
コマンド用共通ルーチン及びコマンドインタプリタ。

Mulkにおけるコマンドは"Cmd.コマンド名"という名前を持つクラスとして実装される。

コマンドを実行すると当該クラスのインスタンスを構築し、標準入出力(In, Out)をリダイレクト及びパイプ指定に基いて設定の上、引数を文字列のArrayとして"main:"メソッドを実行する。
クラスがメモリ上に無い場合、コマンド名のシステムモジュールを自動的にインポートする。
コマンド名に続けて"."で区切って副コマンド名を指定することが出来、この場合"main.副コマンド名:"なるメソッドが実行される。
.caption 関連項目
.summary cmd

.index

*pipe.
**PipeConnectable feature.@
	Feature addSubclass: #PipeConnectable
***[man.c]
****#en
Provides a framework for easily connecting input and output.

By default, this applies to 'Reader', 'File', 'Block', and 'String'.

If the receiver is a 'Reader', the range from the current position to the end of the file is targeted.

If the receiver is a 'Block', it is evaluated; if it is a 'String', it is executed as a command string, and the output to the 'Out' being processed is targeted.
In this case, the 'In' at the time of evaluation is used directly as standard input.
****#ja
入出力の接続を簡便に行う枠組みを提供する。

標準ではReader, File, Block, Stringに対して適用される。

レシーバーがReaderの場合は現在位置から末尾までが対象となる。

レシーバーがBlockの場合これを評価、Stringの場合はコマンド文字列として実行し、処理中のOutへの出力が対象となる。
この場合、標準入力は評価時のInがそのまま使用される。

***PipeConnectable >> pipeDo: block
	--for Block or String
	block value: self pipe!

***PipeConnectable >> pipe: intermArg to: fileOrWriterArg
	self pipeDo: [:rd rd pipe: intermArg to: fileOrWriterArg]
****[man.m]
*****#en
Input the receiver to intermArg and connect the output to fileOrWriterArg.

intermArg is one of Block, String, and Array. 
If Block, evaluation is performed, and if String, it is executed as a command string.
In the case of Array, each element is executed sequentially as Block or String.

If an error occurs during execution, recover properly.

*****#ja
intermArgにレシーバーを入力し、出力をfileOrWriterArgへ接続する。

intermArgはBlock、String、Arrayの何れかで、Blockの場合は評価、Stringの場合はコマンド文字列として実行する。
Arrayの場合、要素はBlockかStringでそれぞれを順次実行する。

実行中にエラーが起きた場合、適切に回復する。

***PipeConnectable >> pipe: intermArg appendTo: fileArg
	fileArg appendDo: [:wr self pipe: intermArg to: wr]
****[man.m]
*****#en
Input the receiver to intermArg and append the output to fileArg.
*****#ja
intermArgにレシーバーを入力し、出力をfileArgへ追記する。

***PipeConnectable >> pipe: intermArg
	self pipe: intermArg to: (MemoryStream new ->:result);
	result seek: 0!
****[man.m]
*****#en
Input receiver to interm and return output as MemoryStream.

The return value of the method can be used as Reader as it is or connected to the next process.
*****#ja
intermArgにレシーバーを入力し、出力をMemoryStreamとして返す。

メソッドの返り値はそのままReaderとして使用したり、次の処理へ接続する事が出来る。

***PipeConnectable >> pipeTo: fileOrWriterArg
	--for Block or String
	In pipe: self to: fileOrWriterArg
****[man.m]
*****#en
Copy the contents of the receiver to fileOrWriterArg.
*****#ja
レシーバーの内容をfileOrWriterArgへコピーする。

***PipeConnectable >> pipe
	--for Block or String
	In pipe: self!
****[man.m]
*****#en
Returns the contents of the receiver as a MemoryStream.
*****#ja
レシーバーの内容をMemoryStreamとして返す。

***PipeConnectable >> pipeAppendTo: fileArg
	--for Block or String.
	In pipe: self appendTo: fileArg
****[man.m]
*****#en
Append the contents of the receiver to fileArg.

Currently applicable only to Block or String.
*****#ja
レシーバーの内容をfileArgに追記する。

現状ではBlock/Stringに対してのみ適用可能。

***PipeConnectable >> contentLines
	Iterator new init: 
		[:doBlock
		self pipeDo: [:rd rd contentLinesDo: doBlock]]!
****[man.m]
*****#en
Returns an Iterator for all lines of receivers.
*****#ja
レシーバーの全ての行のIteratorを返す。

***PipeConnectable >> contentLinesDo: blockArg
	self contentLines do: blockArg
****[man.m]
*****#en
Evaluate blockArg with each line of the receiver as an argument.
*****#ja
レシーバーの各行を引数にblockArgを評価する。

***PipeConnectable >> contentBytes
	self pipe contentBytes!
****[man.m]
*****#en
Returns a FixedByteArray of the contents of the receiver.
*****#ja
レシーバーの内容のFixedByteArrayを返す。

**Reader feature.@
	Reader features: #(PipeConnectable)
***Reader >> pipeDo: block to: fileOrWriter
	fileOrWriter kindOf?: File,
		ifTrue: [fileOrWriter writeDo: [:wr block value: wr]]
		ifFalse: [block value: fileOrWriter]
***Reader >> pipe: interm to: fileOrWriter
	self pipeDo: [:wr interm pipeFromReader: self toWriter: wr]
		to: fileOrWriter
***Reader >> pipeToWriter: wr
	FixedByteArray basicNew: 4096 ->:buf;
	[self read: buf ->:rdSize, <> 0] whileTrue: [wr write: buf size: rdSize]
***Reader >> pipeTo: fileOrWriter
	self pipeDo: [:wr self pipeToWriter: wr] to: fileOrWriter
***Reader >> pipe
	MemoryStream new ->:result;
	self pipeToWriter: result;
	result seek: 0!
***Reader >> contentLines
	Iterator new init:
		[:doBlock
		[self getLn ->:ln, notNil?] whileTrue: [doBlock value: ln]]!

**AbstractMemoryStream class.
***AbstractMemoryStream >> contentBytes
	size - pos ->:sz;
	FixedByteArray basicNew: sz, basicAt: 0 copyFrom: buf at: pos size: sz!
	
**File class.@
	File features: #(PipeConnectable)
***File >> pipeDo: block
	self readDo: [:rd block value: rd]!
***File >> pipeTo: fileOrWriter
	self pipeDo: [:rd rd pipeTo: fileOrWriter]
***File >> pipe
	self readDo: [:rd rd pipe]!
***File >> contentBytes
	FixedByteArray basicNew: self size ->:result;
	self readDo: [:s s read: result];
	result!
	
**Block class.@
	Block features: #(PipeConnectable)
***Block >> pipeFromReader: rd toWriter: wr
	In ->:savedIn;
	Out ->:savedOut;
	rd ->In;
	wr ->Out;
	[self value] finally:
		[savedIn ->In;
		savedOut ->Out]!

**String class.@
	String features: #(Magnitude PipeConnectable)
***String >> pipeFromReader: rd toWriter: wr
	--useBeforeDeclare: String >> runCmd.
	[self runCmd] pipeFromReader: rd toWriter: wr

**Array class.
***Array >> pipeFromReader: rd toWriter: wr
	self size - 1 timesDo:
		[:i
		rd pipe: (self at: i) ->rd];
	rd pipe: self last to: wr
	
*prompt.
**Prompt.Main class.@
	Object addSubclass: #Prompt.Main instanceVars:
		"type prompt lo hi default satisfyBlock result"
***Prompt.Main >> init: typeArg prompt: promptArg
	typeArg ->type;
	promptArg ->prompt
***Prompt.Main >> between: loArg and: hiArg
	loArg ->lo;
	hiArg ->hi
***Prompt.Main >> default: defaultArg
	defaultArg ->default
***Prompt.Main >> satisfy: blockArg
	blockArg ->satisfyBlock
***Prompt.Main >> inputLine?
	Out0 put: prompt;
	In0 getLn ->result;
	result notNil? and: [result head?: '!'], ifTrue:
		[result size = 1
			ifTrue: [nil ->result]
			ifFalse: [result copyFrom: 1, runICmd; false!]];
	type <> #String and: [result nil?], ifTrue: 
		[Out0 putLn: "illegal eof"; false!];
	default notNil? and: [result = ""], ifTrue: [default ->result; true!];
	type = #Integer ifTrue:
		[[result asInteger ->result] on: Error do:
			[:ei Out0 putLn: ei message; false!]];
	type = #Number ifTrue:
		[[result asNumber ->result] on: Error do:
			[:en Out0 putLn: en message; false!]];
	type = #Boolean ifTrue: 
		[result size = 1 and: ["y1n0" indexOf: result first ->:ix, notNil?],
			ifTrue: [ix // 2 = 0 ->result]
			ifFalse: [Out0 putLn: "not boolean"; false!]];
	lo notNil? ifTrue:
		[result between: lo and: hi, ifFalse: 
			[Out0 putLn: "out of range"; false!]];
	satisfyBlock notNil? ifTrue:
		[satisfyBlock value: result, ifFalse: 
			[Out0 putLn: "unsatisfied"; false!]];
	true!
***Prompt.Main >> makePrompt
	prompt empty? not and: [prompt last = '?'] ->:q?, ifTrue: 
		[prompt copyUntil: prompt size - 1 ->prompt];
	StringWriter new ->:wr;
	wr put: prompt;
	type = #Boolean ifTrue: [wr put: " (y1/n0)"];
	lo notNil? ifTrue: [wr put: " (", put: lo, put: '-', put: hi, put: ')'];
	default notNil? ifTrue:
		[wr put: " [";
		type = #Boolean 
			ifTrue: [wr put: (default ifTrue: ['y'] ifFalse: ['n'])]
			ifFalse: [wr put: default];
		wr put: ']'];	
	q? ifTrue: [wr put: '?'];
	wr put: ' ', asString ->prompt
***Prompt.Main >> conversate
	self makePrompt;
	[self inputLine?] whileFalse;
	result!
	
**Prompt.class class.@
	Object addSubclass: #Prompt.class
***[man.c]
****#en
Enter any string, numeric value, or boolean value line by line in a conversational manner.

Use the predefined global object 'Prompt'.
Do not reconstruct it.

It outputs 'promptArg' to the console and waits for input.
If the input is invalid, it displays a message to that effect and prompts the user to re-enter it.

If you enter a line consisting only of "!", you can enter EOF.
If you enter any command following "!", it will be executed.

If a 'default:' clause is specified, entering only a line break is treated as if 'defaultArg' had been specified.

If 'between:and:' or 'between:until:' clauses are specified, the input must be a valid value within the specified range.

If a 'satisfy:' clause is specified, the result of evaluating 'blockArg' must be 'true'.
****#ja
任意の文字列/数値/論理値を行単位で会話的に入力する。

定義済みグローバルオブジェクトPromptを使用する。
再構築してはならない。

コンソールにpromptArgを出力し、入力待ちとなる。
入力が不正である場合、その旨を表示し再入力を促す。

"!"のみの行を入力すると、EOFを入力出来る。
"!"に続いて任意のコマンドを入力すると実行される。

default:句を指定した場合、改行のみを入力するとdefaultArgが指定されたと見做す。

between:and:及びbetween:until:句を指定した場合、適切な入力範囲の値でなくてはならない。

satisfy:句を指定した場合、入力をblockArgを評価した結果がtrueとならなくてはならない。

***Input String.
****[man.s]
*****#en
Enter a string.

You can also enter EOF, in which case it returns nil.
*****#ja
文字列を入力する。

EOFを入力することも出来、その場合はnilを返す。

****Prompt.class >> getString: promptArg
	Prompt.Main new init: #String prompt: promptArg, conversate!
*****[man.m]

****Prompt.class >> getString: promptArg satisfy: blockArg
	Prompt.Main new init: #String prompt: promptArg,
		satisfy: blockArg,
		conversate!
*****[man.m]
.lineBreak

***Input Integer.
****[man.s]
*****#en
Enter an integer value.

The format and valid range are based on the Mulk language specification, and the base can also be specified.
*****#ja
整数値を入力する。

書式及び有効範囲はMulkの言語仕様に基き、基数の指定も可能。

****Prompt.class >> getInteger: promptArg
	Prompt.Main new init: #Integer prompt: promptArg, conversate!
*****[man.m]

****Prompt.class >> getInteger: promptArg satisfy: blockArg
	Prompt.Main new init: #Integer prompt: promptArg,
		satisfy: blockArg,
		conversate!
*****[man.m]

****Prompt.class >> getInteger: promptArg between: loArg and: hiArg
	Prompt.Main new init: #Integer prompt: promptArg, 
		between: loArg and: hiArg, 
		conversate!
*****[man.m]

****Prompt.class >> getInteger: promptArg between: loArg until: hiArg
	self getInteger: promptArg between: loArg and: hiArg - 1!
*****[man.m]

****Prompt.class >> getInteger: promptArg between: loArg and: hiArg 
		default: defaultArg
	Prompt.Main new init: #Integer prompt: promptArg, 
		between: loArg and: hiArg, 
		default: defaultArg,
		conversate!
*****[man.m]

****Prompt.class >> getInteger: promptArg between: loArg until: hiArg
		default: defaultArg
	self getInteger: promptArg between: loArg and: hiArg - 1 
		default: defaultArg!
*****[man.m]
.lineBreak

***Prompt.class >> getNumber: promptArg
	Prompt.Main new init: #Number prompt: promptArg, conversate!
****[man.m]
*****#en
Enter a numeric value.

The format and valid range are based on the definition of numeric values in the Mulk language specification.
*****#ja
数値を入力する。

書式及び有効範囲はMulk言語仕様の数値の定義に基く。

***input boolean.
****[man.s]
*****#en
Enter a logical value.

"y" or "1" is true; "n" or "0" is false.
No other inputs are accepted.
*****#ja
論理値を入力する。

yまたは1がtrue、nまたは0がfalseとなる。
それ以外の入力は受け付けない。

****Prompt.class >> getBoolean: promptArg
	Prompt.Main new init: #Boolean prompt: promptArg, conversate!
*****[man.m]

****Prompt.class >> getBoolean: promptArg default: defaultArg
	Prompt.Main new init: #Boolean prompt: promptArg, 
		default: defaultArg,
		conversate!
*****[man.m]
.lineBreak

**@
	Mulk at: #Prompt put: Prompt.class new
	
*OptionParser class.@
	Object addSubclass: #OptionParser instanceVars: "dict"
**[man.c]
***#en
command-line option parser.
***#ja
コマンドラインオプションのパーサ。

**[test] Test.OptionParser class.@
	UnitTest addSubclass: #Test.OptionParser instanceVars: "op"
***Test.OptionParser >> setup
	OptionParser new init: "abc:d:" ->op
***Test.OptionParser >> check: list
	op parse: list first ->:args;
	self assert: args asString = (list at: 1);
	self assert: (op at: 'a') = (list at: 2);
	self assert: (op at: 'b') = (list at: 3);
	self assert: (op at: 'c') = (list at: 4);
	self assert: (op at: 'd') = (list at: 5)

**OptionParser >> init: optionsArg
	Dictionary new ->dict;
	0 ->:i;
	[i < optionsArg size] whileTrue:
		[optionsArg at: i ->:ch;
		i + 1 ->i;
		i < optionsArg size and: [optionsArg at: i, = ':'] ->:arg?, ifTrue:
			[i + 1 ->i];
		--(arg?, value)
		dict at: ch put: (Cons new car: arg?)]
***[man.m]
****#en
Initialize the parser.

Specifies a character string listing option characters to be interpreted as optionsArg.
Options with ':' immediately after the specified character have option arguments.
****#ja
パーサを初期化する。

optionsArgとして解釈するオプション文字群を列挙した文字列を指定する。
指定文字の直後に':'が書かれたオプションはオプション引数を持つ。

**OptionParser >> parseMain: args
	0 ->:i;
	[i < args size] whileTrue:
		[args at: i ->:arg;
		arg first <> '-' ifTrue: [i!];
		i + 1 ->i;
		1 ->:j;
		arg at: j, = '-' ifTrue: [i!];
		[j < arg size] whileTrue:
			[arg at: j ->:ch;
			j + 1 ->j;
			dict at: ch ifAbsent: [self error: "unknown option " + ch] ->:t;
			t cdr notNil? ifTrue: [self error: "duplicate option " + ch];
			t car
				ifTrue:
					[j < arg size
						ifTrue: [t cdr: (arg copyFrom: j)]
						ifFalse:
							[i = args size ifTrue:
								[self error: "missing option arg for " + ch];
							t cdr: (args at: i);
							i + 1 ->i];
					arg size ->j]
				ifFalse: [t cdr: true]]];
	args size!

**OptionParser >> parse: args
	self parseMain: args ->:pos;
	args copyFrom: pos!
***[man.m]
****#en
Parse command arguments args.

The return value is an arguments excluding options.
****#ja
コマンド引数を解釈する。

返り値として、オプションを除いた引数が返される。

**OptionParser >> at: chArg
	dict at: chArg ->:t;
	t car ifTrue: [t cdr] ifFalse: [t cdr = true]!
***[man.m]
****#en
Returns whether or not the option chArg was specified in the command argument.

For options with optional arguments, the optional argument if specified.
Otherwise returns nil.
****#ja
オプションchArgがコマンド引数に指定されていたが否かを返す。

オプション引数を持つオプションの場合は、指定されていればオプション引数を。
さもなくばnilを返す。
***[test.m] 1
	self check: #(#("-a" "-c" "carg" "arg") "arg" true false "carg" nil)
***[test.m] 2
	self check: #(#("-accarg" "arg") "arg" true false "carg" nil)
***[test.m] 3
	self check: #(#("-a" "--" "-b") "-b" true false nil nil)

*command interpreter.@
	Mulk addGlobalVar: #Cmd.icmd.trace?, set: false;
	Mulk addGlobalVar: #Cmd.icmd.history

**ExitException class.@
	Exception addSubclass: #ExitException
***[man.c]
****#en
An exception that terminates the command.

If this exception is raised while executing a command, the command is terminated and subsequent processing continues.
****#ja
コマンドを終了させる例外。

コマンドを実行中にこの例外を起こすと、コマンドを終了させ後続の処理を続行する。

**Cmd.Reader class.@
	AheadReader addSubclass: #Cmd.Reader
***Cmd.Reader >> token?
	self skipSpace;
	#(';' '>' '<' '|') includes?: nextChar, ifTrue: [false!];
	nextChar nil? ifTrue: [false!];
	true!
***Cmd.Reader >> nextChar
	self skipSpace;
	nextChar!

**Cmd.Runner class.@
	Object addSubclass: #Cmd.Runner instanceVars: "reader"
***Cmd.Runner >> exec: cmd args: args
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
***Cmd.Runner >> hereDocument: in until: sepr
	MemoryStream new ->:out;
	in contentLinesDo:
		[:ln
		ln = sepr ifTrue: [out seek: 0!];
		out putLn: ln];
	self error: "clip by << failed"
***Cmd.Runner >> runIn: inArg out: outArg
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
***Cmd.Runner >> run: cmdString
	cmdString empty? or: [cmdString first = '#'], ifTrue: [self!];
	Cmd.Reader new init: cmdString ->reader;
	self runIn: In out: Out
***Cmd.Runner >> runi: cmdString
	Cmd.icmd.history notNil? ifTrue: [Cmd.icmd.history addCmd: cmdString];
	[self run: cmdString] on: Error do:
		[:e
		Cmd.icmd.trace? ifTrue: [e printStackTrace];
		Out putLn: e message];
	Cmd.icmd.history notNil? ifTrue: [Cmd.icmd.history checkDir]
	

**Cmd.cmd class.@
	Object addSubclass: #Cmd.cmd instanceVars: "reader"
***Cmd.cmd >> mainLoop
	In contentLinesDo: [:s s runCmd]
***Cmd.cmd >> main: args
	args empty?
		ifTrue: [self mainLoop]
		ifFalse: [args first asFile pipe: [self mainLoop] to: Out]

**Cmd.icmd class.@
	Object addSubclass: #Cmd.icmd
***Cmd.icmd >> mainLoop
	[Prompt getString: "]"  ->:s, notNil?] whileTrue: 
		[s runICmd;
		In0 ->In;
		Out0 ->Out]
***Cmd.icmd >> main: args
	OptionParser new init: "s:" ->:op, parse: args ->args;
	op at: 's' ->:opt, nil?
		ifTrue: 
			["icmd.mc" asWorkFile ->:startup, none? ifTrue: [nil ->startup]] 
		ifFalse: [opt <> "-" ifTrue: [opt asFile ->startup]];
	startup notNil? ifTrue: [startup pipe: "cmd" to: Out];
	args empty?
		ifTrue: [self mainLoop]
		ifFalse: [args asString runCmd]
***Cmd.icmd >> main.trace: args
	args first = "on" ->Cmd.icmd.trace?

*CmdStringBuilder class.@
	Object addSubclass: #CmdStringBuilder
**CmdStringBuilder >> quoteFor: arg
	arg includes?: '"', ifFalse: ['"'!];
	arg includes?: '\'', ifFalse: ['\''!];
	'`'!
**CmdStringBuilder >> build: colArgs
	true ->:first?;
	StringWriter new ->:wr;
	
	colArgs do:
		[:arg
		first? ifFalse: [wr put: ' '];
		first? not and: [arg includes?: ' '],
			ifTrue:
				[self quoteFor: arg ->:q;
				wr put: q, put: arg, put: q]
			ifFalse: [wr put: arg];
		false ->first?];
	wr asString!
	
*api
**[man.s]
***#en
Methods available as an API.
***#ja
APIとして使用可能なメソッド群。

**String >> runCmd
	Cmd.Runner new run: self
***[man.m]
****#en
Run a string as a command line.
****#ja
文字列をコマンド行として実行する。

**String >> runICmd
	Cmd.Runner new runi: self

**Collection >> asCmdString
	CmdStringBuilder new build: self!
***[man.m]
****#en
Generates a command string from the receiver's String array.

The result is a string formed by concatenating the elements, separated by spaces; however, if the second or subsequent elements contain spaces, they are enclosed in the appropriate quotation marks.
****#ja
レシーバーのString列からコマンド文字列を生成する。

要素を空白で区切って結合した文字列になるが、第2要素以降に空白を含む場合、適切な引用符で囲まれる。

