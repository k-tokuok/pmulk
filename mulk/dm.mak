#
#	Makefile for Digital Mars C
#	$Id: mulk dm.mak 1688 2026-10-24 Sat 06:33:59 kt $
#
#	copy /y dm.mak+make.d make.wk
#	make -fmake.wk [build=build.m]
#
#	compiler defines __DMC__ implicit.
#

cc=dmc
uflags=-WA
cflags=$(uflags) -c -o -wx -w7 -DNDEBUG -DINTR_CHECK_P=1
lflags=$(uflags)
link=$(cc) $(lflags) -o$@ $** gdi32.lib
ppflags=windows caseInsensitiveFileName
build=build.m

.c.obj:
	$(cc) $(cflags) $<

all: mulk.exe mulk.mi

ibprimsrc=ip.c sint.c lpint.c os.c float.c fbarray.c
mulkprimsrc=$(ibprimsrc) term.c dl.c view.c

xc.lib: std.obj heap.obj xbarray.obj xctype.obj splay.obj xgetopt.obj log.obj \
	xarray.obj osw.obj pfw.obj cqueue.obj iqueue.obj xwchar.obj coord.obj \
	csplit.obj termw.obj vieww.obj \
	om.obj omd.obj gc.obj prim.obj ir.obj lex.obj \
	ip.obj nm0.obj sint.obj lpint.obj os.obj float.obj fbarray.obj \
	term.obj dl.obj view.obj vkey.obj
	lib -c $@ $**

primlist.exe: primlist.obj xc.lib
	$(link)
mulkprim.wk: $(mulkprimsrc) primlist.exe
	cmd /c ".\primlist $(mulkprimsrc) >$@"
ibprim.wk: $(ibprimsrc) primlist.exe
	cmd /c ".\primlist $(ibprimsrc) >$@"
	
ib.exe: ib.obj ibprim.obj xc.lib
	$(link)
pp.exe: pp.obj xc.lib
	$(link)
mtoib.exe: mtoib.obj xc.lib
	$(link)
ib.wk: mtoib.exe pp.exe base.m
	cmd /c ".\pp ib $(ppflags) <base.m | .\mtoib 1.wk >2.wk"
	copy 1.wk+2.wk $@
base.wk: pp.exe base.m
	cmd /c ".\pp $(ppflags) <base.m >$@"
base.mi nm.wk nmdef.wk build.wk: \
	ib.exe ib.wk base.wk mulkprim.wk $(build) nmut.m nm.d
	.\ib "Mulk load: \"$(build)\""
	
mulk.exe: mulk.obj mulkprim.obj nm.obj xc.lib
	$(link)
mulk.mi: mulk.exe base.mi build.wk
	.\mulk -ibase.mi "Mulk load: \"build.wk\""

test: mulk.exe mulk.mi unittest.m
	.\mulk unittest base.m

clean:
	del *.obj *.exe *.lib *.wk *.mi *.exe *.map

objsuf=obj
#concat make.d
