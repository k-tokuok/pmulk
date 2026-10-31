/*
	native methods.
	$Id: mulk nm.c 1688 2026-10-24 Sat 06:33:59 kt $
*/
#include "std.h"

#include "om.h"
#include "gc.h"
#include "ip.h"
#include "prim.h"

static void send(object sel,int argc)
{
	nm_send(om_class(STACK(ip_sp-1-argc)),sel,argc);
}

/* common 0 */
static void send_equal(void)
{
	object self,arg;
	int selfsz;
	self=STACK(ip_sp-2);
	arg=STACK(ip_sp-1);
	selfsz=om_size(self);
	if(self==arg
		||(selfsz==SIZE_SINT&&sint_p(arg))
		||selfsz==SIZE_SYMBOL
		||self==om_true||self==om_false
		||(selfsz<SIZE_LAST&&(self->gobject.xclass==om_Char||self->gobject.xclass==om_Class))) {
		ip_sp-=2;
		PUSH(om_boolean(self==arg));
		return;
	}

	send(om_equal,1);
}

/* common 1 */
static void send_plus(void)
{
	object self,arg;
	int ans;
	self=STACK(ip_sp-2);
	arg=STACK(ip_sp-1);
	if(sint_p(self)&&sint_p(arg)) {
		ans=sint_val(self)+sint_val(arg);
		if(sint_range_p(ans)) {
			ip_sp-=2;
			PUSH(sint(ans));
			return;
		}
	}
	send(om_plus,1);
}

/* common 2 */
static void send_lt(void)
{
	object self,arg;
	self=STACK(ip_sp-2);
	arg=STACK(ip_sp-1);
	if(sint_p(self)&&sint_p(arg)) {
		ip_sp-=2;
		PUSH(om_boolean(sint_val(self)<sint_val(arg)));
		return;
	}
	send(om_lt,1);
}

/* common 5 */
static void send_inc(void)
{
	object self;
	int ans;

	self=STACK(ip_sp-1);
	if(sint_p(self)) {
		ans=sint_val(self)+1;
		if(ans<=SINT_MAX) {
			STACK(ip_sp-1)=sint(ans);
			return;
		}
	}
	send(om_inc,0);
}

/* common 6 */
extern int prim_object_basicAt(object self,object *args,object *result);

static void send_at(void)
{
	object self,result;
	int selfsz;

	self=STACK(ip_sp-2);
	selfsz=om_size(self);
	if(selfsz==SIZE_FBARRAY||selfsz==SIZE_FARRAY) {
		if(prim_object_basicAt(self,&STACK(ip_sp-1),&result)==PRIM_SUCCESS) {
			ip_sp-=2;
			PUSH(result);
			return;
		}
	}
	send(om_at,1);
}

/* common 8 */
extern int prim_object_basicAt_put(object self,object *args,object *result);

static void send_at_put(void)
{
	object self,result;
	int selfsz;

	self=STACK(ip_sp-3);
	selfsz=om_size(self);
	result=self;
	if(selfsz==SIZE_FBARRAY||selfsz==SIZE_FARRAY) {
		if(prim_object_basicAt_put(self,&STACK(ip_sp-2),&result)==PRIM_SUCCESS) {
			ip_sp-=3;
			PUSH(result);
			return;
		}
	}
	send(om_at_put,2);
}

/* common 9 */
static void send_byteAt(void)
{
	object self,result;
	int selfsz;

	self=STACK(ip_sp-2);
	selfsz=om_size(self);
	if(selfsz==SIZE_FBARRAY||selfsz==SIZE_STRING||selfsz==SIZE_SYMBOL
			||selfsz==SIZE_FARRAY) {
		if(prim_object_basicAt(self,&STACK(ip_sp-1),&result)==PRIM_SUCCESS) {
			ip_sp-=2;
			PUSH(result);
			return;
		}
	}
	send(om_byteAt,1);
}

/* common 10 */
static void send_not(void)
{
	object self;
	
	self=STACK(ip_sp-1);
	if(self==om_true||self==om_false) STACK(ip_sp-1)=om_boolean(self!=om_true);
	else send(om_not,0);
}

#define NM(id,name) void nm_##id(object m)
#include "nm.wk"
#undef NM

void (*nm_table[])(object m)={
#define NM(id,name) nm_##id,
#include "nmdef.wk"
#undef NM
};
