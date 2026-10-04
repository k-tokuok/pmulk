/*
	terminal for windows.
	$Id: mulk termw.c 1656 2026-09-18 Fri 22:19:55 kt $
*/

#include "std.h"
#include "cqueue.h"
#include "term.h"
#include "om.h"
#include "ip.h"

#include <windows.h>

#ifndef ENABLE_VIRTUAL_TERMINAL_PROCESSING
#define ENABLE_VIRTUAL_TERMINAL_PROCESSING 4
#endif

static int init_p=FALSE;

static HANDLE console_in;
static HANDLE console_out;
static DWORD saved_in_mode;
static DWORD saved_out_mode;
static struct cqueue cq;

static void init(void)
{
	console_in=GetStdHandle(STD_INPUT_HANDLE);
	if(!GetConsoleMode(console_in,&saved_in_mode)) {
		xerror("GetConsoleMode(in) failed.");
	}
	console_out=GetStdHandle(STD_OUTPUT_HANDLE);
	if(!GetConsoleMode(console_out,&saved_out_mode)) {
		xerror("GetConsoleMode(out) failed.");
	}

	init_p=TRUE;
}

static void set_mode(DWORD in,DWORD out)
{
	if(!SetConsoleMode(console_in,in)) xerror("SetConsoleMode(in) failed.");
	if(!SetConsoleMode(console_out,out)) xerror("SetConsoleMode(out) failed.");
}

static void buffer_size(int *w,int *h)
{
	CONSOLE_SCREEN_BUFFER_INFO i;
	GetConsoleScreenBufferInfo(console_out,&i);
	*w=i.srWindow.Right-i.srWindow.Left+1;
	*h=i.srWindow.Bottom-i.srWindow.Top+1;
}

int term_start(void)
{
	int w,h;
	if(!init_p) init();
	set_mode(ENABLE_PROCESSED_INPUT,
		saved_out_mode|ENABLE_VIRTUAL_TERMINAL_PROCESSING);
	cqueue_reset(&cq);
	buffer_size(&w,&h);
	return coord(w,h);
}

void term_finish(void)
{
	set_mode(saved_in_mode,saved_out_mode);
}

static void fetch(void)
{
	INPUT_RECORD input;
	DWORD nread;
	int ch;

	ReadConsoleInput(console_in,&input,1,&nread);
	if(input.EventType!=KEY_EVENT) return;
	if(!input.Event.KeyEvent.bKeyDown) return;
	ch=(unsigned char)(input.Event.KeyEvent.uChar.AsciiChar);
	if(ch==0) ch=-1;
	if(ch==' '&&(GetKeyState(VK_CONTROL)&0x8000)) ch=0;
	if(ch!=-1) cqueue_put(&cq,ch);
}

int term_hit_p(void)
{
	DWORD nevent;
	while(TRUE) {
		GetNumberOfConsoleInputEvents(console_in,&nevent);
		if(nevent==0) break;
		fetch();
	}

	return !cqueue_empty_p(&cq);
}

int term_get(void)
{
	if(term_hit_p()) return cqueue_get(&cq);
	while(TRUE) {
		fetch();
		if(ip_trap_code!=TRAP_NONE) return 3;
		if(!cqueue_empty_p(&cq)) break;
	}
	return cqueue_get(&cq);
}

void term_put(char *p,int size)
{
	DWORD nwrite;
	WriteConsole(console_out,p,size,&nwrite,NULL);
}

void term_goto_xy(int x,int y)
{
	char buf[32];
	int len;
	len=sprintf(buf,"\x1b[%d;%dH",y+1,x+1);
	term_put(buf,len);
}

void term_clear(void)
{
	term_put("\x1b[2J",4);
	term_goto_xy(0,0);
}
