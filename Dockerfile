# Docker 29 (BuildKit >= 0.28) cannot open the legacy BuildKit cache metadata
# inside balenaOS images, so dockerd exits. Alpine 3.23+ only packages Docker 29,
# so copy the upstream static binaries from the official image instead.
# https://github.com/balena-io/balena-cli/issues/3111
FROM docker:27.5.1-dind@sha256:aa3df78ecf320f5fafdce71c659f1629e96e9de0968305fe1de670e0ca9176ce AS docker

FROM alpine:3.24@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf

WORKDIR /usr/src/app

# coreutils so we have the real dd, not the busybox one
# iptables provides ip6tables too, for dockerd
# hadolint ignore=DL3018
RUN apk add --no-cache curl py3-pip parted btrfs-progs util-linux sfdisk file coreutils sgdisk e2fsprogs-extra \
	ca-certificates iptables

COPY --from=docker \
	/usr/local/bin/docker \
	/usr/local/bin/dockerd \
	/usr/local/bin/containerd \
	/usr/local/bin/containerd-shim-runc-v2 \
	/usr/local/bin/runc \
	/usr/local/bin/docker-proxy \
	/usr/local/bin/

COPY requirements.txt ./

RUN pip3 install --no-cache-dir -r requirements.txt --break-system-packages

COPY src/ ./

CMD ["python3", "/usr/src/app/preload.py"]
