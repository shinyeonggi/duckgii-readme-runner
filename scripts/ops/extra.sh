#!/usr/bin/env bash
# (사용 안 함) 예전 inception 캡처 보조 스크립트. 현재는 ops.yml에서 직접 캡처한다.
set -u
O=$1
PW=$GITHUB_WORKSPACE/scripts/ops/pw.mjs
node $PW 'https://yeoshin.42.fr/?p=1' $O/13-post.png || true
node $PW login-goto https://yeoshin.42.fr/wp-login.php wpcli change-me-admin https://yeoshin.42.fr/wp-admin/edit.php $O/14-admin-posts.png || true
node $PW login-goto https://yeoshin.42.fr/wp-login.php wpcli change-me-admin https://yeoshin.42.fr/wp-admin/users.php $O/15-admin-users.png || true
