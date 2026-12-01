# Dirty Pipe 점검: 커널 버전이 CVE-2022-0847 영향 범위인지 확인하기

Dirty Pipe(CVE-2022-0847)는 상류 커널 5.8부터 영향을 받고 5.10.102, 5.15.25, 5.16.11에서 수정됐습니다. 5.11부터 5.14까지도 영향 범위로 판정하고, Ubuntu와 Debian 커널은 패키지 버전으로 확인하는 스크립트를 실행합니다.

## 링크

- 글: [https://copyandrun.com/blog/dirty-pipe-kernel-version-range-check/](https://copyandrun.com/blog/dirty-pipe-kernel-version-range-check/)
- 한 번에 받기: [dirty-pipe-kernel-version-range-check.zip](https://copyandrun.com/code-zip/dirty-pipe-kernel-version-range-check.zip)
- GitHub 폴더: [copyandrun-labs/dirty-pipe-kernel-version-range-check](https://github.com/fankh/copyandrun-labs/tree/main/dirty-pipe-kernel-version-range-check)
- 전체 목록: [https://fankh.github.io/copyandrun-labs/](https://fankh.github.io/copyandrun-labs/)

## 파일

| 파일 | 내려받기 | GitHub에서 보기 |
| --- | --- | --- |
| `dirtypipe-check.sh` | <a href="https://fankh.github.io/copyandrun-labs/dirty-pipe-kernel-version-range-check/dirtypipe-check.sh" download>내려받기</a> | [보기](https://github.com/fankh/copyandrun-labs/blob/main/dirty-pipe-kernel-version-range-check/dirtypipe-check.sh) |
| `dirtypipe-lab.sh` | <a href="https://fankh.github.io/copyandrun-labs/dirty-pipe-kernel-version-range-check/dirtypipe-lab.sh" download>내려받기</a> | [보기](https://github.com/fankh/copyandrun-labs/blob/main/dirty-pipe-kernel-version-range-check/dirtypipe-lab.sh) |
| `dirtypipe-pkg-check.sh` | <a href="https://fankh.github.io/copyandrun-labs/dirty-pipe-kernel-version-range-check/dirtypipe-pkg-check.sh" download>내려받기</a> | [보기](https://github.com/fankh/copyandrun-labs/blob/main/dirty-pipe-kernel-version-range-check/dirtypipe-pkg-check.sh) |

## 사용 방법

글의 순서대로 이 폴더에서 명령을 실행합니다.

연습용 코드입니다. 취약한 예제와 실습용 비밀번호가 들어 있으므로 운영 환경에 쓰지 않습니다. 개인키와 비밀번호 파일은 포함하지 않았습니다.
