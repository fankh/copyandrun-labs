#!/bin/sh
# 사용: sh dirtypipe-pkg-check.sh <설치된 패키지 버전> <보안 공지의 수정 버전>   (Debian, Ubuntu 계열)
# 배포판 패키지 버전이 보안 공지의 수정 버전 이상인지 dpkg 로 비교한다.
[ -n "$2" ] || { echo "사용: sh dirtypipe-pkg-check.sh <설치 버전> <수정 버전>"; exit 1; }
if dpkg --compare-versions "$1" ge "$2"; then
  echo "$1: 수정 버전 $2 이상 (패치됨)"
else
  echo "$1: 수정 버전 $2 미만 (업데이트 필요)"
fi
