# 미션1 · AI/SW 개발 워크스테이션 구축

터미널(리눅스 CLI) · Docker · Git/GitHub를 직접 세팅하고, 각 단계의 **명령어 + 출력**을 증거로 남긴 기록입니다.

---

## 1) 프로젝트 개요 (미션 목표 요약)

- **터미널**: 작업 디렉토리/권한을 정리하고 기본 파일 조작을 수행한다.
- **Docker**: 설치·점검 후 컨테이너를 실행/관리하고, Dockerfile로 커스텀 웹 서버 이미지를 만든다.
- **포트 매핑 / 바인드 마운트 / 볼륨**: "접속", "변경 반영", "데이터 영속성"을 직접 검증한다.
- **Git/GitHub**: 버전 관리 설정 후 원격 저장소와 연동한다.
- 단순 따라치기가 아니라 **실행 결과(로그/접속/데이터 유지)로 핵심 흐름을 확인**하는 것이 목표.

---

## 2) 실행 환경

| 항목 | 값 |
|---|---|
| OS | Ubuntu 24.04.2 LTS (Noble Numbat) |
| Kernel | Linux 6.5.0-1027-oem x86_64 |
| Shell | zsh |
| Docker | 28.3.2 (build 578ccf6) |
| Git | 2.43.0 |

> 리눅스 네이티브 환경이라 OrbStack 없이 Docker를 직접 사용했다.

---

## 3) 수행 항목 체크리스트

- [x] 터미널 기본 조작 (pwd/ls -la/mkdir/touch/cp/mv/rm/cat) + 절대·상대경로
- [x] 권한 변경 실습 (파일 1 + 디렉토리 1, 변경 전/후 비교)
- [x] Docker 설치/점검 (`docker --version`, `docker info`)
- [x] Docker 기본 운영 (`docker images`, `docker ps`, `docker ps -a`, `docker logs`)
- [x] hello-world 실행
- [x] ubuntu 컨테이너 내부 명령 + attach/exec 차이 관찰
- [x] Dockerfile 커스텀 이미지 빌드/실행
- [x] 포트 매핑 접속(2회) 증거
- [x] 바인드 마운트 반영 (호스트 변경 → 즉시 반영)
- [x] 볼륨 영속성 (컨테이너 삭제 전/후 데이터 유지)
- [x] Git 설정 + GitHub 연동

---

## 4) 수행 로그 (명령어 + 출력)

### 4-1. 터미널 기본 조작

```bash
$ pwd
/home/kyeu/codyssey/e1/practice

$ mkdir docs
$ touch docs/empty.txt                 # 빈 파일 생성
$ printf 'hello codyssey\n' > note.txt

$ ls -la                               # 숨김(.secret) 포함 목록
drwxrwxr-x 3 kyeu kyeu 4096 .
drwxrwxr-x 3 kyeu kyeu 4096 ..
-rw-rw-r-- 1 kyeu kyeu    0 .secret
drwxrwxr-x 2 kyeu kyeu 4096 docs
-rw-rw-r-- 1 kyeu kyeu   15 note.txt

$ cat note.txt
hello codyssey

$ cp note.txt note_copy.txt            # 복사
$ mv note_copy.txt renamed.txt         # 이름 변경
$ rm renamed.txt                       # 삭제
```

**절대경로 vs 상대경로** (같은 폴더를 두 방식으로 이동):

```bash
$ cd /home/kyeu/codyssey/e1/practice/docs && pwd   # 절대경로
/home/kyeu/codyssey/e1/practice/docs
$ cd .. && pwd
/home/kyeu/codyssey/e1/practice
$ cd ./docs && pwd                                 # 상대경로
/home/kyeu/codyssey/e1/practice/docs
```

### 4-2. 권한 실습 (변경 전/후 비교)

```bash
# 변경 前
$ stat -c '%A  %a  %n' perm_file.txt perm_dir
-rw-rw-r--  664  perm_file.txt
drwxrwxr-x  775  perm_dir

$ chmod 644 perm_file.txt
$ chmod 755 perm_dir

# 변경 後
$ stat -c '%A  %a  %n' perm_file.txt perm_dir
-rw-r--r--  644  perm_file.txt
drwxr-xr-x  755  perm_dir
```

**r/w/x 의미 확인** — 쓰기 권한을 없애면 실제로 막힌다:

