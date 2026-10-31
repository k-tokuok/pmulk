method lib
$Id: mulk methdlib.m 1685 2026-10-22 Thu 17:20:41 kt $

*[man]
.caption DESCRIPTION
A library related to the internal structure of 'Method'.

*GlobalObjectDict.class.@
	Object addSubclass: #GlobalObjectDict.class instanceVars: "dict"
**GlobalObjectDict.class >> init
	Dictionary new ->dict;
	#(Nil Boolean Number String Class) ->:avoid;
	Mulk keysAndValuesDo:
		[:k :v
		avoid anySatisfy?: [:c v kindOf?: c], ifFalse: [dict at: v put: k]]
**GlobalObjectDict.class >> explain: arg
	dict at: arg ifAbsent: [arg describe!], asString!
**@
	Mulk at: #GlobalObjectDict put: GlobalObjectDict.class new
	
*Method.Inst class.@
	Object addSubclass: #Method.Inst instanceVars:
		"method pos code size opr1 opr2 literal label varName argc"
**accessing.
***Method.Inst >> method
	method!
***Method.Inst >> pos
	pos!
***Method.Inst >> code
	code!
***Method.Inst >> opr1
	opr1!
***Method.Inst >> opr2
	opr2!
***Method.Inst >> literal
	literal!
***Method.Inst >> label
	label!
***Method.Inst >> varName
	varName!
***Method.Inst >> argc
	argc!
***Method.Inst >> size
	size!
***Method.Inst >> pushLiteral?
	code = #pushLiteral | (code = #pushLiteralShort) 
		| (code = #pushCommonLiteral)!
***Method.Inst >> send?
	code = #send | (code = #sendSuper) | (code = #send0Short) 
		| (code = #send1Short) | (code = #sendCommon)!
**Method.Inst >> decodeOpcode
	method bytecodeAt: pos ->:byte;
	byte >> 4 ->:hi;
	byte & 0xf ->:lo;
	1 ->size;
	hi = 0 ifTrue:
		[#( #pushInstanceVar #pushContextVar #pushTempVar #pushLiteral
			#setInstanceVar #setContextVar #setTempVar #branchBackward
			#drop #exit #return #dup) at: lo ->code;
		lo <= 7 ifTrue:
			[method bytecodeAt: pos + 1 ->opr1;
			2 ->size]!];
	hi = 4 ifTrue:
		[#(	#branchForward #branchTrueForward #branchFalseForward #startTimesDo
			#timesDo #break) at: lo ->code;
		lo <= 2 ifTrue:
			[method bytecodeAt: pos + 1 ->opr1;
			2 ->size];
		lo = 4 ifTrue:
			[method bytecodeAt: pos + 1 ->opr1;
			method bytecodeAt: pos + 2 ->opr2;
			3 ->size]!];
	#(	nil #send #sendSuper #block nil #pushInstanceVarShort
		#pushContextVarShort #pushTempVarShort #pushLiteralShort
		#setInstanceVarShort #setContextVarShort #setTempVarShort
		#send0Short #send1Short #sendCommon #pushCommonLiteral) at: hi ->code;
	lo ->opr1;
	hi <= 3 ifTrue:
		[method bytecodeAt: pos + 1 ->opr2;
		2 ->size]

**Method.Inst >> = objectArg
	objectArg kindOf?: Method.Inst, ifFalse: [false!];
	self hash <> objectArg hash ifTrue: [false!];
	objectArg method ->:m;
	method belongClass name = m belongClass name,
		and: [method selector = m selector],
		and: [pos = objectArg pos]!
***Method.Inst >> decodeOperand
	#(#pushContextVar #pushTempVar #setContextVar #setTempVar
		#pushContextVarShort #pushTempVarShort #setContextVarShort
		#setTempVarShort) includes?: code, 
		ifTrue: [method varName: opr1 ->varName!];
	#(#pushInstanceVar #setInstanceVar #pushInstanceVarShort 
		#setInstanceVarShort) includes?: code, 
		ifTrue: [method belongClass allInstanceVars at: opr1 ->varName!];
	code = #pushLiteral | (code = #pushLiteralShort) ifTrue:
		[method literalAt: opr1 ->literal!];
	code = #send | (code = #sendSuper) ifTrue:
		[opr1 ->argc;
		method literalAt: opr2 ->literal];
	code = #send0Short | (code = #send1Short) ifTrue:
		[method literalAt: opr1 ->literal;
		code = #send0Short ifTrue: [0] ifFalse: [1] ->argc!];
	code = #pushCommonLiteral ifTrue: 
		[#(0 1 2 -1 nil true false) at: opr1 ->literal!];
	code = #sendCommon ifTrue: 
		[#(#= #+ #< #nil? #notNil? #_inc #at: #value: #at:put: #byteAt: #not)
			at: opr1 ->literal;
		#(1 1 1 0 0 0 1 1 2 1 0) at: opr1 ->argc!];
	code = #branchBackward ifTrue: [pos + size - opr1 ->label!];
	#(#branchForward #branchTrueForward #branchFalseForward) includes?: code,
		ifTrue: [pos + size + opr1 ->label!];
	code = #block | (code = #timesDo) ifTrue: [pos + size + opr2 ->label!]
***Method.Inst >> initMethod: methodArg pos: posArg
	methodArg ->method;
	posArg ->pos;
	self decodeOpcode;
	self hash: method belongClass name hash ^ method selector hash 
		^ (pos & 0xfffff);
	self decodeOperand
		
**Method.Inst >> explain
	StringWriter new ->:wr;
	wr put: pos, put: ' ', put: code;
	opr1 notNil? ifTrue:
		[wr put: '(', put: opr1;
		opr2 notNil? ifTrue: [wr put: ',', put: opr2];
		wr put: ") ";
		self pushLiteral? ifTrue:
			[wr put: (GlobalObjectDict explain: literal)];
		self send? ifTrue:
			[wr put: literal, put: '/', put: argc];
		self label notNil? ifTrue: [wr put: label];
		self varName notNil? ifTrue: [wr put: varName]];
	wr asString!
	
*Method extra methods.
**Method >> contextSize
	attr >> 12 & 0xff!

**Method >> primitive?
	self primCode <> 0x3ff {METHOD_MAX_PRIM}!
**Method >> primName
	self primCode ->:code;
	code < 0x200 {METHOD_INSTANCE_VAR_GETTER} ifTrue:
		[Kernel.primitives keysAndValuesDo:
			[:k :v
			v = code ifTrue: [k!]]];
	code < 0x300 {METHOD_INSTANCE_VAR_SETTER} ifTrue:
		["getInstanceVar " + (code - 0x200)!];
	"setInstanceVar " + (code - 0x300)!
**Method >> nmid
	bytecodeSize >> 12 {METHOD_NMID_POS}!
**Method >> bytecodeStart
	self literalSize * Kernel ptrByteSize!
**Method >> varName: ix
	ix = 0 ifTrue: ["self"!];
	ix - 1 ->ix;
	ix < self argc ifTrue: ["a" + ix!];
	"t" + (ix - self argc)!
**Method >> nvars
	self contextSize ->:result, = 0 ifTrue:
		[self argc + 1 + self extTempSize ->result];
	result!
**Method >> dump
	self primitive? ifTrue: 
		[Out putLn: "primitive: " + self primName];
	0 ->:p;
	[p < self bytecodeSize] whileTrue:
		[Method.Inst new initMethod: self pos: p ->:i;
		Out putLn: i explain;
		p + i size ->p]
	
