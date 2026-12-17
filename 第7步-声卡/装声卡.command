#!/bin/bash
# 一键安装声卡驱动（Pixelbook Go / KblAVSAudio）
# 用法：把这个文件夹放到桌面或 U 盘上，然后在终端里执行
#     sudo bash 装声卡.command
set -eu
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$HERE"
[ "$(id -u)" -eq 0 ] || { echo "请用 sudo 运行：  sudo bash \"$0\""; exit 1; }
[ -f KblAVSAudio-v1.0.zip ] || { echo "!! 这个脚本要和 KblAVSAudio-v1.0.zip 放在同一个文件夹里"; exit 1; }
echo "解压压缩包..."
unzip -o KblAVSAudio-v1.0.zip >/dev/null
cd KblAVSAudio-v1.0
echo "运行官方安装脚本（如果它提示 kext 不在 config.plist，直接忽略）..."
bash install.sh || true
echo
if [ -d /Library/Audio/Plug-Ins/HAL/KblAVSAudioPlugin.driver ]; then
  echo "OK：HAL 插件已就位 -> /Library/Audio/Plug-Ins/HAL/KblAVSAudioPlugin.driver"
  echo "现在重启，然后打开 系统信息 -> 音频，应看到 “KBL AVS Audio”（内建扬声器 / 内建麦克风）"
else
  echo "!! 插件没装上。把上面整段输出拍照/复制，发出来问人。"
fi