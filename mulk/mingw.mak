#
#	makefile for MinGW-w64 tool chain.
#	$Id: mulk mingw.mak 1688 2026-10-24 Sat 06:33:59 kt $
#	MinGW-w64:
#		https://www.mingw-w64.org/
#	binary releases:
#		https://github.com/niXman/mingw-builds-binaries/releases (gcc)
#		https://github.com/mstorsjo/llvm-mingw/releases (llvm)
#	
#	mingw32-make -fmingw.mak [build=build.m]
#
build?=build.m
cc=gcc
ar=ar
strip=strip

uflags=-Wall -Werror
cflags=$(uflags) -c -O3 -DNDEBUG -DINTR_CHECK_P=1
lflags=$(uflags)
dolink=$(cc) $(lflags) -o$@ $+
dostrip=$(strip) -s $@

.c.o:
	$(cc) $(cflags) $<

ppflags=windows caseInsensitiveFileName

all: mulk.exe mulk.mi 

ibprim=ip.c sint.c lpint.c os.c float.c fbarray.c
mulkprim=$(ibprim) dl.c term.c view.c

xc.a: std.o heap.o xbarray.o xctype.o splay.o xgetopt.o log.o xarray.o \
	cqueue.o iqueue.o xwchar.o coord.o \
	om.o omd.o gc.o prim.o ir.o lex.o nm0.o \
	$(mulkprim:%.c=%.o) \
	osw.o pfw.o csplit.o termw.o vieww.o vkey.o
	-del xc.a
	$(ar) -r $@ $+

primlist.exe: primlist.o xc.a
	$(dolink)
mulkprim.wk: $(mulkprim) primlist.exe
	.\primlist $(mulkprim) >$@
ibprim.wk: $(ibprim) primlist.exe
	.\primlist $(ibprim) >$@
	
ib.exe: ib.o ibprim.o xc.a
	$(dolink)
pp.exe: pp.o xc.a
	$(dolink)
mtoib.exe: mtoib.o xc.a
	$(dolink)
ib.wk: mtoib.exe pp.exe base.m
	.\pp ib $(ppflags) <base.m >1.wk
	.\mtoib 2.wk <1.wk >3.wk
	copy 2.wk+3.wk ib.wk
base.wk: pp.exe base.m
	.\pp $(ppflags) <base.m >base.wk
base.mi nm.wk nmdef.wk build.wk: \
	ib.exe ib.wk base.wk mulkprim.wk $(build) nmut.m nm.d
	.\ib 'Mulk load: "$(build)"'
	
mulk.exe: mulk.o mulkprim.o nm.o xc.a
	$(dolink) -lgdi32
	$(dostrip)
mulk.mi: mulk.exe base.mi build.wk
	.\mulk -ibase.mi 'Mulk load: "build.wk"'

test: mulk.exe mulk.mi unittest.m
	.\mulk unittest base.m

clean:
	-del *.o
	-del *.a
	-del *.wk
	-del *.mi
	-del *.exe

objsuf=o
include make.d
