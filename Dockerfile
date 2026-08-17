# build-stage
FROM alpine:3 as build-stage

# use docker build --build-arg VERSION=2021.9.0 .
ARG VERSION=2022.9.0
ARG SASS_VERSION=1.69.5
ARG SERVER_VERSION=${VERSION}
ARG WEBAPP_VERSION=${VERSION}
ARG CORTEZA_SERVER_PATH=https://releases.cortezaproject.org/files/corteza-server-${SERVER_VERSION}-linux-amd64.tar.gz
ARG CORTEZA_WEBAPP_PATH=https://releases.cortezaproject.org/files/corteza-webapp-${WEBAPP_VERSION}.tar.gz
ARG SASS_URL=https://github.com/sass/dart-sass/releases/download/${SASS_VERSION}/dart-sass-${SASS_VERSION}-linux-x64.tar.gz

RUN mkdir /tmp/server
RUN mkdir /tmp/webapp

ADD $CORTEZA_SERVER_PATH /tmp/server
ADD $CORTEZA_WEBAPP_PATH /tmp/webapp

RUN apk update && apk add --no-cache file bash curl

RUN file "/tmp/server/$(basename $CORTEZA_SERVER_PATH)" | grep -q 'gzip' && \
    tar zxvf "/tmp/server/$(basename $CORTEZA_SERVER_PATH)" -C / || \
    cp -a "/tmp/server" /

RUN mv /corteza-server /corteza

WORKDIR /corteza

RUN rm -rf /corteza/webapp

RUN file "/tmp/webapp/$(basename $CORTEZA_WEBAPP_PATH)" | grep -q 'gzip' && \
    mkdir /corteza/webapp && tar zxvf "/tmp/webapp/$(basename $CORTEZA_WEBAPP_PATH)" -C /corteza/webapp || \
    cp -a "/tmp/webapp" /corteza/webapp

# Copy repository assets and custom branding
COPY server/assets/src/ /corteza/custom-assets/
COPY server/auth/assets/ /corteza/custom-auth-assets/

# Deploy custom Koel CRM icon across all webapps
RUN for app in admin compose discovery one privacy reporter workflow; do \
      if [ -d "/corteza/webapp/${app}" ]; then \
        cp /corteza/custom-assets/icon.svg "/corteza/webapp/${app}/icon.svg" 2>/dev/null || true; \
      fi; \
    done

# Rebrand compiled HTML files in webapps
RUN find /corteza/webapp -name "*.html" -exec sed -i \
      -e 's/Corteza CRM/Koel CRM/g' \
      -e 's/Corteza One/Koel AI/g' \
      -e 's/Corteza Admin/Koel AI Admin/g' \
      -e 's/Corteza Workflow/Koel AI Workflows/g' \
      -e 's/Corteza Reporter/Koel AI Reporter/g' \
      -e 's/Corteza Privacy/Koel AI Privacy/g' \
      -e 's/Corteza Discovery/Koel AI Discovery/g' \
      -e 's/Corteza Low-Code/Koel CRM/g' \
      -e 's/Corteza/Koel CRM/g' \
      {} +

# Rebrand compiled JS bundles in webapps
RUN find /corteza/webapp -name "*.js" -exec sed -i \
      -e 's/Corteza CRM/Koel CRM/g' \
      -e 's/Corteza One/Koel AI/g' \
      -e 's/Corteza Admin/Koel AI Admin/g' \
      -e 's/Corteza Workflow/Koel AI Workflows/g' \
      -e 's/Corteza Reporter/Koel AI Reporter/g' \
      -e 's/Corteza Privacy/Koel AI Privacy/g' \
      -e 's/Corteza Discovery/Koel AI Discovery/g' \
      -e 's/Corteza Low-Code/Koel CRM/g' \
      -e 's/"Corteza"/"Koel CRM"/g' \
      -e "s/'Corteza'/'Koel CRM'/g" \
      -e 's/docs.cortezaproject.org/docs.koelai.com/g' \
      -e 's/forum.cortezaproject.org/support.koelai.com/g' \
      -e 's/cortezaproject.org/koelai.com/g' \
      {} +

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
ENV HTTP_WEBAPP_BASE_DIR "/corteza/webapp"
ENV HTTP_ASSETS_PATH "/corteza/custom-assets"
ENV PATH "/opt/dart-sass:/corteza/bin:${PATH}"

WORKDIR /corteza

VOLUME /data

COPY --from=build-stage /corteza ./
COPY --from=build-stage /tmp/dart-sass /opt/dart-sass

HEALTHCHECK --interval=30s --start-period=1m --timeout=30s --retries=3 \
    CMD curl --silent --fail --fail-early http://127.0.0.1:80/healthcheck || exit 1

EXPOSE 80

ENTRYPOINT ["./bin/corteza-server"]

CMD ["serve-api"]
