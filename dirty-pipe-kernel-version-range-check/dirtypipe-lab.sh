#!/bin/sh
# 사용: sh dirtypipe-lab.sh
# 컨테이너는 호스트 커널을 그대로 쓴다. 호스트 커널, 경계값, 배포판 커널 이름, 패키지 버전 비교를 차례로 점검한다.
# Git Bash 에서는 경로 변환을 끈다.
export MSYS_NO_PATHCONV=1
docker run --rm --network none -v "$(pwd)":/w ubuntu:20.04 sh -c '
echo "== 호스트 커널"
sh /w/dirtypipe-check.sh
echo "== 상류 커널 경계값"
for v in 5.7.19 5.8.0 5.10.101 5.10.102 5.11.0 5.13.19 5.14.21 5.15.24 5.15.25 5.16.10 5.16.11 5.17.0; do sh /w/dirtypipe-check.sh $v; done
echo "== 배포판 커널"
for v in 5.10.0-12-amd64 5.13.0-34-generic 5.15.0-25-generic 6.8.0-45-generic; do sh /w/dirtypipe-check.sh $v; done
echo "== 패키지 버전 비교 (Ubuntu 21.10, 20.04 HWE, Debian 11)"
sh /w/dirtypipe-pkg-check.sh 5.13.0-34.39 5.13.0-35.40
sh /w/dirtypipe-pkg-check.sh 5.13.0-35.40 5.13.0-35.40
sh /w/dirtypipe-pkg-check.sh 5.13.0-34.39~20.04.1 5.13.0-35.40~20.04.1
sh /w/dirtypipe-pkg-check.sh 5.10.92-1 5.10.92-2
sh /w/dirtypipe-pkg-check.sh 5.10.92-2 5.10.92-2'
