# Ubuntu Elasticsearch 설치: Kibana 연결, 설치 오류 해결, 스냅샷 백업까지

Docker 컨테이너로 빈 Ubuntu 서버를 띄우고 Elastic 공식 저장소에서 Elasticsearch와 Kibana를 apt로 설치합니다. 힙 부족, 설정 키 중복, node.lock 같은 설치 오류를 일부러 재현해 고치고, 스냅샷과 컨테이너 이미지로 백업과 복구까지 확인합니다.

## 링크

- 글: [https://copyandrun.com/blog/elasticsearch-install-apt/](https://copyandrun.com/blog/elasticsearch-install-apt/)
- 한 번에 받기: [elasticsearch-install-apt.zip](https://copyandrun.com/code-zip/elasticsearch-install-apt.zip)
- GitHub 폴더: [copyandrun-labs/elasticsearch-install-apt](https://github.com/fankh/copyandrun-labs/tree/main/elasticsearch-install-apt)
- 전체 목록: [https://fankh.github.io/copyandrun-labs/](https://fankh.github.io/copyandrun-labs/)

## 파일

| 파일 | 내려받기 | GitHub에서 보기 |
| --- | --- | --- |
| `add-elastic-repo.sh` | <a href="https://fankh.github.io/copyandrun-labs/elasticsearch-install-apt/add-elastic-repo.sh" download>내려받기</a> | [보기](https://github.com/fankh/copyandrun-labs/blob/main/elasticsearch-install-apt/add-elastic-repo.sh) |
| `configure-es.sh` | <a href="https://fankh.github.io/copyandrun-labs/elasticsearch-install-apt/configure-es.sh" download>내려받기</a> | [보기](https://github.com/fankh/copyandrun-labs/blob/main/elasticsearch-install-apt/configure-es.sh) |
| `docker-compose.yml` | <a href="https://fankh.github.io/copyandrun-labs/elasticsearch-install-apt/docker-compose.yml" download>내려받기</a> | [보기](https://github.com/fankh/copyandrun-labs/blob/main/elasticsearch-install-apt/docker-compose.yml) |
| `Dockerfile` | <a href="https://fankh.github.io/copyandrun-labs/elasticsearch-install-apt/Dockerfile" download>내려받기</a> | [보기](https://github.com/fankh/copyandrun-labs/blob/main/elasticsearch-install-apt/Dockerfile) |
| `fix-file-changed.sh` | <a href="https://fankh.github.io/copyandrun-labs/elasticsearch-install-apt/fix-file-changed.sh" download>내려받기</a> | [보기](https://github.com/fankh/copyandrun-labs/blob/main/elasticsearch-install-apt/fix-file-changed.sh) |
| `install-kibana.sh` | <a href="https://fankh.github.io/copyandrun-labs/elasticsearch-install-apt/install-kibana.sh" download>내려받기</a> | [보기](https://github.com/fankh/copyandrun-labs/blob/main/elasticsearch-install-apt/install-kibana.sh) |
| `recover-from-image.sh` | <a href="https://fankh.github.io/copyandrun-labs/elasticsearch-install-apt/recover-from-image.sh" download>내려받기</a> | [보기](https://github.com/fankh/copyandrun-labs/blob/main/elasticsearch-install-apt/recover-from-image.sh) |
| `restore-check.sh` | <a href="https://fankh.github.io/copyandrun-labs/elasticsearch-install-apt/restore-check.sh" download>내려받기</a> | [보기](https://github.com/fankh/copyandrun-labs/blob/main/elasticsearch-install-apt/restore-check.sh) |
| `restore-normal.sh` | <a href="https://fankh.github.io/copyandrun-labs/elasticsearch-install-apt/restore-normal.sh" download>내려받기</a> | [보기](https://github.com/fankh/copyandrun-labs/blob/main/elasticsearch-install-apt/restore-normal.sh) |
| `snapshot-backup.sh` | <a href="https://fankh.github.io/copyandrun-labs/elasticsearch-install-apt/snapshot-backup.sh" download>내려받기</a> | [보기](https://github.com/fankh/copyandrun-labs/blob/main/elasticsearch-install-apt/snapshot-backup.sh) |
| `start-elk.sh` | <a href="https://fankh.github.io/copyandrun-labs/elasticsearch-install-apt/start-elk.sh" download>내려받기</a> | [보기](https://github.com/fankh/copyandrun-labs/blob/main/elasticsearch-install-apt/start-elk.sh) |
| `start-es.sh` | <a href="https://fankh.github.io/copyandrun-labs/elasticsearch-install-apt/start-es.sh" download>내려받기</a> | [보기](https://github.com/fankh/copyandrun-labs/blob/main/elasticsearch-install-apt/start-es.sh) |

## 사용 방법

글의 순서대로 이 폴더에서 명령을 실행합니다.

연습용 코드입니다. 취약한 예제와 실습용 비밀번호가 들어 있으므로 운영 환경에 쓰지 않습니다. 개인키와 비밀번호 파일은 포함하지 않았습니다.
