#!/bin/sh
# Renders each frame of screens.html to screens/<name>.png at 780 x 1688 (2x of the 390 x 844 design frame).
# Needs Google Chrome and a network connection (the fonts come from Google Fonts).
# Usage: sh design/ui-reference/render.sh
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
for pair in s01:01-welcome s02:02-account-type s03:03-sign-up-poster s04:04-verify-identity \
  s05:05-verify-uploaded s06:06-verification-result s07:07-verified s10:10-poster-home-empty \
  s11:11-post-job-basics s12:12-post-job-search s13:13-post-job-when-where s14:14-post-job-pay \
  s15:15-poster-home s16:16-job-page s17:17-poster-profile s19:19-log-in s20:20-student-home \
  s21:21-verify-student s22:22-international-status s23:23-international-office s24:24-ai-chat \
  s25:25-student-profile s26:26-edit-profile; do
  id="${pair%%:*}"; name="${pair#*:}"
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=2 \
    --window-size=390,844 --virtual-time-budget=8000 \
    --screenshot="$DIR/screens/$name.png" "file://$DIR/screens.html#$id" >/dev/null 2>&1
  echo "$name.png"
done
