# PwnKit, sudo CVE-2021-3156 점검: 같은 버전 표시에서 패치 여부 가리기

pkexec 0.105와 sudo 1.8.31은 표시 버전이 같아도 패치된 것과 안 된 것이 있습니다. 우분투 20.04의 패치 전 패키지와 현재 패키지를 각각 설치해, 패키지 버전과 변경 이력으로 CVE-2021-4034와 CVE-2021-3156 패치 여부를 가려냅니다.

## 링크

- 글: [https://copyandrun.com/blog/pwnkit-pkexec-patched-version-check/](https://copyandrun.com/blog/pwnkit-pkexec-patched-version-check/)
- 한 번에 받기: [pwnkit-pkexec-patched-version-check.zip](https://copyandrun.com/code-zip/pwnkit-pkexec-patched-version-check.zip)
- GitHub 폴더: [copyandrun-labs/pwnkit-pkexec-patched-version-check](https://github.com/fankh/copyandrun-labs/tree/main/pwnkit-pkexec-patched-version-check)
- 전체 목록: [https://fankh.github.io/copyandrun-labs/](https://fankh.github.io/copyandrun-labs/)

## 파일

| 파일 | 내려받기 | GitHub에서 보기 |
| --- | --- | --- |
| `pwnkit-check.sh` | <a href="https://fankh.github.io/copyandrun-labs/pwnkit-pkexec-patched-version-check/pwnkit-check.sh" download>내려받기</a> | [보기](https://github.com/fankh/copyandrun-labs/blob/main/pwnkit-pkexec-patched-version-check/pwnkit-check.sh) |
| `pwnkit-lab.sh` | <a href="https://fankh.github.io/copyandrun-labs/pwnkit-pkexec-patched-version-check/pwnkit-lab.sh" download>내려받기</a> | [보기](https://github.com/fankh/copyandrun-labs/blob/main/pwnkit-pkexec-patched-version-check/pwnkit-lab.sh) |
| `sudo-check.sh` | <a href="https://fankh.github.io/copyandrun-labs/pwnkit-pkexec-patched-version-check/sudo-check.sh" download>내려받기</a> | [보기](https://github.com/fankh/copyandrun-labs/blob/main/pwnkit-pkexec-patched-version-check/sudo-check.sh) |
| `sudo-lab.sh` | <a href="https://fankh.github.io/copyandrun-labs/pwnkit-pkexec-patched-version-check/sudo-lab.sh" download>내려받기</a> | [보기](https://github.com/fankh/copyandrun-labs/blob/main/pwnkit-pkexec-patched-version-check/sudo-lab.sh) |
| `unpatched-lab.sh` | <a href="https://fankh.github.io/copyandrun-labs/pwnkit-pkexec-patched-version-check/unpatched-lab.sh" download>내려받기</a> | [보기](https://github.com/fankh/copyandrun-labs/blob/main/pwnkit-pkexec-patched-version-check/unpatched-lab.sh) |

## 사용 방법

글의 순서대로 이 폴더에서 명령을 실행합니다.

연습용 코드입니다. 취약한 예제와 실습용 비밀번호가 들어 있으므로 운영 환경에 쓰지 않습니다. 개인키와 비밀번호 파일은 포함하지 않았습니다.
