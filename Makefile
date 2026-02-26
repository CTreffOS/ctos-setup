
all: initramfs.cpio.gz

clean:
	rm -rf initramfs alpine_root.tar initramfs.cpio.gz
	$(MAKE) -C busybox clean

%/:
	mkdir -p $@

initramfs/bin/busybox: busybox.config
	cp busybox.config busybox/.config

	$(MAKE) -C busybox -j$(nproc)
	$(MAKE) -C busybox install

initramfs/init: initramfs/ load_alpine_init
	cp -a load_alpine_init initramfs/init

alpine_root.tar: Dockerfile
	docker build -f Dockerfile . -t alpine_root:latest
	docker rm alpine_extract || true
	docker run --name alpine_extract alpine_root:latest
	docker export -o $@ alpine_extract
	docker rm alpine_extract

initramfs/alpine_root.tar.gz: alpine_root.tar initramfs/
	gzip --best -c alpine_root.tar > $@

# add modules
initramfs/modules/lib/modules:
	mkdir -p initramfs/lib/
	./addModules.sh modules/lib/modules/6.12.21-061221-generic/kernel/ initramfs/lib/modules/6.12.21-061221-generic/kernel/
	cp modules/lib/modules/6.12.21-061221-generic/modules.* initramfs/lib/modules/6.12.21-061221-generic/
	find initramfs/lib/modules/6.12.21-061221-generic/ -name '*.ko' > initramfs/lib/modules/6.12.21-061221-generic/modules.list
	sed -i 's/^initramfs/insmod /' initramfs/lib/modules/6.12.21-061221-generic/modules.list

initramfs/inner_init: inner_init
	cp -a $^ $@

# create cpio archive
initramfs.cpio.gz: initramfs/bin/busybox initramfs/modules/lib/modules initramfs/alpine_root.tar.gz initramfs/init initramfs/inner_init
	find initramfs/lib/modules -name '*.ko.zst' -exec zstd -f -d --rm '{}' \+
	cd initramfs/; find . -print0 | cpio --null -ov --format=newc 2> /dev/null | pigz -9 > ../$@
	ls -lh $@

