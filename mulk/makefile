#
#	makefile for gnu toolchain.
#	$Id: mulk makefile 1705 2026-11-13 Fri 17:40:44 kt $
#
#	make hostos={cygwin,linux,macosx,minix,freebsd,netbsd,illumos,windows}
#		[dl=on|off] [term=on|off] [view=on|off|sdl] [xft=on|off] 
#		[build=build.m] [cross=|wine]
#		[debug=off|on] [disableSendCommon=off|on]
#	The former is the default.
#	

unixen=cygwin linux macosx minix freebsd netbsd illumos
supportos=$(unixen) windows

ifeq ($(filter $(supportos),$(hostos)),)
$(error illegal hostos)
endif

ifeq ($(hostos),minix)
xft=off
endif

ifeq ($(hostos),macosx)
view=sdl
endif

dl?=on
term?=on
view?=on
xft?=on
setup?=setup.m
debug?=off
disableSendCommon?=off

.SUFFIXES: .c .o

toolprefix=
ccname=cc
cc=$(toolprefix)$(ccname)
ar=$(toolprefix)ar
strip=$(toolprefix)strip

uflags=-Wall -Werror -flto
cflags=$(uflags) -c
lflags=$(uflags)
sflags=-s
dolink=$(cc) $(lflags) -o $@ $+ $(libs)

ifeq ($(debug),on)
uflags+=-g
else
cflags+=-O3 -DNDEBUG
dolink+=; $(strip) $(sflags) $@
endif

.c.o:
	$(cc) $(cflags) $<

ppflags=$(hostos)

ifeq ($(hostos),windows)
ifeq ($(cross),wine)
wine=wine
toolprefix=x86_64-w64-mingw32-
ccname=gcc
uflags+=-mcrtdll=ucrt
endif
ppflags+=caseInsensitiveFileName
xcobjs+=osw.o pfw.o
exe=.exe
termobjs+=termw.o
termprims+=termw.c
endif

ifneq ($(filter $(unixen),$(hostos)),)
ppflags+=unix
xcobjs+=osu.o pfu.o
termobjs+=termu.o
endif

ifeq ($(hostos),cygwin)
ppflags+=caseInsensitiveFileName
termlibs+=-lncurses
xftcflags+=-I/usr/include/freetype2
endif

ifeq ($(hostos),linux)
dllibs+=-ldl
termlibs+=-lncurses
xftcflags+=-I/usr/include/freetype2
endif

ifeq ($(hostos),macosx)
ppflags+=caseInsensitiveFileName
sflags=
termlibs+=-lncurses
viewcflags+=-I/usr/X11/include
xftcflags+=-I/usr/X11/include/freetype2
viewlflags+=-L/usr/X11/lib
endif

ifeq ($(hostos),minix)
ccname=clang
termlibs+=-ltermcap
viewcflags+=-I/usr/pkg/X11R6/include
viewlflags+=-L/usr/pkg/X11R6/lib
endif

ifeq ($(hostos),freebsd)
cflags+=-Wno-error=unused-but-set-variable
libs+=-lm
termlibs=-lcurses
viewcflags+=-I/usr/local/include
xftcflags+=-I/usr/local/include/freetype2
viewlflags+=-L/usr/local/lib
endif

ifeq ($(hostos),netbsd)
termlibs=-lcurses
viewcflags+=-I/usr/X11R7/include
viewlflags+=-L/usr/X11R7/lib
xftcflags+=-I/usr/pkg/include/freetype2
endif

ifeq ($(hostos),illumos)
ccname=gcc
sflags=
termlibs=-lcurses
xftcflags=-I/usr/include/freetype2
endif

ifeq ($(dl),on)
libs+=$(dllibs)
mulkprims+=dl.c
endif

ifeq ($(term),on)
cflags+=$(termcflags)
libs+=$(termlibs)
xcobjs+=$(termobjs)
mulkprims+=term.c $(termprims)
endif

ifeq ($(view),on)
cflags+=$(viewcflags)
lflags+=$(viewlflags)
mulkprims+=view.c
intrCheck=on

