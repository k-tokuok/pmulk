#
#	makefile for openwatcom/dos
#	$Id: mulk ow.mak 1689 2026-10-24 Sat 15:39:15 kt $
#
#	wmake -f ow.mak [build=build.m]
#
#	compiler defines __WATCOMC__ implicit
#
cc=wcl386
cflags=-c -we -dNDEBUG -ox
lflags=-l=dos4g
link=$(cc) $(lflags) -fe=$@ $<
ppflags=dos caseInsensitiveFileName
build=build.m

.c.obj:
	$(cc) $(cflags) $*.c

all: mulk.exe mulk.mi

ibprimsrc=sint.c lpint.c os.c float.c fbarray.c
mulkprimsrc=$(ibprimsrc) term.c
xc.lib: std.obj heap.obj xbarray.obj xctype.obj splay.obj xgetopt.obj log.obj &
	xarray.obj osd.obj pfd.obj cqueue.obj xwchar.obj coord.obj &
	om.obj omd.obj gc.obj prim.obj ir.obj lex.obj ip.obj nm0.obj &
	sint.obj lpint.obj os.obj float.obj fbarray.obj &
	term.obj
	for %i in ($<) do wlib xc.lib +-%i
	
primlist.exe: primlist.obj xc.lib
	$(link)
ibprim.wk: ip.c $(ibprimsrc) primlist.exe
	-primlist ip.c $(ibprimsrc) >$@
mulkprim.wk: ip.c $(mulkprimsrc) primlist.exe
	-primlist ip.c $(mulkprimsrc) >$@

ib.exe: ib.obj ibprim.obj oss.obj xc.lib
	$(link)
pp.exe: pp.obj xc.lib
	$(link)
mtoib.exe: mtoib.obj xc.lib
	$(link)
ib.wk: pp.exe mtoib.exe base.m
	-pp ib $(ppflags) <base.m >1.wk
	-mtoib 2.wk <1.wk >3.wk
	copy 2.wk+3.wk ib.wk
base.wk: pp.exe base.m
	-pp $(ppflags) <base.m >base.wk
base.mi nm.wk nmdef.wk build.wk: &
	ib.exe ib.wk base.wk mulkprim.wk $(build) nmut.m nm.d
	copy << 1.wk
Mulk load: "$(build)"
<<
	-ib <1.wk

mulk.exe: mulk.obj mulkprim.obj nm.obj xc.lib
	$(link)
mulk.mi: mulk.exe base.mi build.wk
	copy << 1.wk
Mulk load: "build.wk"
<<
	-mulk -ibase.mi <1.wk

test: mulk.exe mulk.mi unittest.m
	-mulk unittest base.m
	
clean:
	-del *.obj
	-del *.exe
	-del *.lib
	-del *.wk
	-del *.mi
	
objsuf=obj
!include make.d
