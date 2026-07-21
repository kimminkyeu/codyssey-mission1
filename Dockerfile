# 방식(A): 웹 서버 베이스 이미지(nginx) + 정적 콘텐츠 교체
FROM nginx:alpine

# 이미지 메타데이터
LABEL org.opencontainers.image.title="codyssey-web"

# 환경 변수 (설정과 코드 분리 예시)
ENV APP_ENV=dev

# 호스트의 정적 콘텐츠를 nginx 기본 웹 루트로 복사
COPY app/ /usr/share/nginx/html/

# 컨테이너가 리슨하는 포트(문서화 목적)
EXPOSE 80
