# macOS 창 찾기, 마우스 휠, 키 입력 (Quartz)
# wid NAME            -> "<id> <x> <y> <w> <h>"
# scroll X Y DY N     -> (화면 좌표) 로 커서 이동 후 휠 N번
# key CODE            -> 키코드 누르기
# click X Y           -> 왼쪽 클릭(창 활성화)
import sys, time
import Quartz as Q

def post(ev):
    Q.CGEventPost(Q.kCGHIDEventTap, ev)

cmd = sys.argv[1]
if cmd == 'wid':
    name = sys.argv[2]
    best = None
    for w in Q.CGWindowListCopyWindowInfo(Q.kCGWindowListOptionAll, Q.kCGNullWindowID) or []:
        if w.get('kCGWindowName', '') == name or w.get('kCGWindowOwnerName', '') == name:
            b = w.get('kCGWindowBounds', {})
            if b.get('Width', 0) >= 300 and w.get('kCGWindowLayer', 1) == 0:
                best = (w['kCGWindowNumber'], int(b['X']), int(b['Y']), int(b['Width']), int(b['Height']))
                break
    if best:
        print(*best)
elif cmd == 'move':
    x, y = float(sys.argv[2]), float(sys.argv[3])
    post(Q.CGEventCreateMouseEvent(None, Q.kCGEventMouseMoved, (x, y), 0))
elif cmd == 'click':
    x, y = float(sys.argv[2]), float(sys.argv[3])
    post(Q.CGEventCreateMouseEvent(None, Q.kCGEventMouseMoved, (x, y), 0)); time.sleep(0.2)
    post(Q.CGEventCreateMouseEvent(None, Q.kCGEventLeftMouseDown, (x, y), 0)); time.sleep(0.05)
    post(Q.CGEventCreateMouseEvent(None, Q.kCGEventLeftMouseUp, (x, y), 0))
elif cmd == 'scroll':
    x, y, dy, n = float(sys.argv[2]), float(sys.argv[3]), int(sys.argv[4]), int(sys.argv[5])
    post(Q.CGEventCreateMouseEvent(None, Q.kCGEventMouseMoved, (x, y), 0)); time.sleep(0.3)
    for _ in range(n):
        post(Q.CGEventCreateScrollWheelEvent(None, Q.kCGScrollEventUnitLine, 1, dy))
        time.sleep(2.5)
elif cmd == 'key':
    k = int(sys.argv[2])
    post(Q.CGEventCreateKeyboardEvent(None, k, True)); time.sleep(0.05)
    post(Q.CGEventCreateKeyboardEvent(None, k, False))