ifneq ($(filter $(unixen),$(hostos)),)
#in unixen, use x11
libs+=-lX11
xcobjs+=viewx.o
ifeq ($(xft),on)
cflags+=$(xftcflags) -DXFT_P=1
libs+=-lXft
endif
endif

ifeq ($(hostos),windows)
libs+=-lgdi32 -lws2_32
xcobjs+=vieww.o
endif

endif

ifeq ($(view),sdl)
xcobjs+=views.o
mulkprims+=view.c
libs+=-lSDL2 -lSDL2_ttf
intrCheck=on
endif

ifeq ($(intrCheck),on)
cflags+=-DINTR_CHECK_P=1
endif

ifeq ($(disableSendCommon),on)
ppflags+=disableSendCommon
endif

all: $(mulk) mulk.mi

ibprims=ip.c sint.c lpint.c os.c float.c fbarray.c
ibprim.wk: $(ibprims)
	cat $+ | grep ^DEFPR >$@

mulkprims_all=$(ibprims) $(mulkprims)
mulkprim.wk: $(mulkprims_all)
	cat $+ | grep ^DEFPR >$@

xc.a: std.o heap.o xbarray.o xctype.o splay.o xgetopt.o log.o xarray.o \
	cqueue.o iqueue.o xwchar.o coord.o csplit.o vkey.o \
	om.o omd.o gc.o prim.o ir.o lex.o nm0.o \
	$(mulkprims_all:%.c=%.o) \
	$(xcobjs)
	rm -f $@
	$(ar) -r $@ $+

ib=ib$(exe)
$(ib): ib.o ibprim.o $(ibobjs) xc.a
	$(dolink)
pp=pp$(exe)
$(pp): pp.o xc.a
	$(dolink)
mtoib=mtoib$(exe)
$(mtoib): mtoib.o xc.a
	$(dolink)
ib.wk: $(pp) $(mtoib) base.m
	$(wine) ./$(pp) ib $(ppflags) <base.m >1.wk
	$(wine) ./$(mtoib) 2.wk <1.wk >3.wk
	cat 2.wk 3.wk >$@
base.wk: $(pp) base.m
	$(wine) ./$(pp) $(ppflags) <base.m >$@
base.mi nm.wk nmdef.wk build0.wk build.wk: \
	$(ib) ib.wk base.wk mulkprim.wk $(build) nmut.m nm.d
	$(wine) ./$(ib) 'Mulk load: "$(build)"'
	
mulk=mulk$(exe)
$(mulk): mulk.o mulkprim.o nm.o xc.a
	$(dolink)
mulk.mi: $(mulk) base.mi build.wk
	$(wine) ./$(mulk) -ibase.mi 'Mulk load: "build.wk"'

ipp.o: ip.c
	$(cc) $(cflags) -DIP_PROFILE -DIP_VER=1 -o ipp.o ip.c
mulkp=mulkp$(exe)
$(mulkp): mulk.o ipp.o mulkprim.o xc.a
	$(dolink)

test: $(mulk) mulk.mi unittest.m
	$(wine) ./$(mulk) unittest base.m

mulk0.mi: $(mulk) base.mi build0.wk
	$(wine) ./$(mulk) -i base.mi 'Mulk load: "build0.wk"'
	
#standalone (for now)
#$(target).mi: $(mulk) base.mi $(setup)
#	$(wine) ./$(mulk) -ibase.mi 'Mulk load: "$(setup)", save: "$@"'
#mulks.wk: $(mulk) icmd.mi $(target).mi
#	$(wine) ./$(mulk) -iicmd.mi "mkmulks <$(target).mi >$@"
#targetexe=$(target)$(exe)
#$(targetexe): mulks.o mulkprim.o xc.a
#	$(dolink)
#sall: $(targetexe)
#sclean: clean
#	rm -f $(targetexe)

#oauthlr.
oauthlr=oauthlr$(exe)
$(oauthlr): oauthlr.o xc.a
	$(dolink)

clean:
	rm -f *.o *.a *.wk *.mi
	rm -f $(mulk) $(ib) $(pp) $(mtoib) $(mulkp) $(oauthlr)

allclean: clean
	rm -f *.lck *.log *.mpi *.num
	
objsuf=o
include make.d
