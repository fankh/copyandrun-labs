#!/bin/sh
# 사용: sh shellshock-lab.sh
# 공식 bash 이미지 세 개(3.2, 4.3, 5.2)에서 같은 폴더의 shellshock-check.sh 를 실행한다. 네트워크는 쓰지 않는다.
# Git Bash 에서는 경로 변환을 끈다.
export MSYS_NO_PATHCONV=1
for v in 3.2 4.3 5.2; do
  echo "== bash:$v"
  docker run --rm --network none -v "$(pwd)":/w bash:$v sh /w/shellshock-check.sh
done