```bash
$ chmod 444 perm_file.txt          # 읽기 전용
$ echo "test" > perm_file.txt
zsh: 허가 거부: perm_file.txt       # 쓰기 차단됨(정상)
$ chmod 644 perm_file.txt          # 복구
```

### 4-3. Docker 설치/점검

```bash
$ docker --version
Docker version 28.3.2, build 578ccf6

$ docker info        # 핵심 발췌
 Server Version: 28.3.2
 Storage Driver: overlay2
 Operating System: Ubuntu 24.04.2 LTS
 CPUs: 12
 Total Memory: 30.99GiB
```

### 4-4. Docker 기본 운영

```bash
$ docker images
REPOSITORY     TAG   IMAGE ID       SIZE
codyssey-web   1.0   92002de73aa5   62.4MB

$ docker ps        # 실행중
$ docker ps -a     # 전체(중지 포함)
```

### 4-5. 컨테이너 실행 (hello-world / ubuntu / attach·exec)

```bash
$ docker run --rm hello-world
Hello from Docker!
This message shows that your installation appears to be working correctly.

$ docker run --rm ubuntu echo 'hello from ubuntu container'
hello from ubuntu container

$ docker run --rm ubuntu ls /
bin  boot  dev  etc  home  ...  usr  var
```

**attach vs exec** — 백그라운드 컨테이너에 `exec`로 명령 주입:

```bash
$ docker run -d --name codyssey-ubuntu ubuntu sleep 300
$ docker exec codyssey-ubuntu ps -ef
UID   PID   PPID  CMD
root    1      0  sleep 300     # 컨테이너 메인 프로세스 (attach 대상)
root   19      0  ps -ef        # exec로 띄운 '새 프로세스'
```

- **attach**: 이미 돌고 있는 메인 프로세스(PID 1)의 입출력에 연결. 종료하면 컨테이너에 영향.
- **exec**: 컨테이너 안에 새 프로세스를 띄워 실행. 빠져나와도 컨테이너 유지 → 실습/디버깅에 사용.

### 4-6. Dockerfile 커스텀 이미지

작성한 [`Dockerfile`](./Dockerfile) — 방식(A) nginx 베이스 + 정적 콘텐츠 교체:

```dockerfile
FROM nginx:alpine
LABEL org.opencontainers.image.title="codyssey-web"
ENV APP_ENV=dev
COPY app/ /usr/share/nginx/html/
EXPOSE 80
```

빌드:

```bash
$ docker build -t codyssey-web:1.0 .
 => [2/2] COPY app/ /usr/share/nginx/html/
 => naming to docker.io/library/codyssey-web:1.0
$ docker images codyssey-web
REPOSITORY     TAG   IMAGE ID       SIZE
codyssey-web   1.0   92002de73aa5   62.4MB
```

**커스텀 포인트 요약**: `LABEL`(이미지 메타데이터), `ENV APP_ENV=dev`(설정/코드 분리), `COPY app/`(정적 콘텐츠 교체).

### 4-7. 포트 매핑 접속 증거 (2회)

```bash
$ docker run -d -p 8080:80 --name codyssey-web-8080 codyssey-web:1.0
$ docker run -d -p 8081:80 --name codyssey-web-8081 codyssey-web:1.0

$ docker ps
NAMES               PORTS
codyssey-web-8080   0.0.0.0:8080->80/tcp
codyssey-web-8081   0.0.0.0:8081->80/tcp

$ curl -s http://localhost:8080
<h1>Hello, Codyssey! 🚀</h1> ...

$ docker logs codyssey-web-8080 --tail 1
172.17.0.1 - - "GET / HTTP/1.1" 200 276 "-" "curl/8.5.0"
```

> 📸 브라우저 접속 화면(주소창 `localhost:8080` 포함) 스크린샷: `docs/img/port-8080.png` *(직접 캡처해 첨부)*

### 4-8. 바인드 마운트 (호스트 변경 → 즉시 반영)

```bash
$ docker run -d -p 8082:80 \
    -v /home/kyeu/codyssey/e1/mount-demo:/usr/share/nginx/html:ro \
    --name codyssey-web-mount codyssey-web:1.0

# 변경 前
$ curl -s http://localhost:8082
<h1>BIND MOUNT: before (v1)</h1>

# 호스트 파일만 수정 (재빌드/재시작 없음)
$ printf '...after (v2)...' > mount-demo/index.html

# 변경 後 (같은 컨테이너)
$ curl -s http://localhost:8082
<h1>BIND MOUNT: after (v2) - 호스트 변경 즉시 반영</h1>
```

