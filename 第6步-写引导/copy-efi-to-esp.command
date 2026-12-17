#!/bin/bash
# ---------------------------------------------------------------------------
# Pixelbook Go + OpenCore：把 U 盘上这份 EFI 写进内部磁盘的 EFI 分区（ESP）
#
# 用法（从 U 盘进系统后）：
#     sudo bash /Volumes/<U盘卷名>/post-install/copy-efi-to-esp.command
#
# 两个用途：
#   1) 刚装完系统：把 U 盘 EFI 拷进内部磁盘，之后就能拔掉 U 盘独立开机。
#   2) 内部磁盘的引导坏了（开机停在 OCS 警告 / "OC: Driver ... cannot be loaded"
#      / "Halting on critical error"）：用这份验证过的好 EFI 覆盖修复。
#      这种报错通常是 EFI 分区的文件系统被异常关机写坏了，所以脚本提供
#      rebuild 选项，直接把整个 ESP 重新格式化成 FAT32 再写入，最彻底。
# ---------------------------------------------------------------------------
set -eu

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_ROOT="$(dirname "$HERE")"
SRC_EFI="$SRC_ROOT/EFI"

die() { echo "!! $*"; exit 1; }

[ -d "$SRC_EFI/OC" ] && [ -f "$SRC_EFI/BOOT/BOOTx64.efi" ] \
  || die "在 $SRC_EFI 里找不到完整的 OpenCore（本脚本必须放在 U 盘的 post-install/ 目录里运行）"
[ "$(id -u)" -eq 0 ] || die "需要 root 权限，请用：  sudo bash \"$0\""

echo "U 盘上的 EFI 源: $SRC_EFI"
echo
echo "========================= 当前所有磁盘 ========================="
diskutil list
echo "================================================================"
echo
echo "要选的是【内部 eMMC】，特征是：有一个 EFI 分区 + 一个 Apple_APFS"
echo "Container，整盘容量大约 128 GB。插着 U 盘时它不一定叫 disk0，"
echo "请按上面列表里的实际编号填。"
echo
printf "请输入内部磁盘的整盘号（列表里写 disk3 就输入 3）: "
read -r N
case "$N" in ''|*[!0-9]*) die "请输入纯数字";; esac

DISK="/dev/disk${N}"
ESP="${DISK}s1"
[ -e "$DISK" ] || die "$DISK 不存在"
[ -e "$ESP" ] || die "$ESP 不存在（这块盘上还没有 EFI 分区，需要先装好系统）"

if diskutil info "$DISK" | grep -qiE "Removable Media: *Yes"; then
  die "$DISK 是可移动磁盘（U 盘），不要把引导写到 U 盘上"
fi

echo
echo "将要写入的 ESP: $ESP"
echo "---- 确认一下这块盘 ----"
diskutil info "$DISK" | grep -Ei "Device / Media Name|Disk Size|Removable|Internal|Solid State" || true
echo "------------------------"
printf "确认无误？输入 yes 继续: "
read -r OK
[ "$OK" = "yes" ] || { echo "已取消。"; exit 1; }

diskutil unmount "$ESP" >/dev/null 2>&1 || true

echo
echo "怎么修，二选一："
echo "  rebuild  先把整个 EFI 分区重新格成 FAT32，再写入 U 盘的 EFI。"
echo "           开机报错来修引导的话推荐这个，最彻底。"
echo "  （直接回车）只覆盖 EFI 目录，分区里其它东西保留。"
printf "请输入 rebuild 或直接回车: "
read -r MODE

if [ "$MODE" = "rebuild" ]; then
  echo "正在把 $ESP 重新格式化成 FAT32 ..."
  newfs_msdos -v EFI -F 32 "/dev/r$(basename "$ESP")" || die "重建 $ESP 失败"
  diskutil mount "$ESP" >/dev/null 2>&1 || true
elif ! diskutil mount "$ESP" >/dev/null 2>&1; then
  echo
  echo "!! 挂载 $ESP 失败：这个 EFI 分区的文件系统已经损坏到挂不上了。"
  echo "   这正是开机停在 “OC: Driver ... cannot be loaded” /"
  echo "   “Halting on critical error” 的典型原因。"
  echo "   EFI 分区里只有引导文件、没有个人资料，可以安全重建。"
  echo
  printf "   现在重建它吗？输入 ERASE 继续，其它键退出: "
  read -r E
  [ "$E" = "ERASE" ] || die "已取消，没有改动任何东西"
  newfs_msdos -v EFI -F 32 "/dev/r$(basename "$ESP")" || die "重建 $ESP 失败"
  diskutil mount "$ESP" >/dev/null 2>&1 || true
fi

MNT="$(diskutil info "$ESP" | sed -n 's/^ *Mount Point: *//p' | head -1)"
[ -n "${MNT:-}" ] || die "挂载 $ESP 后找不到挂载点"
echo "已挂载到: $MNT"

if [ -d "$MNT/EFI" ]; then
  BAK="$MNT/EFI.backup.$(date +%Y%m%d-%H%M%S)"
  echo "目标位置已有 EFI，先改名备份成 $(basename "$BAK")"
  mv "$MNT/EFI" "$BAK"
fi

echo "开始拷贝..."
cp -R "$SRC_EFI" "$MNT/"

echo
echo "校验写入结果（逐个文件比对 U 盘上的 EFI 和刚拷进去的 EFI）..."
DIFFOUT="$(mktemp /tmp/efi-diff.XXXXXX)"
if diff -r "$SRC_EFI" "$MNT/EFI" >"$DIFFOUT" 2>&1; then
  echo "  OK：两份 EFI 完全一致，共 $(find "$MNT/EFI" -type f | wc -l | tr -d ' ') 个文件"
  rm -f "$DIFFOUT"
else
  echo "  !! 发现差异（前 20 行）："
  sed 's/^/     /' "$DIFFOUT" | head -20
  echo "  建议再跑一次本脚本，并在提示时输入 rebuild 重新格式化 EFI 分区。"
fi

echo
echo "============= 关键文件 ============="
ls -l "$MNT/EFI/BOOT/BOOTx64.efi" "$MNT/EFI/OC/config.plist"
echo "===================================="
echo
echo "完成。关机、拔掉 U 盘、再开机，就应该能直接从内部磁盘进 macOS。"
echo "（这份 EFI 里没有 Microsoft 目录，所以 OpenCore 菜单里那个 Windows 图标不会再出现。）"
echo "如果开机进了 OpenCore 但列表里没有 macOS，说明系统盘没抹成 APFS/GUID。"