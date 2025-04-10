FROM alpine:latest

RUN apk add --no-cache \
	curl \
	dhcpcd \
	htop \
	pciutils \
	openssh \
	udev \
	zstd
