#!/usr/bin/env bash
# inception: 글 화면과 글 목록 캡처 (워크플로에서 호출)
set -u
O=$1
PW=$GITHUB_WORKSPACE/scripts/ops/pw.mjs
node $PW 'https://yeoshin.42.fr/?p=1' $O/13-post.png || true
node $PW login-goto https://yeoshin.42.fr/wp-login.php wpcli change-me-admin https://yeoshin.42.fr/wp-admin/edit.php $O/14-admin-posts.png || true
node $PW login-goto https://yeoshin.42.fr/wp-login.php wpcli change-me-admin https://yeoshin.42.fr/wp-admin/users.php $O/15-admin-users.png || true
