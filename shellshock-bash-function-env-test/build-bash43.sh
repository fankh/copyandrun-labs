#!/bin/sh
# 사용: sh build-bash43.sh
# GNU bash 4.3 원본에 공식 패치를 024 번까지 붙인 빌드와 025 번까지 붙인 빌드를 만든다.
# 025 번 패치(bash43-025)가 CVE-2014-6271 수정이다. 빌드 결과는 도커 이미지 bash43-lab 에 남는다.
# Git Bash 에서는 경로 변환을 끈다.
export MSYS_NO_PATHCONV=1
docker build -t bash43-lab - <<'DOCKERFILE'
FROM debian:bookworm-slim
RUN apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq gcc make bison curl patch ca-certificates >/dev/null
WORKDIR /src
RUN curl -fsSLO https://ftp.gnu.org/gnu/bash/bash-4.3.tar.gz \
 && for i in $(seq -w 1 25); do curl -fsSLO https://ftp.gnu.org/gnu/bash/bash-4.3-patches/bash43-0$i; done
RUN for n in 24 25; do \
      rm -rf bash-4.3 && tar xzf bash-4.3.tar.gz && cd bash-4.3 \
      && for i in $(seq -w 1 $n); do patch -s -p0 < ../bash43-0$i; done \
      && ./configure --quiet --without-bash-malloc >/dev/null && make -s -j4 >/dev/null 2>&1 \
      && cp bash /usr/local/bin/bash43-p0$n && cd ..; \
    done
DOCKERFILE
