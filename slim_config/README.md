The overall process to create a smaller less-modules-as-possible kernel config is as follows...
```bash
# make sure to first concat all lsmod files together!
SLIM_PATH=$(pwd)

make linux-dirclean
make linux-configure
pushd output/build/linux-6.12.73
#make x86_64_defconfig # or take the existing
#make allyesconfig
cp "${SLIM_PATH}/config-6.12.73+deb13-amd64" .config
make olddefconfig
yes "" | make "LSMOD=${SLIM_PATH}/lsmod" localmodconfig
make mod2yesconfig
popd

make linux-update-defconfig
```
