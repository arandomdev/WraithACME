FROM alpine:3.25.1@sha256:d9cf96350ec9866cddd85dd2e5aabdde338cd3171de5cac73f2d3f02f3eb21e6

ENV ACME_PACKAGED=1

# Latest releases available at https://github.com/aptible/supercronic/releases
ENV SUPERCRONIC_URL=https://github.com/aptible/supercronic/releases/download/v0.2.52/supercronic-linux-amd64 \
    SUPERCRONIC=supercronic-linux-amd64 \
    SUPERCRONIC_SHA256SUM=e618162b8c48b42027460defcfebf68349011c99c65e263a9965623a035be48f

# Install packages and create user/group
RUN apk --no-cache add -f \
    shadow \
    openssl \
    openssh-client \
    coreutils \
    bind-tools \
    curl \
    sed \
    socat \
    tzdata \
    oath-toolkit-oathtool \
    tar \
    libidn \
    jq \
    yq-go \
    gosu \
    # Install supercronic
    && curl -fsSLO "$SUPERCRONIC_URL" \
    && echo "${SUPERCRONIC_SHA256SUM}  ${SUPERCRONIC}" | sha256sum -c - \
    && chmod +x "$SUPERCRONIC" \
    && mv "$SUPERCRONIC" "/usr/local/bin/${SUPERCRONIC}" \
    && ln -s "/usr/local/bin/${SUPERCRONIC}" /usr/local/bin/supercronic \
    # Create user
    && addgroup acme \
    && adduser -D -s /sbin/nologin -G acme acme

# Install acme.sh
COPY root/ /

ENTRYPOINT ["/opt/preflight.sh"]
CMD ["/opt/run.sh"]
