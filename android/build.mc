#android build script.
#$Id: mulk/android build.mc 1691 2026-10-25 Sun 21:08:11 kt $

os.path -s ../mulk ../dll
rm -n mulka0
mkdir mulka0

#create mulkprim.wk.
cat ../mulk/ip.c ../mulk/sint.c ../mulk/lpint.c ../mulk/os.c ../mulk/float.c ../mulk/fbarray.c Mulk/app/src/main/jni/xmain.c | grep ^DEFPR >mulkprim.wk

#create ib.wk and base.wk for ib.
pp unix android ib caseInsensitiveFileName <../mulk/base.m | os -i mtoib 1.wk >2.wk
cat 1.wk 2.wk >ib.wk
pp unix android caseInsensitiveFileName <../mulk/base.m >base.wk

#create nm.wk, nmdef, nmld.m for native method.
os -i ib Loader new loadReader: In <<_
*@
	Mulk load: "base.wk";
	"../mulk" asFile ->Mulk.systemDirectory;
	Mulk import: "cmd"
*@
	reader getLn;
	reader pipe: [Cmd.cmd new main: #()] to: Out
**
grep -e ^; <../mulk/nm.d | nmut.cg >nm.wk
grep ^NM <nm.wk >nmdef.wk
nmut.mkld <nmdef.wk >mulka0/nmld.m
_
#create base.mi
os -i ib Loader new loadReader: In <<_
*@
	Mulk load: "base.wk";
	"../mulk" asFile ->Mulk.systemDirectory;
	Mulk import: #("android" "repl");
	Mulk at: #Console.view in: "c-view", new ->:console;
	Mulk.bootHook addLast: console;
	nil ->Mulk.systemDirectory ->Mulk.workDirectory;
	#Cmd.repl ->Mulk.defaultMainClass;
	Mulk save: "mulka0/base.mi"
_

#cp sources and make zip as assets.
package -s ../mulk mulka0@ul mulka0
mkdir Mulk/app/src/main/assets
zip.c Mulk/app/src/main/assets/mulka0.zip mulka0

