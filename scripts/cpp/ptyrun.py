import os, pty, sys, time, select
out, d, cmd, inp = sys.argv[1:5]
lines = open(inp, encoding='utf-8').read().split('\n')
if lines and lines[-1] == '':
    lines.pop()
home = os.path.expanduser('~')
disp = d.replace(home, '~', 1)
buf = bytearray()
pid, fd = pty.fork()
if pid == 0:
    os.chdir(d)
    os.execvp('bash', ['bash', '-c', cmd])

def drain(t, cap=8):
    end = time.time() + t
    hard = time.time() + cap
    while time.time() < end and time.time() < hard:
        r, _, _ = select.select([fd], [], [], 0.05)
        if r:
            try:
                data = os.read(fd, 65536)
            except OSError:
                return False
            if not data:
                return False
            buf.extend(data)
            end = max(end, time.time() + 0.15)
    return True

alive = drain(1.2)
for l in lines:
    if not alive:
        break
    os.write(fd, (l + '\n').encode('utf-8'))
    alive = drain(0.35)
if alive:
    drain(2)
try:
    os.kill(pid, 9)
except Exception:
    pass
with open(out, 'a', encoding='utf-8') as f:
    f.write('\x1b[1;34m%s\x1b[0m \x1b[1;32m$\x1b[0m %s\n' % (disp, cmd))
    f.write(buf.decode('utf-8', 'replace').replace('\r\n', '\n'))
