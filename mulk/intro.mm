introduction
$Id: mulk intro.mm 1712 2026-11-23 Mon 19:44:45 kt $
#ja はじめに

*#en
Mulk is the name of an object-oriented programming language, encompassing its interpreter and the collective set of tools and libraries written in Mulk itself.

It uses a UNIX-style command-line interface and offers a certain degree of compatibility with the behavior of a command interpreter (shell) including executable programs, the argument system, handling of the current directory, redirection, and pipes?as well as with commands for file operations and various filters.
Typically, when the system starts up, the following prompt is displayed, and it waits for input.

	]

Here, enter a command at the command line and press ENTER to execute it.

Online manuals using the man command are supported, as in UNIX.

	] man TOPIC

The following is a list of topics for the main items.

.summary man
.summary cmd
.summary lang
.summary base

The following command displays a list of available tool commands.

	] man.whatis -p tool

*#ja
Mulkはオブジェクト指向プログラミング言語の名称であり、その処理系とMulk自身で記述された各種ツール、ライブラリ群の総体です。

UNIX風のコマンドラインインタフェースを採用しており、コマンドとして実行可能な各種プログラム、引数の仕組み、カレントディレクトリの扱い、リダイレクション、パイプといったコマンドインタプリタ(シェル)の動作、ファイル操作や各種フィルタといったコマンド群にはある程度の互換性があります。
通常、起動すると次のプロンプトが出力され、入力待ちとなります。

	]
	
ここで、コマンド行を入力しENTERを打鍵すると実行されます。

UNIX同様manコマンドによるオンラインマニュアルをサポートしています。

	] man 項目名

以下に主要な項目についてトピックを示します。

.summary man
.summary cmd
.summary lang
.summary base

以下のコマンドで使用可能なツールコマンドの一覧が表示されます。

	] man.whatis -p tool

