#!/usr/bin/env bash
set -u
source scripts/common.sh
O=$GITHUB_WORKSPACE/out
F=$O/fract_ol
M=$O/miniRT
T=$O/team-miniRT
mkdir -p $F $M $T
shotx() { local out=$1 dir=$2 disp=$3 act=$4; { printf '\033[1;32m$\033[0m %s\n' "$disp"; ( cd "$dir" && bash -c "$act" 2>&1 ); } > "$out" 2>/dev/null || true; }
cd ~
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
( cd ~/fract_ol && ./fractol Mandelbrot > /tmp/f.log 2>&1 & echo $! > /tmp/fpid )
sleep 10
screencapture -x $F/mac-screen.png 2> $F/mac-screen-err.txt
kill $(cat /tmp/fpid) 2>/dev/null
shot $F/11-bonus.txt ~/fract_ol "make bonus"
shot $F/12-ls-bonus.txt ~/fract_ol "ls -l fractol"
shot $F/13-fclean.txt ~/fract_ol "make fclean"
shot $M/01-clone.txt ~ "git clone https://github.com/duckgii/miniRT.git"
shot $M/02-make.txt ~/miniRT "make"
shot $M/03-ls.txt ~/miniRT "ls -l miniRT"
( cd ~/miniRT && ./miniRT > /tmp/m.log 2>&1 & echo $! > /tmp/mpid )
sleep 10
screencapture -x $M/mac-screen.png 2> $M/mac-screen-err.txt
kill $(cat /tmp/mpid) 2>/dev/null
shot $M/04-fclean.txt ~/miniRT "make fclean"
shot $T/01-clone.txt ~ "git clone https://github.com/team-miniRT/miniRT.git team-miniRT"
shot $T/02-make.txt ~/team-miniRT "make"
shot $T/03-make-bonus.txt ~/team-miniRT "make bonus"
shot $T/04-ls.txt ~/team-miniRT "ls -l miniRT"
shotx $T/05-noarg.txt ~/team-miniRT "./miniRT" "perl -e 'alarm 20; exec @ARGV' ./miniRT"
( cd ~/team-miniRT && ./miniRT b.rt > /tmp/t.log 2>&1 & echo $! > /tmp/tpid )
sleep 25
screencapture -x $T/mac-screen.png 2> $T/mac-screen-err.txt
kill $(cat /tmp/tpid) 2>/dev/null
commit_out
