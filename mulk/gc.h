/*
	garbage collector.
	$Id: mulk gc.h 1708 2026-11-19 Thu 18:43:44 kt $
*/

extern int gc_new_count;
extern int gc_count;
extern int gc_full_count;

extern object gc_object_new(object xclass,int ext);
extern void gc_refer(object from,object to);
extern void gc_regist_refnew(object o);
extern int gc_mark(object o);
extern void gc_full(void);
extern void gc_chance(void);
extern void gc_init(void);
extern void gc_finish(void);
extern object gc_string(char *s);
