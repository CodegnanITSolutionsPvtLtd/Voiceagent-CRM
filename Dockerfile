# build-stage
FROM alpine:3 as build-stage

# use docker build --build-arg VERSION=2021.9.0 .
ARG VERSION=2022.9.0
ARG SASS_VERSION=1.69.5
ARG SERVER_VERSION=${VERSION}
ARG WEBAPP_VERSION=${VERSION}
ARG KOEL_AI_SERVER_PATH=https://releases.koelai.com/files/koel-ai-server-${SERVER_VERSION}-linux-amd64.tar.gz
ARG KOEL_AI_WEBAPP_PATH=https://releases.koelai.com/files/koel-ai-webapp-${WEBAPP_VERSION}.tar.gz
ARG SASS_URL=https://github.com/sass/dart-sass/releases/download/${SASS_VERSION}/dart-sass-${SASS_VERSION}-linux-x64.tar.gz

RUN mkdir /tmp/server
RUN mkdir /tmp/webapp

ADD $KOEL_AI_SERVER_PATH /tmp/server
ADD $KOEL_AI_WEBAPP_PATH /tmp/webapp

RUN apk update && apk add --no-cache file
RUN apk add curl

RUN file "/tmp/server/$(basename $KOEL_AI_SERVER_PATH)" | grep -q 'gzip' && \
    tar zxvf "/tmp/server/$(basename $KOEL_AI_SERVER_PATH)" -C / || \
    cp -a "/tmp/server" /

RUN mv /koel-ai-server /koel-ai

WORKDIR /koel-ai

RUN rm -rf /koel-ai/webapp

RUN file "/tmp/webapp/$(basename $KOEL_AI_WEBAPP_PATH)" | grep -q 'gzip' && \
    mkdir /koel-ai/webapp && tar zxvf "/tmp/webapp/$(basename $KOEL_AI_WEBAPP_PATH)" -C /koel-ai/webapp || \
    cp -a "/tmp/webapp" /koel-ai/webapp

WORKDIR /tmp

RUN curl -sOL $SASS_URL
RUN tar -xzf dart-sass-${SASS_VERSION}-linux-x64.tar.gz

# deploy-stage
FROM ubuntu:22.04

RUN apt-get -y update \
 && apt-get -y install \
    ca-certificates \
    curl \
 && rm -rf /var/lib/apt/lists/*

ENV STORAGE_PATH "/data"
ENV CORREDOR_ADDR "corredor:80"
ENV HTTP_ADDR "0.0.0.0:80"
ENV HTTP_WEBAPP_ENABLED "true"
ENV HTTP_WEBAPP_BASE_DIR "/koel-ai/webapp"
ENV PATH "/opt/dart-sass:/koel-ai/bin:${PATH}"

WORKDIR /koel-ai

VOLUME /data

COPY --from=build-stage /koel-ai ./
COPY --from=build-stage /tmp/dart-sass /opt/dart-sass

HEALTHCHECK --interval=30s --start-period=1m --timeout=30s --retries=3 \
    CMD curl --silent --fail --fail-early http://127.0.0.1:80/healthcheck || exit 1

EXPOSE 80

ENTRYPOINT ["./bin/koel-ai-server"]

CMD ["serve-api"]
