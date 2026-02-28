#!/bin/bash

modules_base="$1"
modules_target="$2"

modules=""
modules="$modules btrfs ext2 ext3 ext4 f2fs"
modules="$modules isofs jfs reiserfs squashfs udf xfs"
modules="$modules nfs nfsv2 nfsv3 nfsv4"
modules="$modules af_packet atkbd i8042 psmouse"
modules="$modules virtio_pci virtio_mmio"
modules="$modules drivers/usb/c67x00"
modules="$modules drivers/usb/chipidea"
modules="$modules drivers/usb/dwc2"
modules="$modules drivers/usb/dwc3"
modules="$modules drivers/usb/isp1760"
modules="$modules drivers/usb/mtu3"
modules="$modules drivers/usb/musb"
modules="$modules drivers/usb/renesas_usbhs"
modules="$modules drivers/usb/typec"
modules="$modules onboard_usb_hub onboard_usb_dev"
modules="$modules net/qrtr"
modules="$modules drivers/input/keyboard"
modules="$modules drivers/input/serio"
modules="$modules drivers/tty/serial"
modules="$modules drivers/bus"
modules="$modules drivers/clk"
modules="$modules drivers/devfreq"
modules="$modules drivers/dma"
modules="$modules drivers/extcon"
modules="$modules drivers/gpio"
modules="$modules drivers/hwspinlock"
modules="$modules drivers/interconnect"
modules="$modules drivers/i2c/busses"
modules="$modules drivers/i2c/muxes"
modules="$modules drivers/mailbox"
modules="$modules drivers/memory"
modules="$modules drivers/mfd"
modules="$modules drivers/nvmem"
modules="$modules drivers/pci/controller"
modules="$modules drivers/phy"
modules="$modules drivers/platform/chrome"
modules="$modules drivers/power"
modules="$modules drivers/pinctrl"
modules="$modules drivers/regulator"
modules="$modules drivers/reset"
modules="$modules drivers/rpmsg"
modules="$modules drivers/soc"
modules="$modules drivers/spi"
modules="$modules drivers/spmi"
modules="$modules drivers/usb/phy"
modules="$modules drivers/watchdog"
modules="$modules drivers/rtc"
modules="$modules drivers/net/ethernet drivers/net/mdio"
modules="$modules drivers/net/phy cdc_eem ch9200 ipvlan"
modules="$modules netconsole r8153_ecm"
modules="$modules drivers/ide"
modules="$modules drivers/mmc"
modules="$modules cxgb3i cxgb4i scsi_dh_alua scsi_dh_emc"
modules="$modules scsi_dh_rdac scsi_transport_srp"
modules="$modules drivers/ata"
modules="$modules drivers/block drivers/nvme"
modules="$modules drivers/ufs"
modules="$modules vmd"
modules="$modules deflate zlib lzo ubi ubifs"
modules="$modules firewire-ohci firewire-sbp2"
modules="$modules dasd_diag_mod dasd_eckd_mod dasd_fba_mod"
modules="$modules drivers/usb/storage"
modules="$modules rockchipdrm pwm-cros-ec pwm_bl pwm-rockchip panel-simple"
modules="$modules analogix-anx6345 pwm-sun4i sun4i-drm sun8i-mixer panel-edp"
modules="$modules mediatek-drm pwm-mtk-disp anx7625 parade_ps8640 msm"
modules="$modules pwm_imx27 nwl-dsi ti-sn65dsi86 imx-dcss"
modules="$modules mux-mmio mxsfb"

mkdir -p $(dirname "${modules_target}/kernel")

for m in $modules; do
    if [[ "$m" == */* ]]; then
        mkdir -p "${modules_target}kernel/$(dirname "${m}")"
        cp -va "${modules_base}kernel/${m}" "${modules_target}kernel/$(dirname "${m}")"
    else
        find "${modules_base}kernel/" -name "${m}.ko*" -exec cp -v {} "${modules_target}kernel/" \;
    fi
done

# copy modules.*
cp -v "${modules_base}"/modules.* "${modules_target}"

export modules_target


# remove modules from modules.order that are not present
python3 << EOF 3< <(find "${modules_target}" -name '*.ko*' -print)
import os

out = ""
while True:
    part = os.read(3, 1024).decode("utf-8")
    if not part:
        break
    out += part

modules_target = os.getenv("modules_target", None)

allowed = [o[len(modules_target):].strip() for o in out.split("\n")]
with open(modules_target + "modules.order") as input:
    with open(modules_target + "modules_load.sh", "w") as output:
        lines = input.readlines()
        for line in lines:
            line = line.strip()
            for check in allowed:
                if check.startswith(line):
                    output.write("/sbin/insmod /lib/modules/6.12.21-061221-generic/" + line + "\n")
                    break
EOF
