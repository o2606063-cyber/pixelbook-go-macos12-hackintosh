# Pixelbook Go 装 macOS 12 保姆级教程

适用机型：Google Pixelbook Go 2019（代号 atlas，i5-8200Y + 16G + 128G）。
按本文做完，你的机器会得到一台能日常用（上网、看视频、听歌、办公）的 macOS 12。
**全程只要动手 6 步左右，命令都写成一行、复制粘贴即可。建议顺序是：先在系统装好前把固件刷到位（第 0 步），再装 macOS；不想折腾那一步的话，跳过它直接装，之后遇到「睡醒后视频卡死」再回到第 0 步也行。**

> **仓库说明**：本仓库是这篇教程配套的文件包。822 MB 的安装盘镜像 `Pixelbook-Go-macOS12-USB.img` 放在 [Releases](https://github.com/o2606063-cyber/pixelbook-go-macos12-hackintosh/releases/latest) 里（Git 仓库不适合放大文件），其余文件都按步骤分好放在仓库里。

| 路径 | 内容 |
|---|---|
| `第0步-刷固件/` | 自编译固件 `coreboot-atlas-me.rom`、刷写脚本、编译脚本、MrChromebox 下载站所需文件 |
| `第1步-安装盘/` | 写盘工具说明、镜像校验值（安装盘镜像在 Releases 下载） |
| `第6步-写引导/` | 把 U 盘 EFI 写进内部硬盘的脚本 |
| `第7步-声卡/` | 声卡驱动 `KblAVSAudio-v1.0.zip` 与一键安装脚本 |
| `附录A-换Ventura用/` | 升到 macOS 13 时替换的 Wi-Fi 驱动 |
| `images/` | 正文插图 |
| [`CREDITS.md`](CREDITS.md) | 第三方组件来源与许可证 |
| [`LICENSE`](LICENSE) | 本仓库许可证（MIT） |

---

## 开始之前：准备这些东西

- 一个 **8GB 以上**的 U 盘（会被完全清空）
- **USB-C 转接头**（这台机器只有两个 Type-C 口，U 盘一般插不进去）
- **电源适配器**，全程插着
- 一台 Windows 电脑（用来写 U 盘）
- 能上网的 Wi-Fi（装系统时要用，联网安装大约走 1.5GB 流量）

---

## 先把丑话说清楚：能用什么，不能用什么

先看这张表，能接受再往下做，省得白折腾。

| 项目 | 结果 | 说明 |
|---|---|---|
| 屏幕 / 显卡加速 | 能用 | UHD 615 原生驱动，支持 Metal，界面流畅 |
| 声音 | 能用 | 内置扬声器、耳机口、内置麦克风都正常（第 7 步装驱动） |
| 触控板 / 触屏 | 能用 | 支持多指手势 |
| Wi-Fi / 蓝牙 | 能用 | 原生 Wi-Fi 菜单，蓝牙耳机可用 |
| 电池 / 键盘背光 | 能用 | 电量显示正常，背光可调 |
| **摄像头** | **不能用** | 这颗摄像头的芯片 macOS 没有驱动，想用只能外接 USB 摄像头 |
| **隔空投送 / 接力 / 通用剪贴板** | **不能用** | 网卡不是苹果的芯片，底层协议不支持，装什么驱动都没用 |
| B 站弹幕这类大量文字 | 偏慢 | 弹幕靠 CPU 逐帧画字，这台机器无风扇会降频；视频本身是硬解，不卡 |

---

![总览](images/01-总览.png)

---

## 第 0 步：刷固件（建议先做）

**为什么放到最前面**：这台机器的「睡一觉醒来视频卡死」是固件层面的问题。先把固件刷成保留 ME 的版本、再装系统，装完就是最终状态；万一刷完开机白字，此时还没装系统，排查也更简单。

### 0.1 两条路线，选一条

| | 路线一：用 CCD（推荐） | 路线二：不用 CCD |
|---|---|---|
| 你需要 | 另一台电脑 + SuzyQable 调试线 | 另一台电脑当「下载站」 |
| 怎么接 | CCD 线一头接机器左侧 USB-C，一头接那台电脑 | 两台机器在同一个局域网 |
| 前提 | 无（机器开不了机也行） | 写保护已经关闭 |
| 谁来刷 | 那台电脑刷（目标机器关机） | 机器自己刷（开机进 ChromeOS 或 Linux） |
| 命令 | 见 **0.2 / 0.4** | `python3 -m http.server 8766` 起下载站，机器上 `sudo flashrom -p internal` 刷 |

**路线一（推荐）**：不用拆机、它本身就能解开写保护、机器已经开不了机也照样能救。先备份原厂固件，再只刷 BIOS 区。

**路线二**：只适合**写保护已经关掉**的机器。写保护没关，这条路根本写不进去，直接回路线一。

要用的文件都在本仓库的 **`第0步-刷固件`** 里（固件、刷写脚本、编译脚本、下载站所需文件）。

### 0.2 路线一（CCD）：你要准备什么

- **SuzyQable（CCD 调试线）**：USB-C 端插机器左侧口，另一端插电脑
- 一台 Linux 电脑当「主机」（Ubuntu 就行，装在 TF 卡上也行）：编译和 CCD 刷写都在它上面做。macOS 也能做，Windows 基本不行
- 机器要**关机**（刷写时不需要系统介入）
- 同目录 `第0步-刷固件/` 里的 `刷固件.sh`

### 0.3 路线一（CCD）：固件从哪来

**不需要编译，省掉一个小时。**

1. 固件就在本仓库的 **`第0步-刷固件/coreboot-atlas-me.rom`**（16.8 MB）：
   - 建议核对一下：
     `sha1sum coreboot-atlas-me.rom`
     结果应该是 `3a4369604a06b9ea4612985c7f34df238e5fc9dc`
2. 把固件和 `第0步-刷固件/刷固件.sh` 放到同一台 Linux 电脑上
3. 按 0.4 的步骤刷写

两点说明：

- 这份固件是从 coreboot 源码**重新编译**出来的干净镜像，里面没有别人的机器信息，可以放心用。
- 刷写会覆盖机器 SPI 里的 HWID / VPD 等本机信息。不跑 ChromeOS 的话没有实际影响；如果你以后想回 ChromeOS，建议改用 **MrChromebox 官方刷写脚本**——它会先把旧固件里的信息提取出来，再注入到新固件里：
  - 提**序列号**（`cbfstool bios.bin extract -n serial_number`）；
  - 提 **HWID**（原厂固件用 `gbb_utility --get --hwid`，UEFI 固件从 CBFS 的 `hwid` 项读；取不到就用板名生成一个）；
  - 提 **VPD**（写回 `RO_VPD` 区域，失败则退回 CBFS 里的 `vpd.bin`）；
  - **MRC 缓存**只在“旧固件本身就是 UEFI 固件”时才保留（从原厂 ChromeOS 直接刷过去是不保留的），SMMSTORE 同理从非原厂固件继承。

  这些就是官方脚本 `firmware.sh` 里 `flash_full_rom()` 的 extract → persist 那几步。而 0.4 那种直接 `flashrom -w ... --ifd -i bios` 的写法是**绕过**这个脚本的，所以不会自动保留本机信息——我们这台机器当初就是这么刷的，HWID 因此被覆盖（真要用回来，可以用 `gbb_utility --set --hwid <你的HWID>` 重写）。

- **刷之前一定要先备份原厂固件**（0.4 第 3 步会带你做），那是唯一的后悔药。

### 0.4 路线一（CCD）：刷写七步与善后

![固件刷写流程](images/06-固件刷写流程.png)

```bash
bash 刷固件.sh /path/coreboot-atlas-me.rom
```

在「主机」那台 Linux 上运行（此时目标机器是关机状态），脚本会一步一步带你做，每一步都要按回车确认：

1. **关机、接线**：USB-C 端插机器左侧口；`ls /dev/ttyUSB*` 要能看到 ttyUSB0 / 1 / 2
2. **打开 CCD**：`sudo gsctool -a -o`（需要按机器电源键确认）
3. **先备份原厂固件**（唯一的后悔药）：备份文件大小必须是 16,777,216 字节
4. **关写保护**：`--wp-disable` 再加 `--wp-range 0,0`
5. **只刷 BIOS 区域**：`-w <固件> --ifd -i bios -N`，不动 ME 区和描述符
6. **校验**：`-v <固件> --ifd -i bios`
7. 拔线、开机（首次启动可能超过 30 秒，耐心等）

**四条铁律**：先备份 / 刷写中不能断电拔线 / 只刷 BIOS 区 / 任何一步报错就停下来问人，不要"继续试试看"。

**备份放哪**：脚本会把原厂固件备份写在**当前目录**下（文件名 `stock-atlas-<日期>-<时间>.rom`），跑完记得把它再拷一份到机器之外（U 盘 / 另一台电脑 / 网盘）——它是唯一的后悔药。

### 0.5 路线二（不用 CCD）：另一台电脑当下载站

这条路线适合**写保护已经关掉**的机器：另一台电脑只当「下载站」，机器自己开机去拉文件再本地刷。

**先理解官方脚本是怎么工作的**

MrChromebox 官方脚本 `firmware-util.sh` 的思路：

1. 在 ChromeOS 开发者模式（或 Linux）里运行脚本；
2. 先按 `script_url` 把 5 个支持文件下载到本机：`device-db.sh`、`device-db-functions.sh`、`firmware.sh`、`functions.sh`、`sources.sh`；
3. 识别机型后，再从 `sources.sh` 里定义的地址（`fullrom_source`、`util_source`、`cbfs_source`、`other_source`、`bootstub_source`、`rwlegacy_source`）拉该机型的 UEFI 固件；
4. 校验、关闭**软件**写保护、只写 BIOS 区域，然后重启。

脚本头部写明它可以自由分发与修改，只要保留出处：*"May be freely distributed and modified as needed, as long as proper attribution is given."*

**下载站怎么搭**

1. 官方脚本和那 5 个支持文件本仓库已经备了一套：**`第0步-刷固件/下载站所需文件/`**（连同 `util/` 里的 flashrom、cbfstool、gbb_utility 工具包；里面的地址默认是 MrChromebox 官方源）。不想用现成的，也可以在任意一台机器上跑一次官方脚本（`curl -LO https://mrchromebox.tech/firmware-util.sh` 然后运行）就会下载到当前目录；源码在 github.com/MrChromebox/scripts。
2. 在一台常开的机器上（NAS、软路由、Linux 小主机都行）起静态服务：

   ```bash
   cd /path/to/firmware
   python3 -m http.server 8766
   ```

3. 目录里放这些东西：

   ```
   device-db.sh   device-db-functions.sh   firmware.sh   functions.sh   sources.sh
   util/   fullrom/   cbfs/   boot_stub/   rw_legacy/   other/
   ```

   `util/` 放 flashrom、cbfstool、gbb_utility 等工具（本仓库里已经有一份，见 `第0步-刷固件/下载站所需文件/util/`）；
   `fullrom/` 放各机型的 UEFI 固件——只有走「在线下载官方固件」这条路才需要它；本教程刷的是自己编译/我提供的固件，可以不放。
   `cbfs/`、`boot_stub/`、`rw_legacy/`、`other/` 只在用到对应功能时才需要，装 macOS 这条线用不到。
4. 把 `firmware-util.sh` 的 `script_url`、以及 `sources.sh` 里那六个 `*_source` 改成你的地址（例如 `http://192.168.x.x:8766/` 和 `http://192.168.x.x:8766/util/` 等），之后按官方流程跑，就是「下载源在内网」的版本。我们这台机器就是这么做的。

**注意**：下载站只改变「从哪儿下载」，**不改变「能不能写」**——写保护没关的机器必须先按路线一（CCD）解开。

### 0.6 进阶：自己编译固件

![编译时要改的两个开关](images/07-固件开关.png)

把 `第0步-刷固件/编译固件.sh` 拷到 Linux 上运行：

```bash
bash 编译固件.sh
```

它会自动装依赖、拉 coreboot 源码、编译交叉工具链，然后**改两个开关**再编译：

| 开关 | 改成什么 | 为什么 |
|---|---|---|
| CONFIG_DISABLE_HECI1_AT_PRE_BOOT | 关掉（保留 ME 接口） | 这是修复睡眠唤醒问题的关键 |
| CONFIG_EDK2_SECURE_BOOT_SUPPORT | 关掉 | 否则刷完 OpenCore 会因为固件安全策略起不来 |

耗时 30 到 60 分钟，产出 `coreboot-atlas-me.rom`（16,777,216 字节），脚本会打印 SHA1，可与 0.3 里的值对照。

## 第 1 步：下载镜像

从本仓库的 **Releases** 下载安装盘镜像：[**`Pixelbook-Go-macOS12-USB.img`**（约 822 MB）](https://github.com/o2606063-cyber/pixelbook-go-macos12-hackintosh/releases/latest)，不需要另外制作：

- 文件名：`Pixelbook-Go-macOS12-USB.img`（861,929,472 字节，约 822 MB）
- 写盘工具 Rufus 的下载地址见 `第1步-安装盘/说明-写盘工具.txt`（<https://rufus.ie/>）
- 可选：核对文件完不完整，用 PowerShell 跑
  `Get-FileHash .\Pixelbook-Go-macOS12-USB.img -Algorithm SHA256`
  结果应该是 `37F124799A9314E30A75D1AE8E730CC6A5453D9B6E7A22DD2EBDF93AB4B69A21`

这个镜像里**已经包含了** EFI 引导、macOS 12 恢复镜像和声卡驱动；其余要用的文件（固件、脚本、下载站所需文件）都在本仓库里按步骤分好了。**你不需要再去别处下载任何东西。** 镜像下载后放在哪个文件夹都行，下一步在 Rufus 里手动选中它即可。

---

## 第 2 步：用 Rufus 写 U 盘（3 个动作）

![Rufus](images/02-Rufus.png)

1. 打开 Rufus，**设备**选你的 U 盘（认准容量，别选成硬盘）
2. 点**选择**，挑中 `Pixelbook-Go-macOS12-USB.img`
3. 下面「分区类型 / 目标系统 / 文件系统」会自动变灰 —— **这是正常的，不用改**
4. 点**开始**，弹窗点确定，等 2 到 5 分钟

写完后 U 盘在 Windows 里可能显示成一个 800 多 MB 的小分区，正常现象。

---

## 第 3 步：开机进安装器

![安装流程](images/03-安装流程.png)

1. 把机器**关机**
2. 插上 U 盘，**按住 Esc 不放，再按电源键开机**
3. 出现启动菜单后，选**U 盘那一项**（名字里通常带 EFI 或者你的 U 盘名）
4. 进入 OpenCore 菜单后，选 **`macOS Base System`**

---

## 第 4 步：抹掉内部硬盘（全篇最容易错的一步）

![抹盘别选错](images/04-抹盘.png)

1. 进桌面后选**磁盘工具**
2. 左边选**内部存储**（容量大约 116 GB）—— **千万不要选 U 盘**
3. 点**抹掉**：格式选 `APFS`，方案选 `GUID 分区图`
4. 抹完关掉磁盘工具

---

## 第 5 步：装系统

1. 选**安装 macOS**，一路同意，安装目标选**刚抹好的那块盘**
2. 右上角连上 Wi-Fi
3. 中途会自动重启好几次 —— **每次都要重复第 3 步，从 U 盘进 OpenCore**，然后选硬盘上的安装项继续
4. 全程大约 20 到 40 分钟，**全程插着电源**

---

## 第 6 步：把引导写进硬盘（一条命令）

装完进桌面后，**先别拔 U 盘**。

1. 打开**终端**（访达 → 应用程序 → 实用工具 → 终端）
2. 输入下面这行（把 `<U盘卷名>` 换成 U 盘的名字，比如 `EFI`），按回车：

   ```bash
   sudo bash /Volumes/<U盘卷名>/post-install/copy-efi-to-esp.command
   ```

   （同一个脚本也在本仓库的 `第6步-写引导` 里，U 盘丢了可以用它）

3. 它会列出所有磁盘，问你内部磁盘的编号 → 看上表里容量 128 GB 那块，输入它的号码
4. 提示「怎么修」时输入 `rebuild`，然后确认 `yes`
5. **关机、拔掉 U 盘、再开机** —— 这次应该能直接从硬盘进系统了

---

## 第 7 步：装声卡（一条命令）

1. 用本仓库里的 **`第7步-声卡`**（里面已经准备好 `装声卡.command` 和 `KblAVSAudio-v1.0.zip`）。把它拷到桌面，打开终端：

   ```bash
   cd ~/Desktop/第7步-声卡
   sudo bash 装声卡.command
   ```

   U 盘里只有驱动压缩包（`post-install/KblAVSAudio-v1.0.zip`），没有这个脚本，所以直接用上面这份文件夹最省事。

2. 跑完**重启**
3. 验证：左上角 苹果菜单 → 关于本机 → 系统报告 → 音频，应该看到 **`KBL AVS Audio`**，里面有**内建扬声器**和**内建麦克风**

![音频验证](images/term1-audio.png)

看到这个，声音就通了。

---

## 第 8 步：验收清单

| 项目 | 应该看到什么 |
|---|---|
| 声音 | 播放一首歌，扬声器有声音；插耳机自动切换 |
| 麦克风 | 系统设置 → 声音 → 输入，说话时电平条会动 |
| Wi-Fi | 右上角能连上并记住网络 |
| 蓝牙 | 能连蓝牙耳机 |
| 触控板 | 双指滚动、三指切换正常 |
| 电池 | 右上角显示电量百分比 |
| 内置存储 | 关于本机里能看到约 128G |

全部对上，就装完了。

---

## 常见问题（都是我们踩过的坑）

**1. 刷了固件之后开机白字，最后一行是 `Halting on critical error`**
固件自带的 UEFI 安全策略在拦引导程序。解决：挂载内部磁盘的 EFI 分区，把 `config.plist` 里的
`UEFI → Quirks → DisableSecurityPolicy` 改成 `true`（改成启用）。改完就能开机。
（如果连系统都进不去：从 U 盘进 OpenCore，在菜单里选 `Reset NVRAM`，或直接用 U 盘上那份改好的 EFI 覆盖过去。）

![白字报错](images/05-白字报错.png)

**2. 装完没声音**
九成是 HAL 插件没装上，重跑第 7 步。注意：脚本可能提示「kext 不在 config.plist」——那是它翻到了 U 盘的 EFI，**忽略即可**。

**3. U 盘插上去机器不认**
换一个 USB-C 口试（机器左右各一个），或者换一根 C 转 C 的线；有些 A 转 C 的老转接头不认。

**4. 开机按 Esc 菜单里没有 U 盘**
U 盘没写成功，回第 2 步重写；注意别在 Rufus 里切成 ISO 模式。

**5. 抹盘时不小心抹了 U 盘**
U 盘要重做（回第 2 步），硬盘没事。

**6. 睡一觉醒来网页视频卡死 / 绿屏**
这是旧固件的已知问题：固件在启动末尾把 Intel ME 接口关掉了，显卡驱动拿不到固件，只能用最容易崩的调度方式。解决办法是刷一份**保留 ME 接口**的自编译固件，见第 0 步。

**7. 摄像头、隔空投送还是不行**
这两个是硬件和协议层面的限制，不是配置问题，装什么都补不上（前面那张表里说过了）。

---

## 附录 A：要不要换更新的 macOS

| 版本 | 能不能装 | 代价 |
|---|---|---|
| macOS 12 Monterey | **最推荐** | 现成 EFI 配套，最省事；只是部分新软件不再支持 |
| macOS 13 Ventura | 能 | 要把 Wi-Fi 驱动换成 Ventura 版本 |
| macOS 14 Sonoma | 能 | 要给核显注入 device-id，稳定性下降 |
| macOS 26 | 很勉强 | EFI 必须整体重做，Wi-Fi 改用第三方方案，隔空投送/接力全丢 |

想换 macOS 13 的话，只要把 EFI 里的 `OC/Kexts/AirportItlwm.kext` 换成 Ventura 版：

- 驱动已经放在本仓库的 **`附录A-换Ventura用/AirportItlwm_v2.3.0_stable_Ventura.kext.zip`**；
- 解压后取里面的 `AirportItlwm.kext`，直接替换内部磁盘 EFI 分区 `EFI/OC/Kexts/` 里的同名 kext 即可（config.plist 不用改）；
- 原项目：github.com/OpenIntelWireless/itlwm 的 releases。

## 附录 B：机器还是原厂固件？先刷成 MrChromebox UEFI

官方刷机脚本已经放在本仓库的 **`第0步-刷固件/下载站所需文件/firmware-util.sh`**（默认从 MrChromebox 官方源下载其余支持文件和该机型的 UEFI 固件；想改成从内网拉，见 0.5）。

这台机器要先刷成 MrChromebox 的 UEFI 固件（UEFI Full ROM）才能装 macOS：

1. 进 ChromeOS 的开发者模式（官方文档：docs.mrchromebox.tech/docs/boot-modes/developer.html）
2. 关闭固件写保护（docs.mrchromebox.tech/docs/firmware/wp/disabling.html）
3. 用官方脚本刷 UEFI 固件（docs.mrchromebox.tech/docs/fwscript.html）
4. 刷完进固件设置，**确认 Secure Boot 是关闭状态**

刷固件有风险，动手前把原厂 ROM 备份一份。

## 附录 C：相关项目与致谢

| 项目 | 地址 | 用在哪 |
|---|---|---|
| OpenCore | github.com/acidanthera/OpenCorePkg | 引导程序 |
| Pixelbook Go 的 EFI 基础配置 | github.com/Interstellar750/pixelbookgo_hackintosh | 本机 EFI 的来源 |
| 声卡驱动 KblAVSAudio | github.com/DexterSLamb/KblAVSAudio | 第 7 步的驱动，作者 DexterSLamb |
| Wi-Fi 驱动 itlwm / AirportItlwm | github.com/OpenIntelWireless/itlwm | 内置网卡驱动 |
| Chrome 机型装 macOS 的文档 | docs.chrultrabook.com | 固件与 ME 接口的说明 |
| MrChromebox 固件 | docs.mrchromebox.tech | 固件与刷写文档 |
| CCD 免拆机解锁与刷机（中文） | hollywoo.de/posts/chrultra/ | SuzyQable/CCD 路线详解：免拆机解锁写保护、开 CCD、刷第三方固件、常见问题 |

第三方组件的版本、来源与许可证详见 [CREDITS.md](CREDITS.md)；本仓库自身内容采用 MIT 许可证，见 [LICENSE](LICENSE)。

---

最后提醒一句：刷固件和抹盘都是不可逆操作，动手前把重要数据备份好。祝折腾顺利。
