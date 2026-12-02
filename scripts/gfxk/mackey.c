/* CI 전용: X11 키심을 macOS 키코드 값으로 바꿔 돌려준다 (q w e r, 방향키, ESC).
   과제 코드가 macOS 키코드(12~15, 123~126, 53)로 비교하기 때문에 리눅스 빌드에서도 같은 동작을 보려고 쓴다. */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <X11/Xlib.h>
#include <X11/XKBlib.h>

static KeySym mac(KeySym k)
{
	switch (k)
	{
		case 0x71: return 12;
		case 0x77: return 13;
		case 0x65: return 14;
		case 0x72: return 15;
		case 0xff51: return 123;
		case 0xff53: return 124;
		case 0xff54: return 125;
		case 0xff52: return 126;
		case 0xff1b: return 53;
	}
	return k;
}

KeySym XLookupKeysym(XKeyEvent *e, int i)
{
	static KeySym (*r)(XKeyEvent *, int);
	if (!r) r = dlsym(RTLD_NEXT, "XLookupKeysym");
	return mac(r(e, i));
}

KeySym XkbKeycodeToKeysym(Display *d, KeyCode c, int g, int l)
{
	static KeySym (*r)(Display *, KeyCode, int, int);
	if (!r) r = dlsym(RTLD_NEXT, "XkbKeycodeToKeysym");
	return mac(r(d, c, g, l));
}
