browse class utility
$Id: mulk classut.m 1668 2026-10-03 Sat 21:08:57 kt $
#ja クラス閲覧ユーティリティ

*[man]
**#en
.caption SYNOPSIS
	classut.list
	classut.hierarchy [CLASS]
.caption DESCRIPTION
A utility that is useful for analyzing and investigating classes.

***classut.list
Print a list of classes that have been loaded into memory.

***classut.hierarchy [CLASS]
Outputs the inheritance hierarchy starting from CLASS.
If no class is specified, the hierarchy starts from Object.

**#ja
.caption 書式
	classut.list
	classut.hierarchy [CLASS]
.caption 説明
クラスの分析/調査に有用なユーティリティ。

***classut.list
メモリ上に読み込み済みのクラスの一覧を出力する。

***classut.hierarchy [CLASS]
CLASSを起点とする継承階層を出力する。
省略時はObjectを起点とする。

*classut tool.@
	Object addSubclass: #Cmd.classut

**Cmd.classut >> sortClasses: arrayArg
	arrayArg sortBy: [:x :y x name asString < y name asString]!

**Cmd.classut >> main.list: args
	Mulk selectAsArray: [:c c kindOf?: Class] ->:ar;
	self sortClasses: ar, do: [:c1 Out putLn: c1 name]

**hierarchy tree.
***Cmd.classut >> hierarchyTree: classArg depth: depthArg
	Out putSpaces: depthArg * 2, put: classArg;
	classArg features ->:fs, notNil? ifTrue: 
		[Out put: " (", put: fs, put: ')'];
	Out putLn;
	classArg subclasses ->:scs, empty? ifTrue: [self!];
	self sortClasses: scs asArray, 
		do: [:c self hierarchyTree: c depth: depthArg + 1]
***Cmd.classut >> main.hierarchy: args
	args empty? ifTrue: [Object] ifFalse: [Mulk at: args first asSymbol]
		->:root;
	self hierarchyTree: root depth: 0
