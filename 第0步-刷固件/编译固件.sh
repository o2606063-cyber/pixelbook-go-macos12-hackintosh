#!/bin/bash
# ============================================================
# 编译 Pixelbook Go（atlas）专用固件
#   关键改动有两处：
#     ① 保留 Intel ME 接口（解决"睡醒后视频卡死"的根因）
#     ② 不把 UEFI 安全策略编进固件（否则刷完 OpenCore 起不来）
#   在 Linux（Ubuntu 即可）里跑：  bash 编译固件.sh
#   耗时约 30~60 分钟，主要花在编译交叉工具链上。
# ============================================================
set -eu

BOARD=atlas
PLATFORM=kbl
BRANCH="${BRANCH:-MrChromebox-2512}"     # coreboot 分支，可按需替换
COREBOOT_DIR="${COREBOOT_DIR:-$PWD/coreboot}"
OFFLINE_TAR="${OFFLINE_TAR:-}"           # 有离线源码包时填路径，留空则从 GitHub 克隆
OUT_ROM="${OUT_ROM:-$PWD/coreboot-atlas-me.rom}"

hr(){ echo "======================================================"; }
die(){ echo "!! $1"; exit 1; }

hr; echo "Pixelbook Go 固件编译  $(date '+%F %T')"; hr

echo "[1/5] 安装依赖（需要联网）"
sudo apt-get update -y
sudo apt-get install -y bison build-essential curl flex git gnat imagemagick \
  libncurses-dev m4 nasm python3 python-is-python3 uuid-dev zlib1g-dev libssl-dev pkg-config

echo
echo "[2/5] 准备源码"
if [ -n "$OFFLINE_TAR" ] && [ -f "$OFFLINE_TAR" ]; then
  echo "  使用离线包：$OFFLINE_TAR"
  tar xzf "$OFFLINE_TAR" -C "$(dirname "$COREBOOT_DIR")"
else
  [ -d "$COREBOOT_DIR" ] || git clone --branch "$BRANCH" --single-branch --depth 1 \
      https://github.com/mrchromebox/coreboot.git "$COREBOOT_DIR"
  ( cd "$COREBOOT_DIR" && git -c submodule.3rdparty/blobs.update=checkout \
      submodule update --init --recursive --depth 1 )
fi
cd "$COREBOOT_DIR"

echo
echo "[3/5] 编译交叉工具链（最久的一步）"
make crossgcc-i386 CPUS="$(nproc)"

echo
echo "[4/5] 改两个开关并编译固件"
CFG="configs/${PLATFORM}/config.${BOARD}.uefi"
[ -f "$CFG" ] || die "找不到 $CFG，确认 BOARD/PLATFORM 拼写"
cp "$CFG" .config

for sym in CONFIG_DISABLE_HECI1_AT_PRE_BOOT CONFIG_EDK2_SECURE_BOOT_SUPPORT; do
  grep -v -E "^${sym}=" .config > .config.t || true
  mv .config.t .config
  printf '# %s is not set\n' "$sym" >> .config
done
make olddefconfig

for sym in CONFIG_DISABLE_HECI1_AT_PRE_BOOT CONFIG_EDK2_SECURE_BOOT_SUPPORT; do
  if grep -qE "^${sym}=y" .config; then die "$sym 没关掉（可能被别的选项 select 了），把 .config 发出来问"; fi
done
grep -nE 'DISABLE_HECI1_AT_PRE_BOOT|EDK2_SECURE_BOOT_SUPPORT' .config || true

make -j"$(nproc)"
[ -f build/coreboot.rom ] || die "没生成 build/coreboot.rom"

echo
echo "[5/5] 保存产物"
cp build/coreboot.rom "$OUT_ROM"
sha1sum "$OUT_ROM" | tee "$OUT_ROM.sha1"
ls -l "$OUT_ROM"
echo
echo "完成：$OUT_ROM"
echo "下一步：用 SuzyQable 刷进机器（见 刷固件.sh）"