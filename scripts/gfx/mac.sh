#!/usr/bin/env bash
set -u
source scripts/common.sh
O=$GITHUB_WORKSPACE/out
F=$O/fract_ol
M=$O/miniRT
T=$O/team-miniRT
W=$GITHUB_WORKSPACE/scripts/gfx/macwin.py
mkdir -p $F/mac $M/mac $T/mac
shotx() { local out=$1 dir=$2 disp=$3 act=$4; { printf '\033[1;32m$\033[0m %s\n' "$disp"; ( cd "$dir" && bash -c "$act" 2>&1 ); } > "$out" 2>/dev/null || true; }
pip3 install -q --break-system-packages pyobjc-framework-Quartz > /tmp/pip.log 2>&1 || pip3 install -q pyobjc-framework-Quartz >> /tmp/pip.log 2>&1
sudo mkdir -p /usr/local/lib /usr/local/include
system_profiler SPDisplaysDataType 2>/dev/null | grep -i resolution > $O/mac-display.txt
cd ~
LOG=$F/mac/run.txt
# 창 캡처: 프로세스가 띄운 창을 찾아 -l 로 창만 찍는다
findwin() { WIN=""; for i in $(seq 1 60); do WIN=$(python3 $W wid "$1"); [ -n "$WIN" ] && break; sleep 0.5; done; echo "win $1: $WIN" >> $LOG; read WID WX WY WW WH <<< "$WIN"; }
capw() { screencapture -x -o -l "$WID" "$1" 2>>$LOG || screencapture -x "$1"; echo "cap $1" >> $LOG; }
start() { "$@" > /tmp/app.log 2>&1 & APP=$!; findwin "$TITLE"; sleep 1; python3 $W click $((WX+WW/2)) $((WY+20)) 2>>$LOG; sleep ${WAIT:-4}; }
stop() { kill $APP 2>/dev/null; wait $APP 2>/dev/null; sleep 0.5; }
scroll() { python3 $W scroll $((WX+$1)) $((WY+$2)) $3 $4 2>>$LOG; sleep 1.5; echo "scroll $*" >> $LOG; }
key() { python3 $W key $1 2>>$LOG; sleep 3; echo "key $1" >> $LOG; }

shot $F/00-env.txt ~ "sw_vers; cc --version | head -1"
shot $F/01-clone.txt ~ "git clone https://github.com/duckgii/fract_ol.git"
shot $F/02-mlx-clone.txt ~ "git clone https://github.com/Db1zz/minilibx_opengl.git"
shot $F/03-mlx-make.txt ~/minilibx_opengl "make"
shot $F/04-mlx-install.txt ~/minilibx_opengl "sudo cp libmlx.a /usr/local/lib/ && sudo cp mlx.h /usr/local/include/ && ls -l /usr/local/lib/libmlx.a /usr/local/include/mlx.h"
shot $F/05-make.txt ~/fract_ol "make"
shot $F/06-ls.txt ~/fract_ol "ls -l fractol"
shotx $F/07-noarg.txt ~/fract_ol "./fractol" "./fractol; echo"
shotx $F/08-badargs.txt ~/fract_ol "./fractol Julia 0.3" "./fractol Julia 0.3; echo"
shotx $F/09-bignum.txt ~/fract_ol "./fractol Julia 5 0.3" "perl -e 'alarm 20; exec @ARGV' ./fractol Julia 5 0.3"
shotx $F/10-notnum.txt ~/fract_ol "./fractol Julia abc 0.3" "perl -e 'alarm 20; exec @ARGV' ./fractol Julia abc 0.3"
cd ~/fract_ol
TITLE=Fractol
start ./fractol Mandelbrot; capw $F/mac/m-mandelbrot.png; screencapture -x $F/mac/desktop-mandelbrot.png; stop
start ./fractol Julia -0.4 0.6; capw $F/mac/m-julia.png; stop
start ./fractol Mandelbrot; scroll 314 472 -1 2; capw $F/mac/m-scroll-neg2.png; scroll 314 472 1 2; capw $F/mac/m-scroll-pos2.png; key 53; sleep 1; (kill -0 $APP 2>/dev/null && echo 'ESC: still running' || echo 'ESC: exited') >> $LOG; stop
shot $F/11-bonus.txt ~/fract_ol "make bonus"
shot $F/12-ls-bonus.txt ~/fract_ol "ls -l fractol"
cd ~/fract_ol
start ./fractol Mandelbrot; capw $F/mac/b-mandelbrot.png; key 123; key 123; key 123; capw $F/mac/b-left3.png; key 12; capw $F/mac/b-color-q.png; key 13; capw $F/mac/b-color-w.png; key 14; capw $F/mac/b-color-e.png; key 15; capw $F/mac/b-color-r.png; stop
start ./fractol Burning_ship; capw $F/mac/b-burning.png; stop
start ./fractol Julia -0.8 0.156; capw $F/mac/b-julia-2.png; stop
shot $F/13-fclean.txt ~/fract_ol "make fclean"
LOG=$M/mac/run.txt
shot $M/01-clone.txt ~ "git clone https://github.com/duckgii/miniRT.git"
shot $M/02-make.txt ~/miniRT "make"
shot $M/03-ls.txt ~/miniRT "ls -l miniRT"
cd ~/miniRT
TITLE=miniRT
WAIT=8 start ./miniRT; capw $M/mac/rt-scene.png; screencapture -x $M/mac/desktop.png; key 53; sleep 1; (kill -0 $APP 2>/dev/null && echo 'ESC: still running' || echo 'ESC: exited') >> $LOG; stop
shot $M/04-fclean.txt ~/miniRT "make fclean"
LOG=$T/mac/run.txt
shot $T/01-clone.txt ~ "git clone https://github.com/team-miniRT/miniRT.git team-miniRT"
shot $T/02-make.txt ~/team-miniRT "make"
shot $T/04-ls.txt ~/team-miniRT "ls -l miniRT"
shotx $T/05-noarg.txt ~/team-miniRT "./miniRT" "perl -e 'alarm 20; exec @ARGV' ./miniRT"
cd ~/team-miniRT
WAIT=40 start ./miniRT b.rt; capw $T/mac/mandatory-b.png; stop
shot $T/03-make-bonus.txt ~/team-miniRT "make bonus"
cd ~/team-miniRT
WAIT=60 start ./miniRT a.rt; capw $T/mac/bonus-a.png; stop
commit_out
