#!/usr/bin/env bash
# team-miniRT/miniRT 를 Xvfb + minilibx-linux로 빌드해 .rt 장면을 렌더링하고 창을 캡처한다 (CI 전용 링크)
set -u
source scripts/common.sh
O=$GITHUB_WORKSPACE/out
T=$O/team-miniRT
mkdir -p $T/img
XK=$GITHUB_WORKSPACE/scripts/gfx/xkey.py
SC=$GITHUB_WORKSPACE/scripts/gfx/scenes
sudo apt-get update -qq
sudo apt-get install -y -qq xvfb xdotool imagemagick libx11-dev libxext-dev libbsd-dev zlib1g-dev python3-xlib >/dev/null 2>&1
cd ~
git clone -q --depth 1 https://github.com/42Paris/minilibx-linux mlx_linux
make -C mlx_linux > /tmp/mlx.log 2>&1
git clone -q --depth 1 https://github.com/team-miniRT/miniRT
cd ~/miniRT
ln -s ~/mlx_linux mlx_linux
mkdir -p scenes && cp $SC/*.rt scenes/
make -C libft > $T/linux-libft.txt 2>&1 || make -C libft CFLAGS='-Wall -Wextra' >> $T/linux-libft.txt 2>&1
MSRC=$(make --no-print-directory --eval='print: ; @echo $(PARSER_SRCS) $(VEC_SRCS) $(RAY_SRCS) $(HIT_SRCS) $(UTILES_SRCS) $(OBJECTS_SRCS) $(SRCS_SRCS)' print)
BSRC="$(make --no-print-directory --eval='print: ; @echo $(BONUS_PARSER_SRCS) $(BONUS_VEC_SRCS) $(BONUS_RAY_SRCS) $(BONUS_HIT_SRCS) $(BONUS_UTILES_SRCS) $(BONUS_OBJECTS_SRCS)' print) bonus_file/main_bonus.c"
LINK="libft/libft.a -Lmlx_linux -lmlx -lXext -lX11 -lm -lz -pthread"
CF="-Wall -Wextra -Wno-incompatible-pointer-types -O2"
cc $CF -Imlx_linux -Imandatory/include -Ilibft $MSRC $LINK -o miniRT > $T/linux-build.txt 2>&1
cc $CF -Imlx_linux -Ibonus_file/include -Ilibft $BSRC $LINK -o miniRT_bonus > $T/linux-build-bonus.txt 2>&1
ls -l miniRT miniRT_bonus | tee -a $T/linux-build.txt
tail -20 $T/linux-build.txt $T/linux-build-bonus.txt
export DISPLAY=:99
Xvfb :99 -screen 0 2000x1200x24 >/dev/null 2>&1 &
sleep 3
timeout 20 python3 $XK map > /dev/null 2>&1
LOG=$T/linux-run.txt
: > $LOG
mean() { timeout 20 convert "$1" -format "%[fx:mean]" info: 2>/dev/null || echo 0; }
render() { # name binary scene
  local name=$1 bin=$2 scene=$3 m=0
  echo "== render $name"
  ./$bin $scene > /tmp/app.log 2>&1 & APP=$!
  WID=""; for i in $(seq 1 60); do WID=$(timeout 5 xdotool search --name miniRT 2>/dev/null | head -1); [ -n "$WID" ] && break; kill -0 $APP 2>/dev/null || break; sleep 0.5; done
  timeout 5 xdotool windowmove "$WID" 0 0 2>/dev/null
  local t0=$SECONDS ok=0
  for i in $(seq 1 200); do
    [ -n "$WID" ] || break
    kill -0 $APP 2>/dev/null || break
    timeout 20 import -window "$WID" /tmp/w.png 2>/dev/null
    m=$(mean /tmp/w.png)
    if awk "BEGIN{exit !($m>0.003)}"; then sleep 3; timeout 20 import -window "$WID" $T/img/$name.png; ok=1; break; fi
    sleep 2
  done
  echo "$name bin=$bin scene=$scene wid=$WID ok=$ok sec=$((SECONDS-t0)) mean=$m log=$(tr '\n' ' ' < /tmp/app.log)" | tee -a $LOG
  kill $APP 2>/dev/null; sleep 0.5; kill -9 $APP 2>/dev/null; wait $APP 2>/dev/null; sleep 0.5
}
for f in a b cam_test cones two_lights; do render repo-$f miniRT_bonus $f.rt; done
for f in $(ls scenes | sed 's/\.rt$//'); do render demo-$f miniRT_bonus scenes/$f.rt; done
render mandatory-b miniRT b.rt
printf 'A 0.2 255,255,255\nC 0,0,-20 0,0,1 70\nL -10,10,-10 0.7 255,255,255\nsp 0,0 10 255,0,0\n' > scenes/err_bad_line.rt
printf 'A 0.2 255,255,255\nL -10,10,-10 0.7 255,255,255\nsp 0,0,10 10 255,0,0\n' > scenes/err_no_camera.rt
printf 'A 0.2 255,255,255\nA 0.3 255,255,255\nC 0,0,-20 0,0,1 70\nL -10,10,-10 0.7 255,255,255\n' > scenes/err_two_ambient.rt
printf 'A 0.2 255,255,255\nC 0,0,-20 0,0,1 70\nL -10,10,-10 0.7 255,255,255\nbox 0,0,10 10 255,0,0\n' > scenes/err_unknown.rt
cp scenes/01_sphere.rt scenes/scene.txt
E=$T/err; mkdir -p $E
shot $E/01-noarg.txt ~/miniRT "timeout 10 ./miniRT"
shot $E/02-ext.txt ~/miniRT "timeout 10 ./miniRT scenes/scene.txt"
shot $E/03-nofile.txt ~/miniRT "timeout 10 ./miniRT nothing.rt"
shot $E/04-badline.txt ~/miniRT "cat scenes/err_bad_line.rt; timeout 10 ./miniRT scenes/err_bad_line.rt"
shot $E/05-nocam.txt ~/miniRT "cat scenes/err_no_camera.rt; timeout 10 ./miniRT scenes/err_no_camera.rt"
shot $E/06-twoamb.txt ~/miniRT "cat scenes/err_two_ambient.rt; timeout 10 ./miniRT scenes/err_two_ambient.rt"
shot $E/07-unknown.txt ~/miniRT "cat scenes/err_unknown.rt; timeout 10 ./miniRT scenes/err_unknown.rt"
mogrify -resize '1280x1280>' $T/img/*.png 2>/dev/null
ls -la $T/img | tee -a $LOG
commit_out
