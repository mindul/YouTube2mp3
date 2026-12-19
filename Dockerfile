FROM node:24-alpine

# tini: 종료 신호 전달과 자식 프로세스(yt-dlp, ffmpeg) 정리
RUN apk add --no-cache ffmpeg python3 tini

# yt-dlp는 배포판 패키지가 오래되기 쉬워 PyPI에서 설치한다
ARG YTDLP_VERSION=2026.12.12
RUN python3 -m venv /opt/yt-dlp \
 && /opt/yt-dlp/bin/pip install --no-cache-dir "yt-dlp[default]==${YTDLP_VERSION}" \
 && ln -s /opt/yt-dlp/bin/yt-dlp /usr/local/bin/yt-dlp \
 && echo '--js-runtimes node' > /etc/yt-dlp.conf

WORKDIR /app
COPY server.js index.html ./

ENV NODE_ENV=production HOST=0.0.0.0 PORT=3333
USER node
EXPOSE 3333
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s \
  CMD wget -qO /dev/null "http://127.0.0.1:${PORT}/" || exit 1
ENTRYPOINT ["tini", "-g", "--"]
CMD ["node", "server.js"]
