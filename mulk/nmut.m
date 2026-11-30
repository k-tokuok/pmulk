native method utility.
$Id: mulk nmut.m 1706 2026-11-15 Sun 20:13:59 kt $

*nmut tool.@
	Mulk import: #("methdlib" "csvrd");
	Object addSubclass: #Cmd.nmut

*C generator.
**->NMUT.CG.prologue.def
{
	int fp;
	object result;
**->NMUT.CG.prologue
	fp=ip_sp-METHOD_ARGC(m)-1;

**->NMUT.CG.epilogue
lab_return:
	result=STACK(ip_sp-1);
	ip_sp=fp;
	PUSH(result);
}

**->NMUT.CG class.@
	Object addSubclass: #NMUT.CG instanceVars: "method insts inst"
		+ " commonLiterals labs timesdoes"

***NMUT.CG >> setupInsts
	Array new ->insts;
	Set new ->labs;
	Array new ->timesdoes;
	0 ->:p;
	[p < method bytecodeSize] whileTrue:
		[Method.Inst new initMethod: method pos: p ->:i;
		i label notNil? ifTrue: [labs add: i label];
		insts addLast: i;
		i code = #timesDo ifTrue: [timesdoes addLast: i pos];
		p + i size ->p]
		
***generate.
****NMUT.CG >> literalExpr: noArg
	"m->method.u.literal[" + noArg + ']'!
****NMUT.CG >> commonLiteralExpr: arg
	commonLiterals at: arg!
****NMUT.CG >> tempVarExpr: arg
	"STACK(fp+" + arg + ')'!
****NMUT.CG >> instVarExpr: arg
	self tempVarExpr: 0, + "->gobject.elt[" + arg + ']'!
	
****NMUT.CG >> genSend: selExpr argc: argc
	Out put: "send(", put: selExpr, put: ',', put: argc, putLn: ");"
****NMUT.CG >> genPush: expr
	Out put: "PUSH(", put: expr, putLn: ");"
		
****NMUT.CG >> gen.pushCommonLiteral
	self genPush: (self commonLiteralExpr: inst literal)
****NMUT.CG >> gen.pushTempVarShort
	self genPush: (self tempVarExpr: inst opr1)
****NMUT.CG >> gen.send0Short
	self genSend: (self literalExpr: inst opr1) argc: 0
****NMUT.CG >> gen.send1Short
	self genSend: (self literalExpr: inst opr1) argc: 1
****NMUT.CG >> gen.return
	Out putLn: "goto lab_return;"
****NMUT.CG >> gen.pushLiteralShort
	self genPush: (self literalExpr: inst opr1)
****NMUT.CG >> gen.drop
	Out putLn: "ip_sp--;"
****NMUT.CG >> gen.setTempVarShort
	Out put: (self tempVarExpr: inst opr1), putLn: "=STACK(--ip_sp);"

****sendCommon.
*****NMUT.CG >> gen.sendCommon.0
	Out putLn: "send_equal();"
*****NMUT.CG >> gen.sendCommon.1
	Out putLn: "send_plus();"
*****NMUT.CG >> gen.sendCommon.2
	Out putLn: "send_lt();"
*****NMUT.CG >> gen.sendCommon.3
	Out putLn: "STACK(ip_sp-1)=om_boolean(STACK(ip_sp-1)==om_nil);"
*****NMUT.CG >> gen.sendCommon.4
	Out putLn: "STACK(ip_sp-1)=om_boolean(STACK(ip_sp-1)!=om_nil);"
*****NMUT.CG >> gen.sendCommon.5
	Out putLn: "send_inc();"
*****NMUT.CG >> gen.sendCommon.6
	Out putLn: "send_at();"
*****NMUT.CG >> gen.sendCommon.8
	Out putLn: "send_at_put();"
*****NMUT.CG >> gen.sendCommon.9
	Out putLn: "send_byteAt();"
*****NMUT.CG >> gen.sendCommon.10
	Out putLn: "send_not();"
*****NMUT.CG >> gen.sendCommon
	self perform: ("gen.sendCommon." + inst opr1) asSymbol
	
****NMUT.CG >> gen.branchForward
	Out put: "goto lab_", put: inst label, putLn: ';'
****NMUT.CG >> gen.branchFalseForward
	Out put: "if(STACK(ip_sp-1)==om_false) goto lab_", put: inst label,
		putLn: ';'
****NMUT.CG >> gen.branchTrueForward
	Out put: "if(STACK(ip_sp-1)==om_true) goto lab_", put: inst label,
		putLn: ';'
****NMUT.CG >> gen.branchBackward
	Out put: "goto lab_", put: inst label, putLn: ";"
****NMUT.CG >> gen.pushInstanceVarShort
	self genPush: (self instVarExpr: inst opr1)
****NMUT.CG >> gen.setInstanceVarShort
	Out putLn: "{ object self,o;";
	Out put: "self=", put: (self tempVarExpr: 0), putLn: ';';
	Out put: "o=", putLn: "STACK(--ip_sp);";
	Out put: "self->gobject.elt[", put: inst opr1, putLn: "]=o;";
	Out putLn: "gc_refer(self,o); }"
