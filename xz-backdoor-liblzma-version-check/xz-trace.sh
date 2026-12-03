#!/bin/sh
# 사용: sh xz-trace.sh   (Debian, Ubuntu, RHEL 계열)
# sshd 가 불러오는 liblzma 파일, 그 파일을 끌어오는 라이브러리, 파일을 설치한 패키지와 버전을 보여 준다. 읽기만 한다.
SSHD=$(command -v sshd || ls /usr/sbin/sshd 2>/dev/null) || { echo "sshd 없음"; exit 0; }
LZ=$(ldd "$SSHD" | awk '/liblzma/ {print $3}')
[ -n "$LZ" ] || { echo "sshd 가 liblzma 를 불러오지 않음"; exit 0; }
echo "liblzma 파일: $LZ"
echo "liblzma 를 끌어오는 라이브러리:"
for lib in $(ldd "$SSHD" | awk '$3 ~ /^\// {print $3}'); do
  case "$lib" in *liblzma*) continue ;; esac
  ldd "$lib" 2>/dev/null | grep -q liblzma && echo "  $lib"
done
if command -v dpkg >/dev/null 2>&1; then
  # usrmerge 배포판은 /lib 과 /usr/lib 이 같은 곳이라 파일 이름으로 찾는다.
  PKG=$(dpkg -S "*/$(basename "$(readlink -f "$LZ")")" | sed -n '1s/:.*//p')
  echo "패키지: $PKG $(dpkg-query -W -f='${Version}' "$PKG")"
else
  echo "패키지: $(rpm -qf "$(readlink -f "$LZ")")"
fi
