# 다른 맥북에 설치하고 실행하기

이 앱은 외부 npm 패키지가 없어서 `npm install`이 필요 없습니다. 아래 도구들과 소스 코드만 있으면 됩니다.

Node.js, `yt-dlp`, `ffmpeg`를 직접 설치하고 싶지 않다면 [6. Docker로 설치하기](#6-docker로-설치하기)를 보세요.

## 1. 필요한 것

| 항목 | 용도 | 비고 |
|---|---|---|
| macOS | 실행 환경 | `launch.command`가 macOS 전용(`open`, `lsof` 사용) |
| [Homebrew](https://brew.sh) | 도구 설치 | 이미 있으면 생략 |
| Node.js | 서버 실행 (`server.js`) | v26.13.1에서 테스트. 내장 모듈(`node:http` 등)만 사용 |
| `yt-dlp` | YouTube에서 오디오 추출 | 오래되면 403 오류가 나므로 주기적으로 업데이트 |
| `ffmpeg` | mp3 변환 | `yt-dlp`가 내부에서 호출 |
| Git | 소스 받기 | Xcode Command Line Tools에 포함. ZIP으로 받으면 생략 가능 |

## 2. 설치

### 2-1. Homebrew (없을 때만)

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

Apple Silicon 맥북은 설치 후 안내되는 `eval "$(/opt/homebrew/bin/brew shellenv)"` 줄을 `~/.zprofile`에 추가해야 합니다. (`launch.command`는 `/opt/homebrew/bin`과 `/usr/local/bin`을 PATH에 직접 넣으므로 더블클릭 실행은 이 설정 없이도 동작합니다.)

### 2-2. 필수 도구

```sh
brew install node yt-dlp ffmpeg
```

설치 확인:

```sh
node -v
yt-dlp --version
ffmpeg -version | head -1
```

### 2-3. 소스 받기

```sh
git clone https://github.com/mindul/YouTube2mp3.git
cd YouTube2mp3
```

Git을 쓰지 않으면 GitHub 저장소 페이지에서 **Code → Download ZIP**으로 받아 압축을 풀어도 됩니다. 이 경우 실행 권한이 빠질 수 있으니 아래 `chmod`를 실행하세요.

```sh
chmod +x launch.command
```

## 3. 실행

**방법 A — 더블클릭:** Finder에서 `launch.command`를 더블클릭하면 서버가 시작되고 브라우저가 자동으로 열립니다.

**방법 B — 터미널:**

```sh
./launch.command
```

브라우저에서 http://127.0.0.1:3333 이 열립니다. 종료는 터미널에서 `Ctrl+C`입니다.

### 실행 옵션

```sh
PORT=8080 ./launch.command         # 다른 포트
HOST=127.0.0.1 ./launch.command    # 이 맥북에서만 접속 허용
NO_OPEN=1 ./launch.command         # 브라우저 자동 열기 끄기
```

## 4. 처음 실행할 때 마주치는 macOS 경고

- **"확인되지 않은 개발자" / "열 수 없음" 경고** (더블클릭 시, 특히 ZIP이나 AirDrop으로 받은 경우)
  - Finder에서 `launch.command`를 **우클릭 → 열기 → 열기**로 한 번 실행하면 이후부터는 그냥 열립니다.
  - 또는 터미널에서 격리 속성을 제거합니다: `xattr -d com.apple.quarantine launch.command`
  - `git clone`으로 받았다면 보통 이 경고가 나오지 않습니다.
- **"node의 수신 연결을 허용하시겠습니까?"** (방화벽이 켜져 있을 때)
  - 같은 네트워크의 다른 기기(폰 등)에서 접속하려면 **허용**하세요. 이 맥북에서만 쓸 거라면 `HOST=127.0.0.1`로 실행하고 거부해도 됩니다.

## 5. 문제 해결

| 증상 | 해결 |
|---|---|
| `다음 도구를 찾을 수 없습니다: ...` | 표시된 도구를 `brew install`로 설치 |
| `spawn yt-dlp ENOENT` | `command -v yt-dlp ffmpeg`로 PATH 확인 후 재설치 |
| `HTTP Error 403: Forbidden` | `brew upgrade yt-dlp`로 업데이트 |
| 포트 3333이 이미 사용 중 | 이미 이 앱이 떠 있으면 `launch.command`가 브라우저만 엽니다. 다른 앱이 쓰는 중이면 `PORT=8080 ./launch.command` |
| 다른 기기에서 접속 불가 | 같은 Wi-Fi인지(게스트 네트워크 불가), `HOST=127.0.0.1`이 아닌지, 방화벽 허용 여부 확인. 접속 주소는 서버 시작 시 터미널에 출력되는 `같은 네트워크에서:` 주소 |

## 6. Docker로 설치하기

1~3번 대신 쓸 수 있는 방법입니다. Node.js, `yt-dlp`, `ffmpeg`가 모두 이미지 안에 들어가므로 Docker와 소스 코드만 있으면 됩니다.

### 6-1. Docker Desktop 설치

[Docker Desktop](https://www.docker.com/products/docker-desktop/)을 내려받거나 Homebrew로 설치합니다.

```sh
brew install --cask docker-desktop
```

설치 후 Docker Desktop을 한 번 실행해 두고 확인합니다.

```sh
docker version
```

### 6-2. 이미지 빌드와 실행

```sh
git clone https://github.com/mindul/YouTube2mp3.git
cd YouTube2mp3
docker build -t youtube2mp3 .
docker run -d --name youtube2mp3 --restart unless-stopped -p 127.0.0.1:3333:3333 youtube2mp3
```

브라우저에서 http://127.0.0.1:3333 을 엽니다. 이후에는 Docker Desktop이 켜지면 컨테이너도 자동으로 실행됩니다(`docker stop`으로 직접 끈 경우는 제외).

`-p` 값으로 포트와 접속 범위를 바꿀 수 있습니다.

| 옵션 | 의미 |
|---|---|
| `-p 127.0.0.1:3333:3333` | 이 맥북에서만 접속 (권장) |
| `-p 127.0.0.1:8080:3333` | 다른 포트 사용. http://127.0.0.1:8080 으로 접속 |
| `-p 3333:3333` | 같은 네트워크의 다른 기기에서도 접속. 주소는 `http://<맥북 IP>:3333` (Wi-Fi IP는 보통 `ipconfig getifaddr en0`으로 확인) |

컨테이너 로그에 나오는 `같은 네트워크에서:` 주소는 컨테이너 내부 주소라서 다른 기기에서 접속할 때 쓸 수 없습니다.

### 6-3. 관리

| 할 일 | 명령 |
|---|---|
| 로그 보기 | `docker logs youtube2mp3` |
| 끄기 | `docker stop youtube2mp3` |
| 다시 켜기 | `docker start youtube2mp3` |
| 컨테이너 삭제 | `docker rm -f youtube2mp3` |

소스를 새로 받았을 때는 다시 빌드하고 컨테이너를 새로 만듭니다.

```sh
git pull
docker build -t youtube2mp3 .
docker rm -f youtube2mp3
docker run -d --name youtube2mp3 --restart unless-stopped -p 127.0.0.1:3333:3333 youtube2mp3
```

### 6-4. 문제 해결

| 증상 | 해결 |
|---|---|
| `Cannot connect to the Docker daemon` | Docker Desktop을 실행한 뒤 다시 시도 |
| `port is already allocated` / `address already in use` | `launch.command`로 띄운 서버나 다른 앱이 포트를 쓰는 중. 그쪽을 끄거나, `docker rm -f youtube2mp3` 후 다른 포트로 다시 실행 |
| `The container name "/youtube2mp3" is already in use` | `docker start youtube2mp3`로 기존 컨테이너를 켜거나, `docker rm -f youtube2mp3` 후 다시 실행 |
| `HTTP Error 403: Forbidden` | 아래 명령으로 컨테이너 안의 `yt-dlp`를 업데이트 |

```sh
docker exec -u 0 youtube2mp3 /opt/yt-dlp/bin/pip install --no-cache-dir -U "yt-dlp[default]"
```

이 업데이트는 컨테이너를 삭제하면 사라집니다. 계속 유지하려면 `Dockerfile`의 `YTDLP_VERSION`을 새 버전으로 바꾸고 다시 빌드하세요.

## 7. 주의

- 로그인이 없으므로 기본 설정(`HOST=0.0.0.0`)이나 Docker의 `-p 3333:3333`에서는 같은 네트워크의 누구나 변환을 실행할 수 있습니다. 카페·사무실 같은 공용 네트워크에서는 `HOST=127.0.0.1`(Docker는 `-p 127.0.0.1:3333:3333`)로 실행하세요.
- 저작권이 있는 콘텐츠는 권리자가 허락한 범위에서 개인적으로만 이용하세요.

## 요약 (복사해서 쓰기)

```sh
brew install node yt-dlp ffmpeg
git clone https://github.com/mindul/YouTube2mp3.git
cd YouTube2mp3
./launch.command
```

Docker를 쓰는 경우 (Docker Desktop이 켜져 있어야 함):

```sh
git clone https://github.com/mindul/YouTube2mp3.git
cd YouTube2mp3
docker build -t youtube2mp3 .
docker run -d --name youtube2mp3 --restart unless-stopped -p 127.0.0.1:3333:3333 youtube2mp3
```