****NMUT.CG >> gen.startTimesDo
	inst pos + 1 ->:n;
	Out put: "cur", put: n, putLn: "=0;";
	Out put: "end", put: n, putLn: "=sint_val(STACK(--ip_sp));"
****NMUT.CG >> gen.timesDo
	inst pos ->:n;
	Out put: "if(cur", put: n, put:"<end", put: n, putLn: ") {";
	inst opr1 <> 0 ifTrue:
		[Out put: (self tempVarExpr: inst opr1), put: "=sint(cur", put: n,
			putLn: ");"];
	Out put: "cur", put: n, putLn: "++;";
	Out putLn: "} else {";
	self genPush: "sint(end" + n + ')';
	Out put: "goto lab_", put: inst label, putLn: ";}"
****NMUT.CG >> gen.dup
	self genPush: "STACK(ip_sp-1)"
****NMUT.CG >> gen.send
	self genSend: (self literalExpr: inst opr2) argc: inst opr1
	
***NMUT.CG >> init
	Dictionary new ->commonLiterals;
	#(	0		"sint(0)"
		1		"sint(1)"
		2		"sint(2)"
		-1		"sint(-1)"
		nil		"om_nil"
		true	"om_true"
		false	"om_false"
		#=		"om_equal"
		#+		"om_plus"
		#<		"om_lt"
		#_inc	"om_inc"
		#at:	"om_at"
		#value:	"om_value"
		#at:put: "om_at_put"
		#byteAt: "om_byteAt" ) ->:ar;
	0 until: ar size by: 2, do:
		[:i commonLiterals at: (ar at: i) put: (ar at: i + 1)]
		
***NMUT.CG >> generate: methodArg id: idArg debug: debug?
	methodArg ->method;
	self setupInsts;
	
	Out put: "NM(", put: idArg, put: ",\"", put: method, putLn: "\")";
	Out put: NMUT.CG.prologue.def;
	timesdoes do: 
		[:n
		Out put: "int cur", put: n, put: ",end", put: n, putLn: ';'];
	Out put: NMUT.CG.prologue;
	method extTempSize timesRepeat: [Out putLn: "PUSH(om_nil);"];
	
	debug? ifTrue: [Out put: "printf(\"", put: method, putLn: "\\n\");"];

	self setupInsts;

	insts do:
		[:i
		i ->inst;
		labs includes?: inst pos, ifTrue: 
			[Out put: "lab_", put: inst pos, putLn: ':'];
		self perform: ("gen." + inst code) asSymbol];
	Out putLn;
	
	Out put: NMUT.CG.epilogue

**Cmd.nmut >> main.cg1: args
	NMUT.CG new ->:nmcg;
	Mulk at: args first asSymbol, methodOf: (args at: 1) asSymbol ->:m;
	nmcg generate: m id: 1 debug: false
**Cmd.nmut >> main.cg: args
	NMUT.CG new ->:nmcg;
	CsvReader new ->:csvrd;
	1 ->:id;
	In contentLines do:
		[:ln
		ln size <> 0 and: [ln first <> '#'], ifTrue:
			[csvrd parseRecord: ln ->:ar;
			Mulk at: ar first asSymbol, methodOf: (ar at: 1) asSymbol ->:m;
			ar size > 2 and: [ar at: 2, = "d"] ->:debug?;
			nmcg generate: m id: id debug: debug?;
			id + 1 ->id]]
		
*make loader.
**->NMUT.LD.prologue
***@
	#(
**->NMUT.LD.epilogue
	) ->:ar;
	ar size timesDo:
		[:i
		ar at: i ->:key;
		key indexOfSubstring: " >> " ->:pos;
		key copyUntil: pos, asSymbol ->:cl;
		key copyFrom: pos + 4, asSymbol ->:sel;
		Mulk at: cl ifAbsent: [nil]->cl, notNil? 
			and: [cl methodOf: sel ->:m, notNil?],
			ifTrue: 
				[Array new ->:literals;
				m literalSize timesDo: 
					[:i2 literals addLast: (m literalAt: i2)];
				Method basicNew: m literalSize,
					initSelector: m selector
					argc: m argc
					belongClass: m belongClass
					primCode: m primCode
					extTempSize: m extTempSize
					contextSize: 0
					bytecode: nil
					literal: literals
					nmid: i + 1 ->m;
				m belongClass addMethod: m]
			ifFalse: [Kernel.nativeMethods at: key put: i + 1]]
**Cmd.nmut >> main.mkld: args
	Out putLn: NMUT.LD.prologue;
	In contentLines do:
		[:ln
		ln indexOf: '"' ->:st;
		ln lastIndexOf: '"' ->:en;
		Out putLn: (ln copyFrom: st until: en + 1)];
	Out putLn: NMUT.LD.epilogue

