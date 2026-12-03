#!/bin/sh
# 사용: sh shellshock-real-lab.sh   (먼저 sh build-bash43.sh)
# 패치 024 번까지 붙인 bash 4.3 과 025 번까지 붙인 bash 4.3 을 같은 점검 스크립트로 확인한다. 네트워크는 쓰지 않는다.
export MSYS_NO_PATHCONV=1
docker run --rm --network none -v "$(pwd)":/w bash43-lab sh -c '
for b in bash43-p024 bash43-p025; do echo "== $b"; sh /w/shellshock-check.sh /usr/local/bin/$b; done'
