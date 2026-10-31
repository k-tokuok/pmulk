#
#	makefile for djgpp.
#	$Id: mulk djgpp.mak 1689 2026-10-24 Sat 15:39:15 kt $
#
#	make -fdjgpp.mak [build=build.m]
#
.SUFFIXES: .c .o

cc=gcc
uflags=-Wall -Werror -O3 -DNDEBUG
cflags=$(uflags) -c
lflags=$(uflags)
dolink=$(cc) $(lflags) -o $@ $+
dostrip=strip $@
ppflags=dos caseInsensitiveFileName
build?=build.m

.c.o:
	$(cc) $(cflags) $<

all: mulk.exe mulk.mi

addxc.exe: addxc.o
	$(dolink)
	
ibprimsrc=sint.c lpint.c os.c float.c fbarray.c
mulkprimsrc=$(ibprimsrc) term.c

xcobj=std.o heap.o xbarray.o xctype.o splay.o xgetopt.o log.o xarray.o pfd.o \
	osd.o cqueue.o xwchar.o coord.o \
	om.o omd.o gc.o prim.o ir.o lex.o ip.o nm0.o \
	$(mulkprimsrc:%.c=%.o)
xc.a: $(xcobj) addxc.exe
	addxc $(xcobj)

primlist.exe: primlist.o xc.a
	$(dolink)
	
mulkprim.wk: ip.o $(mulkprimsrc) primlist.exe
	primlist ip.c $(mulkprimsrc) >$@
ibprim.wk: ip.c $(ibprimsrc) primlist.exe
	primlist ip.c $(ibprimsrc) >$@
	
ib.exe: ib.o ibprim.o oss.o xc.a
	$(dolink)
pp.exe: pp.o xc.a
	$(dolink)
mtoib.exe: mtoib.o xc.a
	$(dolink)
ib.wk: mtoib.exe pp.exe base.m
	pp ib $(ppflags) <base.m >1.wk
	mtoib 2.wk <1.wk >3.wk
	copy 2.wk+3.wk ib.wk
base.wk: pp.exe base.m
	pp $(ppflags) <base.m >base.wk
base.mi nm.wk nmdef.wk build.wk: \
	ib.exe ib.wk base.wk mulkprim.wk $(build) nmut.m nm.d
	ib 'Mulk load: "$(build)"'

mulk.exe: mulk.o mulkprim.o nm.o xc.a
	$(dolink)
	$(dostrip)
mulk.mi: mulk.exe base.mi
	mulk -ibase.mi 'Mulk load: "build.wk"'
	
test: mulk.exe mulk.mi unittest.m
	mulk unittest base.m

clean:
	del *.o
	del *.a
	del *.wk
	del *.mi
	del *.exe

objsuf=o
include make.d
