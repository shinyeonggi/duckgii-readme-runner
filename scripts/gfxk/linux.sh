#!/usr/bin/env bash
set -u
source scripts/common.sh
O=$GITHUB_WORKSPACE/out
F=$O/fract_ol
M=$O/miniRT
mkdir -p $F/img $M/img
echo '== apt'
sudo apt-get update -qq
sudo apt-get install -y -qq xvfb xdotool imagemagick libx11-dev libxext-dev libbsd-dev zlib1g-dev >/dev/null 2>&1
cc -shared -fPIC -o /tmp/mackey.so $GITHUB_WORKSPACE/scripts/gfxk/mackey.c -ldl -lX11
cd ~
git clone -q --depth 1 https://github.com/42Paris/minilibx-linux mlx_linux
make -C mlx_linux > /tmp/mlx.log 2>&1; ls -l mlx_linux/*.a > $F/linux-mlx.txt 2>&1
grep -rn 'KeycodeToKeysym\|XLookupKeysym' mlx_linux/*.c >> $F/linux-mlx.txt 2>&1
git clone -q --depth 1 https://github.com/duckgii/fract_ol
git clone -q --depth 1 https://github.com/duckgii/miniRT
ln -s ~/mlx_linux ~/fract_ol/mlx_linux
ln -s ~/mlx_linux ~/miniRT/mlx_linux
LINK="-Lmlx_linux -lmlx -lXext -lX11 -lm -lz"
CF="-Wall -Wextra -Wno-incompatible-pointer-types"
cd ~/fract_ol
( make -C libft bonus || make -C libft bonus CFLAGS='-Wall -Wextra' ) > $F/linux-libft.txt 2>&1
( make -C printf all || make -C printf all CFLAGS='-Wall -Wextra' ) > $F/linux-printf.txt 2>&1
shot $F/linux-build.txt ~/fract_ol "cc $CF -Imlx_linux mandatory/*.c libft/libft.a printf/libftprintf.a $LINK -o fractol"
shot $F/linux-build-bonus.txt ~/fract_ol "cc $CF -Imlx_linux bonus/*.c libft/libft.a printf/libftprintf.a $LINK -o fractol_bonus"
ls -l fractol fractol_bonus | tee -a $F/linux-build.txt
export DISPLAY=:99
Xvfb :99 -screen 0 1400x1100x24 >/dev/null 2>&1 &
sleep 3
LOG=$F/linux-run.txt
: > $LOG
mean() { timeout 20 convert "$1" -format "%[fx:mean]" info: 2>/dev/null || echo 0; }
start() { echo "== start $*"; LD_PRELOAD=/tmp/mackey.so "$@" > /tmp/app.log 2>&1 & APP=$!; WID=""; for i in $(seq 1 60); do WID=$(timeout 5 xdotool search --name "$TITLE" 2>/dev/null | head -1); [ -n "$WID" ] && break; kill -0 $APP 2>/dev/null || break; sleep 0.5; done; echo "start $* wid=$WID app=$(tr '\n' ' ' < /tmp/app.log)" >> $LOG; [ -n "$WID" ] && timeout 5 xdotool mousemove --window "$WID" 500 450; timeout 5 xdotool windowfocus "$WID" 2>/dev/null; for i in $(seq 1 30); do [ -n "$WID" ] || break; timeout 20 import -window "$WID" /tmp/w.png 2>/dev/null; m=$(mean /tmp/w.png); awk "BEGIN{exit !($m>0.002)}" && break; sleep 1; done; sleep 2; }
grab() { [ -n "$WID" ] || { echo "skip $1 (no window)" >> $LOG; return; }; timeout 20 import -window "$WID" "$IMG/$1.png" && echo "grab $1 mean=$(mean $IMG/$1.png) md5=$(md5sum < $IMG/$1.png | cut -c1-8)" >> $LOG; }
stop() { kill $APP 2>/dev/null; sleep 0.5; kill -9 $APP 2>/dev/null; wait $APP 2>/dev/null; sleep 0.5; }
wheel() { [ -n "$WID" ] || return; timeout 5 xdotool mousemove --window "$WID" $1 $2; for i in $(seq 1 $3); do timeout 5 xdotool click 5; sleep 3; done; echo "wheel $*" >> $LOG; }
wheelup() { [ -n "$WID" ] || return; timeout 5 xdotool mousemove --window "$WID" $1 $2; for i in $(seq 1 $3); do timeout 5 xdotool click 4; sleep 3; done; echo "wheelup $*" >> $LOG; }
key() { timeout 10 xdotool key $1; sleep 3; echo "key $1" >> $LOG; }
esc_check() { key Escape; sleep 1; (kill -0 $APP 2>/dev/null && echo 'ESC: still running' || echo 'ESC: exited') >> $LOG; }
IMG=$F/img
TITLE=Fractol
start ./fractol Mandelbrot; grab m-mandelbrot; wheel 314 472 3; grab m-mandelbrot-zoom3; wheelup 500 500 3; grab m-mandelbrot-zoomout; esc_check; stop
start ./fractol Julia -0.4 0.6; grab m-julia; stop
start ./fractol_bonus Mandelbrot; grab b-mandelbrot; wheel 314 472 2; grab b-mandelbrot-zoom2; wheel 314 472 4; grab b-mandelbrot-zoom6; stop
start ./fractol_bonus Mandelbrot; key Left; key Left; key Left; grab b-move-left3; key Down; key Down; grab b-move-down2; stop
start ./fractol_bonus Mandelbrot; key q; grab b-color-q; key w; grab b-color-w; key e; grab b-color-e; key r; grab b-color-r; esc_check; stop
start ./fractol_bonus Julia -0.4 0.6; grab b-julia-1; stop
start ./fractol_bonus Julia -0.8 0.156; grab b-julia-2; stop
start ./fractol_bonus Julia 0.285 0.01; grab b-julia-3; stop
start ./fractol_bonus Julia -0.70176 -0.3842; grab b-julia-4; stop
start ./fractol_bonus Julia 0 0.8; grab b-julia-5; stop
start ./fractol_bonus Burning_ship; grab b-burning; wheel 60 497 5; grab b-burning-zoom5; stop
cd ~/miniRT
SRC="mandatory/main.c mandatory/utile.c mandatory/vector/vec_div_mul.c mandatory/vector/vec_init.c mandatory/vector/vec_plus_minus.c mandatory/vector/vec_pro.c mandatory/vector/vec_utile.c mandatory/ray/cam.c mandatory/ray/ray.c mandatory/ray/light.c mandatory/ray/phong_light.c mandatory/ray/shadow.c mandatory/sphere/sphere.c mandatory/sphere/object.c mandatory/sphere/plane.c mandatory/sphere/cylinder.c mandatory/hit/hit.c"
shot $M/linux-build.txt ~/miniRT "cc $CF -Imlx_linux $SRC $LINK -o miniRT"
IMG=$M/img
TITLE=miniRT
LOG=$M/linux-run.txt
: > $LOG
start ./miniRT; sleep 3; grab rt-scene; esc_check; stop
rm -f $F/img/b-burning-zoom3.png
ls -la $F/img $M/img >> $F/linux-run.txt 2>&1
cat $F/linux-run.txt $M/linux-run.txt
commit_out
