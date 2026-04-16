FROM alpine:latest

RUN apk add --no-cache \
	bash \
	curl \
	dhcpcd \
	e2fsprogs \
	e2fsprogs-extra \
	htop \
	lsblk \
	openssh \
	parted \
	pciutils \
	pv \
	udev \
	zstd
