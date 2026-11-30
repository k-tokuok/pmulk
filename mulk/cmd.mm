command-line interpretation and execution
$Id: mulk cmd.mm 1711 2026-11-22 Sun 21:07:45 kt $
#ja コマンド行解釈と実行

*#en
.caption SYNOPSIS
	icmd [OPTION] [COMMAND...]
	icmd.trace (on|off) -- Specifies whether to display stack traces when errors occur.
	cmd [SCRIPT]
.caption DESCRIPTION
The command line is interpreted as a sequence of tokens separated by spaces; the first token is treated as the command name, and the subsequent tokens are treated as arguments to the command or as redirection and pipe specifications.
It supports Unix-like redirection (<, <<, >, >>), pipes (|), and concatenation (;), but these characters must appear at the beginning of a token.
If a token begins with a quote character (', " or `), the text up to the corresponding closing quote is treated as a single token.
Characters other than quotes including backslashes are passed to the command as arguments exactly as they appear.
Lines beginning with '#' are ignored as comments.

It does not support shell variable or wildcard expansion.

Some commands have options.
These are command arguments that begin with a '-' immediately following the command name; each character represents a single function, and multiple functions can be specified at once.
Some options require an option argument, which is specified as a string following the option or as the next command argument.
Arguments that are not options, or those that follow the argument '--', are not treated as options even if they begin with a '-'.

Many commands that handle files allow arguments to be omitted or, with specific options, accept a list of files from standard input.
For this reason, you can use a pipe to feed the output of 'ls' into a command as a substitute for wildcards.
icmd is usually the command executed immediately after Mulk starts up.
If icmd.mc exists in the working directory (Mulk.workDirectory), it is loaded as a script, and then the prompt ']' is displayed, allowing you to interactively enter and execute commands from the command line.
You can also specify the command you want to execute as an argument to the mulk execution module.

'cmd' is responsible for executing scripts; it reads a sequence of commands from standard input or a specified script and executes them.

In many commands that interactively prompt for line input, including 'icmd', entering a line consisting solely of '!' is interpreted as EOF.
Furthermore, you can execute a command by entering it on a line following the '!'.

.caption OPTION
	s SCRIPT -- Loads a SCRIPT instead of icmd.mc. If you specify '-', nothing is loaded.

.caption SEE ALSO
.summary intro
.summary cmdlib

*#ja
.caption 書式
	icmd [オプション] [コマンド...]
	icmd.trace (on|off) -- エラー時のスタックトレース表示の有無を指定する。
	cmd [スクリプト]
	
.caption 説明
コマンド行は空白で区切られたトークン列として解釈され、最初のトークンがコマンド名、それ以降がコマンドに対する引数、リダイレクション・パイプ指定として扱われる。
unix-likeなリダイレクション(<、<<、>、>>)、パイプ(|)、連接(;)に対応するが、これらの文字はトークンの先頭になくてはならない。
トークンの先頭が引用符('、"、`)の場合は後続の対応する引用符までを一つのトークンと見做す。
引用符以外の文字はバックスラッシュを含めてそのまま引数としてコマンドに渡される。
'#'で始まる行はコメントとして無視される。

シェル変数やワイルドカードの展開には対応していない。

コマンドはオプションを持つものがある。
これはコマンド名の直後の'-'で始まるコマンド引数群で、一つの文字で一つの機能を表し、一度に複数の機能を指定できる。
一部のオプションはオプション引数を必要とし、これはオプションに続く文字列、あるいは次のコマンド引数として指定する。
オプションでない、あるいは引数'--'に続く引数は'-'で始まっていてもオプションとは見做されない。

ファイルを扱うコマンドの多くは引数を省略したり、特定のオプションでファイル列を標準入力からから受け取ることが出来る。
このため、lsの出力をパイプでコマンドに入力することでワイルドカードを代替できる。
icmdは通常、mulkの起動直後に実行されるコマンドで、ワークディレクトリ(Mulk.workDirectory)にicmd.mcがあれば、これをスクリプトとして読み込んだ後、プロンプト']'を出力し、会話的にコマンド行の入力・実行を行うことができる。
又、mulk実行モジュールの引数として実行したいコマンドを指定することもできる。

cmdはスクリプトの実行に対応するもので、コマンド列を標準入力もしくは指定されたスクリプトから入力し実行する。

icmdを含む対話的に行入力を求めるコマンドの多くでは'!'のみの行を入力するとEOFとして解釈される。
更に'!'に続けて他のコマンド行を入力することで実行することも出来る。

.caption オプション
	s スクリプト -- icmd.mcの代わりにスクリプトを読み込む。"-"を指定すると何も読み込まない。

.caption 関連項目
.summary intro
.summary cmdlib

