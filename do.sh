#!/bin/bash
set -x

pushd buildroot
make BR2_EXTERNAL=../external x86_64_setup_defconfig
make source
make ctos_setup-dirclean # to force application of local changes
make
# make legal-info
popd

qemu-system-x86_64 -kernel buildroot/output/images/bzImage
