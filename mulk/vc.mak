#
#	Makefile for Visual-C
#	$Id: mulk vc.mak 1707 2026-11-16 Mon 21:32:22 kt $
#
#	nmake /fvc.mak [build=build.m]
#
#	compiler defines _MSC_VER implicit.
#

.SUFFIXES: .c .obj

!IFNDEF build
build=build.m
!ENDIF

cc=cl
uflags=/O2 /W3 /WX /MD /GL
cflags=$(uflags) /c /DNDEBUG /DINTR_CHECK_P=1
lflags=$(uflags)
link=$(cc) $(lflags) $** user32.lib gdi32.lib /link /LTCG /OUT:$@
find=%windir%\system32\find

ppflags=windows caseInsensitiveFileName

.c.obj:
	$(cc) $(cflags) $<

all: mulk.exe mulk.mi

ibprimsrc=ip.c sint.c lpint.c os.c float.c fbarray.c
ibprim.wk: $(ibprimsrc)
	del 1.wk
	for %i in ($**) do type %i >>1.wk
	$(find) "DEFPR" <1.wk >$@

mulkprimsrc=$(ibprimsrc) term.c dl.c view.c
mulkprim.wk: $(mulkprimsrc)
	del 1.wk
	for %i in ($**) do type %i >>1.wk
	$(find) "DEFPR" <1.wk >$@

xc.lib: std.obj heap.obj xbarray.obj xctype.obj splay.obj xgetopt.obj log.obj \
	xarray.obj osw.obj pfw.obj cqueue.obj iqueue.obj xwchar.obj coord.obj \
	csplit.obj termw.obj view.obj \
	om.obj omd.obj gc.obj prim.obj ir.obj lex.obj \
	ip.obj nm0.obj sint.obj lpint.obj os.obj float.obj fbarray.obj \
	term.obj dl.obj vieww.obj vkey.obj
	lib /out:$@ $**

ib.exe: ib.obj ibprim.obj xc.lib
	$(link)
pp.exe: pp.obj xc.lib
	$(link)
mtoib.exe: mtoib.obj xc.lib
	$(link)
ib.wk: mtoib.exe pp.exe base.m
	.\pp ib $(ppflags) <base.m | .\mtoib 1.wk >2.wk
	copy 1.wk+2.wk $@
base.wk: pp.exe base.m
	.\pp $(ppflags) <base.m >$@
base.mi nm.wk nmdef.wk build0.wk build.wk: \
	ib.exe ib.wk base.wk mulkprim.wk $(build) cmdlib.m nmut.m nm.d
	.\ib "Mulk load: \"$(build)\""

mulk.exe: mulk.obj mulkprim.obj nm.obj xc.lib
	$(link) 
mulk.mi: mulk.exe base.mi build.wk
	.\mulk -ibase.mi "Mulk load: \"build.wk\""

test: mulk.exe mulk.mi unittest.m
	.\mulk unittest base.m

#mulk0.mi -- non native method image.
mulk0.mi: mulk.exe base.mi build0.wk
	.\mulk -ibase.mi "Mulk load: \"build0.wk\""
	
#profile
ipp.obj: ip.c
	$(cc) $(cflags) -DIP_PROFILE -DIP_VER=1 /Fo:ipp.obj ip.c
mulkp.exe: mulk.obj ipp.obj mulkprim.obj xc.lib
	$(link)
clean:
	del *.obj *.lib *.wk *.mi *.exe

objsuf=obj
!INCLUDE make.d
