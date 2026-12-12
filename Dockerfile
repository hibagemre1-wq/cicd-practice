FROM nginx:1.27-alpine

ARG GIT_SHA=dev

COPY site/ /usr/share/nginx/html/

RUN sed -i \
      -e "s/__GIT_SHA__/${GIT_SHA}/g" \
      -e "s/__BUILD_TIME__/$(date -u '+%Y-%m-%d %H:%M UTC')/g" \
      /usr/share/nginx/html/index.html

EXPOSE 80
