/*
	interpreter.
	$Id: mulk ip.h 1685 2026-10-22 Thu 17:20:41 kt $
*/

extern int ip_trap_code;
#define TRAP_NONE 0
#define TRAP_INTERRUPT 1 /* ctrl-c */
#define TRAP_QUIT 2 /* for WM_CLOSE, etc */

extern void ip_start(object arg,int fs_size);
extern void ip_mark_object(int full_gc_p);

#if INTR_CHECK_P
extern void ip_intr_check(void);
#endif

/* Kernel property */
extern char *vm_fn;
extern char *image_fn;

#if WINDOWS_P
extern int codepage;
#endif

/* extern for cb */
extern int ip_sp;
extern object ip_stack;

extern void (*nm_table[])(object m);
extern void nm_send(object cl,object sel,int narg);
extern void nm_poll(void);

#define STACK(pos) (ip_stack->farray.elt[pos])
#define PUSH(o) {STACK(ip_sp)=(o);ip_sp++;}

