# Xvfb 안에서 macOS 키코드를 흉내 낸다. map: 빈 키코드 200~208에 macOS 키코드 값을 keysym으로 넣는다. press N: 키코드 N을 누른다.
import sys, time
from Xlib import X, display
from Xlib.ext import xtest
d = display.Display()
MAP = {200: 12, 201: 13, 202: 14, 203: 15, 204: 123, 205: 124, 206: 125, 207: 126, 208: 53}
if sys.argv[1] == 'map':
    w = len(d.get_keyboard_mapping(200, 1)[0])
    for kc, ks in MAP.items():
        d.change_keyboard_mapping(kc, [[ks] * w])
    d.sync()
    print('mapped width', w)
else:
    kc = int(sys.argv[2])
    xtest.fake_input(d, X.KeyPress, kc)
    d.sync()
    time.sleep(0.05)
    xtest.fake_input(d, X.KeyRelease, kc)
    d.sync()
