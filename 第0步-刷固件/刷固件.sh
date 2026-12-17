#!/bin/bash
# ============================================================
# 用 SuzyQable（CCD 调试线）把编译好的固件刷进 Pixelbook Go
#
# 用法：  bash 刷固件.sh [固件路径]
# 运行位置：作为「主机」的那台 Linux 电脑上（macOS 也行，Windows 基本不行）
# 目标机器：必须处于关机状态 —— CCD 只是把它的 SPI 暴露给主机，不能自己刷自己
#         固件路径默认 ./coreboot-atlas-me.rom
#
# ★ 铁律 ★
#   1) 先备份原厂固件 —— 唯一的后悔药，大小必须是 16,777,216 字节
#   2) 只刷 BIOS 区域（--ifd -i bios），不要整片刷
#   3) 刷写过程中绝对不能断电、不能拔线
#   4) 每一步出错就停下，不要"继续试试看"
# ============================================================
set -eu

ROM="${1:-./coreboot-atlas-me.rom}"
BACKUP_DIR="${BACKUP_DIR:-$PWD}"
PROG="raiden_debug_spi:target=AP"
FLASHROM="${FLASHROM:-$(command -v flashrom || echo /usr/sbin/flashrom)}"
FLASH_SIZE=16777216

hr(){ echo "======================================================"; }
step(){ echo; echo ">>> $1"; }
ask(){ printf "    继续？（回车=继续，Ctrl-C=中止）: "; read -r _; }

hr; echo "Pixelbook Go 固件刷写（SuzyQable / CCD 路线）  $(date '+%F %T')"; hr
[ -f "$ROM" ] || { echo "!! 找不到固件 $ROM"; exit 1; }
echo "固件：$ROM"
echo "SHA1：$(sha1sum "$ROM" | awk '{print $1}')"
echo "大小：$(stat -c %s "$ROM") 字节"
[ "$(stat -c %s "$ROM")" = "$FLASH_SIZE" ] || { echo "!! 固件大小不是 $FLASH_SIZE，先确认文件对不对"; exit 1; }

step "第 0 步：把机器关机（不是重启），接好 SuzyQable：USB-C 端插机器左侧口，另一端插本机"
ask
step "第 1 步：确认串口出现（应看到 ttyUSB0 ttyUSB1 ttyUSB2）"
ls /dev/ttyUSB* 2>/dev/null || { echo "!! 没看到串口，检查接线/换口/换线"; exit 1; }
ask
step "第 2 步：打开 CCD（需要多次按机器电源键确认）"
sudo gsctool -a -o || echo "   （如果没有 gsctool：echo 'ccd open' | sudo tee -a /dev/ttyUSB0）"
ask

step "第 3 步：备份原厂固件（唯一后悔药）"
BAK="$BACKUP_DIR/stock-atlas-$(date +%Y%m%d-%H%M).rom"
sudo "$FLASHROM" -p "$PROG" -r "$BAK"
SIZE=$(stat -c %s "$BAK")
echo "备份：$BAK  大小：$SIZE 字节"
[ "$SIZE" = "$FLASH_SIZE" ] || { echo "!! 备份大小不对，停下，不要继续"; exit 1; }
sha1sum "$BAK" | tee "$BAK.sha1"
ask

step "第 4 步：关闭软件写保护并清空保护范围（首次刷 UEFI 固件必须做）"
sudo "$FLASHROM" -p "$PROG" --wp-disable
sudo "$FLASHROM" -p "$PROG" --wp-range 0,0
ask

step "第 5 步：只刷 BIOS 区域（不动 ME 区和描述符）"
sudo "$FLASHROM" -p "$PROG" -w "$ROM" --ifd -i bios -N

step "第 6 步：校验"
sudo "$FLASHROM" -p "$PROG" -v "$ROM" --ifd -i bios

step "第 7 步：完成"
echo "  拔掉 SuzyQable，按电源键开机。首次启动可能超过 30 秒，耐心等。"
echo "  如果开机出现白字 Halting on critical error：说明固件里的 UEFI 安全策略在拦引导，"
echo "  按教程把 config.plist 的 UEFI → Quirks → DisableSecurityPolicy 改成 true 即可。"