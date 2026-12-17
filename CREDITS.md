# 第三方组件来源与许可证

本仓库中的教程、脚本与打包文件参考或使用了以下社区项目，**版权归各原作者所有**，遵循各自许可证。
再分发时请遵守对应许可证（尤其是 GPL 系）。

## 安装盘镜像（Releases 里的 `Pixelbook-Go-macOS12-USB.img`）

镜像内包含 OpenCore 引导、macOS 12 恢复镜像（安装时由苹果服务器在线下载，本仓库不分发完整系统）、EFI 驱动与声卡驱动。主要来源：

| 组件 | 作者 / 上游 | 用在哪 | 许可证 |
|---|---|---|---|
| OpenCore | [acidanthera/OpenCorePkg](https://github.com/acidanthera/OpenCorePkg) | 引导程序、OpenCanopy 图形界面 | BSD-3-Clause |
| Pixelbook Go 黑苹果 EFI 基础配置 | [Interstellar750/pixelbookgo_hackintosh](https://github.com/Interstellar750/pixelbookgo_hackintosh) | 镜像内 EFI 的基础配置（原仓库未声明许可证） | 以原仓库为准 |
| AirportItlwm（Monterey 版） | [OpenIntelWireless/itlwm](https://github.com/OpenIntelWireless/itlwm) | Intel 网卡驱动 | GPL-2.0 |
| KblAVSAudio | [DexterSLamb/KblAVSAudio](https://github.com/DexterSLamb/KblAVSAudio)，作者 DexterSLamb | 声卡驱动（已预置进镜像的 EFI） | BSD-3-Clause（见下方说明） |
| 其余 OpenCore kext（Lilu、VirtualSMC、WhateverGreen、RestrictEvents、EmeraldSDHC、CrosEC、VoodooI2C、VoodooPS2、IntelBluetoothFirmware、BlueToolFixup、USBMap 等） | 各原作者 | 镜像内 `EFI/OC/Kexts` | 以各自原项目为准 |

## 仓库内文件

| 文件 / 目录 | 来源 | 许可证 / 说明 |
|---|---|---|
| `第0步-刷固件/下载站所需文件/` | [MrChromebox/scripts](https://github.com/MrChromebox/scripts) | 脚本头部声明可自由分发与修改，保留出处即可；原仓库为 Unlicense |
| `第0步-刷固件/下载站所需文件/util/` | MrChromebox 固件工具包（flashrom、cbfstool、gbb_utility 预编译包） | 以 flashrom / coreboot 等原项目的许可证为准（GPL-2.0 等） |
| `第0步-刷固件/编译固件.sh`、`刷固件.sh` | 本教程编写 | MIT（见 [LICENSE](LICENSE)） |
| `第0步-刷固件/coreboot-atlas-me.rom` | 由 `编译固件.sh` 从 [coreboot](https://coreboot.org)（[MrChromebox 分支](https://github.com/mrchromebox/coreboot)）源码编译，保留 Intel ME 相关组件 | coreboot 为 GPL-2.0；Intel 固件组件遵循 Intel 各自许可 |
| `第6步-写引导/copy-efi-to-esp.command`、`第7步-声卡/装声卡.command` | 本教程编写 | MIT（见 [LICENSE](LICENSE)） |
| `第7步-声卡/KblAVSAudio-v1.0.zip` | [DexterSLamb/KblAVSAudio](https://github.com/DexterSLamb/KblAVSAudio) v1.0 原版发布包（未修改） | BSD-3-Clause；包内含 Apple NullAudio 示例代码（Apple 示例代码许可）与 Intel AVS 固件（Intel Binary Firmware Release Licence），详见压缩包内 `LICENSE` / `NOTICE` |
| `附录A-换Ventura用/AirportItlwm_v2.3.0_stable_Ventura.kext.zip` | [OpenIntelWireless/itlwm](https://github.com/OpenIntelWireless/itlwm) v2.3.0 官方发布包（未修改） | GPL-2.0 |

## 文档与参考

| 项目 | 地址 | 用在哪 |
|---|---|---|
| Chrome 机型装 macOS 文档 | [docs.chrultrabook.com](https://docs.chrultrabook.com) | 固件与 ME 接口说明 |
| MrChromebox 文档 | [docs.mrchromebox.tech](https://docs.mrchromebox.tech) | 固件与刷写文档 |
| CCD 免拆机解锁与刷机（中文） | [hollywoo.de/posts/chrultra/](https://hollywoo.de/posts/chrultra/) | SuzyQable / CCD 路线详解 |
| Rufus | [rufus.ie](https://rufus.ie) | 第 2 步写 U 盘工具（仅提供官网链接，未打包） |

> 如果你认为本仓库的某处内容侵犯了你的权益，请提 Issue 联系处理。
