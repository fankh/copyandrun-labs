#!/bin/sh
# 사용: sh xz-trace-lab.sh
# 우분투 22.04, 데비안 12, AlmaLinux 9 컨테이너에 sshd 를 설치하고 같은 폴더의 xz-trace.sh 를 실행한다.
# Git Bash 에서는 경로 변환을 끈다.
export MSYS_NO_PATHCONV=1
for img in ubuntu:22.04 debian:12; do
  echo "== $img"
  docker run --rm -v "$(pwd)":/w $img sh -c "apt-get update -qq >/dev/null 2>&1; DEBIAN_FRONTEND=noninteractive apt-get install -y -qq openssh-server >/dev/null 2>&1; sh /w/xz-trace.sh"
done
echo "== almalinux:9"
docker run --rm -v "$(pwd)":/w almalinux:9 sh -c "dnf install -y -q openssh-server >/dev/null 2>&1; sh /w/xz-trace.sh"