### 4-9. 볼륨 영속성 (컨테이너 삭제 전/후)

```bash
$ docker volume create codyssey-data
$ docker run -d --name codyssey-vol1 -v codyssey-data:/data ubuntu sleep 300
$ docker exec codyssey-vol1 bash -c 'echo "persisted at 2026 by codyssey" > /data/hello.txt'
$ docker exec codyssey-vol1 cat /data/hello.txt
persisted at 2026 by codyssey

$ docker rm -f codyssey-vol1        # 컨테이너 완전 삭제

$ docker run -d --name codyssey-vol2 -v codyssey-data:/data ubuntu sleep 300
$ docker exec codyssey-vol2 cat /data/hello.txt
persisted at 2026 by codyssey       # 삭제 후에도 데이터 유지됨 ✅
```

### 4-10. Git 설정 + GitHub 연동

```bash
$ git init -b main
$ git config user.name     # 전역 설정 사용
kimminkyeu
$ git config user.email
minkyeki@student.42seoul.kr
```

GitHub 연동: `gh` CLI(SSH) 인증 완료 → `<REPO_URL>` 로 push.

---

## 5) 검증 방법 요약

| 검증 대상 | 명령 | 확인 포인트 |
|---|---|---|
| 권한 변경 | `stat -c '%A %a %n'` | 664→644, 775→755 |
| Docker 데몬 | `docker info` | Server Version 출력 |
| 커스텀 이미지 | `docker build` / `docker images` | 빌드 성공, 62.4MB |
| 포트 매핑 | `curl localhost:8080` / `docker logs` | HTML 응답, 200 로그 |
| 바인드 마운트 | 호스트 파일 수정 후 `curl` | v1→v2 반영 |
| 볼륨 영속성 | 컨테이너 삭제 후 재연결 `cat` | 데이터 유지 |

---

## 6) 트러블슈팅 (2건)

### #1. 바인드 마운트 직후 빈 응답
- **문제**: `docker run -d` 직후 `curl`이 빈 응답 반환.
- **원인 가설**: 컨테이너는 떴지만 nginx 워커가 아직 기동 전 → 요청이 먼저 도착(레이스).
- **확인**: 잠시 후 `curl -i` 하니 `200 OK` + 정상 HTML, `docker logs`에도 정상 기록.
- **해결/대안**: 기동 준비 대기(`curl -sf` 재시도 루프) 후 요청. 운영에선 `HEALTHCHECK`/readiness 체크로 대응.

### #2. 커밋 이메일이 의도와 다르게 설정됨
- **문제**: 저장소 로컬에 `user.email`을 gmail로 덮어써서, 전역(42seoul) 아이덴티티와 불일치.
- **원인 가설**: `git config user.email ...`(로컬)이 전역 설정을 오버라이드.
- **확인**: `git config --list --show-origin | grep user.` 로 `.git/config` 오버라이드 확인.
- **해결**: `git config --unset user.email` 로 로컬 오버라이드 제거 → 전역 `minkyeki@student.42seoul.kr` 상속.

---

## 7) 개념 정리 (학습 목표)

- **절대경로 vs 상대경로**: `/`부터 시작하는 전체 경로(절대) vs 현재 위치 기준 `./`, `..`(상대).
- **권한 r/w/x, 755/644**: 각 자리 = `소유자/그룹/기타`, 값 = `r(4)+w(2)+x(1)`. 644=파일 표준, 755=디렉토리·실행 표준(디렉토리는 x가 있어야 진입).
- **커스텀 이미지**: 기존 베이스 이미지(`FROM nginx:alpine`) 위에 `COPY`/`ENV`/`LABEL`로 내 설정을 얹어 재현 가능한 이미지를 만든다.
- **포트 매핑 이유**: 컨테이너는 격리된 네트워크를 가짐 → `-p host:container`로 호스트 포트를 연결해야 외부에서 접속 가능.
- **볼륨(영속 데이터)**: 컨테이너 삭제와 무관하게 데이터를 보존하는 저장소. 상태 데이터를 컨테이너 수명과 분리.
- **Git vs GitHub**: Git=로컬 버전 관리 도구, GitHub=원격 협업/공유 플랫폼(원격 저장소 호스팅).

---

## 8) 보안 / 개인정보

- 로그·스크린샷에 토큰/비밀번호/개인키/인증코드 미포함(마스킹).
- `gh` 토큰 등은 문서에 남기지 않음.
