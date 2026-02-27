FROM alpine:latest

RUN apk add --no-cache \
	bash \
	curl \
	dhcpcd \
	htop \
	lsblk \
	openssh \
	pciutils \
	udev \
	zstd
