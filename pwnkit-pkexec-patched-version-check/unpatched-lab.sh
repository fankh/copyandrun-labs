#!/bin/sh
# 사용: sh unpatched-lab.sh
# 우분투 20.04 첫 배포판의 패치 전 패키지를 버려지는 컨테이너에 설치하고 같은 두 스크립트로 점검한다.
# 버전과 변경 이력만 읽는다. Git Bash 에서는 경로 변환을 끈다.
export MSYS_NO_PATHCONV=1
docker run --rm -v "$(pwd)":/w ubuntu:20.04 sh -c '
apt-get update -qq >/dev/null 2>&1
DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --allow-downgrades sudo=1.8.31-1ubuntu1 policykit-1=0.105-26ubuntu1 libpolkit-agent-1-0=0.105-26ubuntu1 libpolkit-gobject-1-0=0.105-26ubuntu1 >/dev/null 2>&1
echo "== pkexec"
sh /w/pwnkit-check.sh
echo "== sudo"
sh /w/sudo-check.sh'
