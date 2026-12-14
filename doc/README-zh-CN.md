# 本仓库改动说明（中文界面版）

本仓库在 [Dude Tested DipStick](../README.md) 的基础上做了三处改动，只影响
**DipStick Lite（2.8" NanoVNA-H，STM32F072）**。H4（STM32F303）版本保持原样。

- **汉化**：菜单和标题显示中文。
- **删除 SD 卡支持**：Lite 的界面原本就不使用 SD 卡。
- **字体方案**：英文继续使用原版平滑字体，中文使用 16×16 点阵字形。

| 菜单 | 天线检查 | 调谐模式 | 驻波比图 | 频段 | 校准完成 |
|---|---|---|---|---|---|
| ![菜单](dt-lite/menu-zh.png) | ![天线检查](dt-lite/antenna-check-zh.png) | ![调谐模式](dt-lite/tune-zh.png) | ![驻波比图](dt-lite/swr-chart-zh.png) | ![频段](dt-lite/bands-zh.png) | ![校准](dt-lite/calibrate-zh.png) |

## 1. 汉化范围

**已汉化**：标题栏和列表标题、主菜单和设置菜单的全部条目、频段/校准列表标题、
数字输入页标题，共 24 处（以 Lite 0.16 的界面为准）。

| 原文 | 中文 | 原文 | 中文 |
|---|---|---|---|
| Antenna Check | 天线检查 | Calibrate | 校准 |
| Tune Mode | 调谐模式 | Generator | 信号源 |
| SWR Chart | 驻波比图 | Screen | 屏幕 |
| Smith Chart | 史密斯圆图 | Jog | 旋钮 |
| HF Overview | 短波总览 | Power on | 开机 |
| Cable Check | 线缆检测 | ITU region | ITU 区域 |
| Coax Test | 同轴测试 | PC link | 电脑连接 |
| About | 关于 | Touch cal | 触摸校准 |
| Firmware | 固件 | 主菜单标题（DIPSTICK LITE） | 菜单 |
| 频段列表（BANDS） | 频段 | 校准列表（CALIBRATE） | 校准 |
| Settings | 设置 | SETTINGS 列表 | 设置 |
| ENTER TARGET | 输入目标 | ENTER FREQUENCY | 输入频率 |

**保留英文**：专业缩写和单位（SWR、Z0、VF、MHz、ohm）、按键提示（UP / DOWN /
BACK / OPEN / MENU 等）、状态与说明文字（GOOD、SHORTEN、Measuring... 等）、
频段名和同轴电缆型号。这样既保持专业术语的可读性，也控制了字库体积。

> 如需扩大汉化范围，直接把这些字符串改成中文，再运行
> `python3 tools/cjkfont.py` 重新生成字库即可，新增的汉字会自动收录。

## 2. 中文字库

- 生成脚本：`tools/cjkfont.py`
- 生成结果：`vna_modules/dtl_cjk.c`、`vna_modules/dtl_cjk.h`
- 字库来源：Noto Sans CJK SC（SIL Open Font License 1.1），本机
  `/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc`（第 2 个字体）；
  可用 `--font` 指定其它字体。
- 字形规格：16×16 单色点阵，与固件自带点阵字体使用同一种格式，不依赖内存缓冲。
- 收录方式：脚本扫描 `vna_modules/dtl_ui.c` 中的汉字，当前共 **58** 字，
  占用约 **1.9 KB** Flash。

重新生成（改动界面中文后执行）：

```bash
python3 tools/cjkfont.py --preview /tmp/cjk.png   # 预览字形
```

## 3. 删除 SD 卡支持

| 文件 | 改动 |
|---|---|
| `nanovna.h` | `__DT_LITE__` 下固定 `#undef __USE_SD_CARD__`（原来只在 `SMITH=1` 时关闭） |
| `Makefile` | F072 不再编译 `FatFs/ff.c`、`FatFs/ffunicode.c`；F303 保持不变 |

影响：Lite 不再提供 SD 卡控制台命令，也不再从 SD 卡读取 `config.ini`。
Lite 的界面本来就不使用这些功能。**H4 版本的 SD 卡功能不受影响。**

## 4. 字体方案：英文平滑 + 中文点阵

| 文件 | 改动 |
|---|---|
| `Makefile` | F072 重新编译 `vna_modules/dt_fonts.c`；只去掉 Lite 不用的 `dt_gfx.c`、`dt_screens.c` |
| `vna_modules/dtl_ui.c` | 混合文字层：ASCII 走平滑字体，中文走 16×16 点阵，支持 UTF-8、换行和裁剪 |
| `tools/cjkfont.py` | 生成中文字形（`vna_modules/dtl_cjk.c/.h`） |

字号对应关系：

| 界面字号 | 英文（平滑字体） | 中文（点阵） | 5 号数字 |
|---|---|---|---|
| size 1（标题栏、按键、说明） | `dt_font_smallb` 11px | 16×16 | — |
| size 2（菜单项、数值标签） | `dt_font_big` 20px | 16×16（在 20px 行内居中） | — |
| size 3 / 4（状态大字） | `dt_font_big` 20px | 16×16 | — |
| size 5（SWR 大数字） | — | — | `numfont16x22` 放大 3 倍 |

说明：

- 平滑字体只保留实际用到的 `dt_font_smallb` 和 `dt_font_big`；70px 的
  `dt_font_huge` 没有编入，5 号大数字继续用固件自带数字字体，节省约 4.3 KB。
- 中文在 20px 菜单行里垂直居中显示；中英文混排时中文略小于英文，这是
  16px 点阵的固有限制。
- 固件自带的 `x7x11b`、`x11x14` 不再被引用，链接时自动丢弃。

## 4b. 运算分摊（避免 CPU 峰值）

- 扫描结果最多每 **120 ms** 分析和重绘一次（`L_LIVE_MS`），快于屏幕需要的
  扫描不会重复占用界面线程。
- 5 号大数字改为按 3×3 像素块整块绘制，去掉了每个像素的除法（F072 没有
  硬件除法，原先单个大数字约 3000 次除法）。
- 电池 “100%” 宽度只计算一次；按键和触摸触发的重绘不受限频影响，保持跟手。

## 5. 资源占用（F072）

| 项目 | 改动后（基于 Lite 0.16） |
|---|---|
| Flash | **约 83800 / 98304 字节（余约 14.2 KB）** |
| RAM | **14776 / 16384 字节（余 1608）** |

上游 Lite 0.16 标准版只剩约 6 KB Flash；本版本去掉 SD 卡支持后腾出约
14 KB，用于中文字形（约 1.9 KB）和少量混合渲染代码。

## 6. 编译与烧写脚本

新增 `tools/build_f072.sh`：

```bash
tools/build_f072.sh           # 编译并检查尺寸、符号约定
tools/build_f072.sh clean     # 清理后重新编译
tools/build_f072.sh smith     # 带 Smith 圆图的版本（SMITH=1）
tools/build_f072.sh debug     # 调试版：USB 运行时日志（DT_DEBUG=1）
tools/build_f072.sh debug flash   # 编译调试版并烧写（选项可组合）
tools/build_f072.sh flash     # 编译后通过 DFU 烧写 build/H.bin
```

- 编译日志写入 `build/make_f072.log`，失败时只打印错误。
- 编译后自动运行 `tools/check_lite.sh`，报告 Flash/RAM 用量和符号约定。
- 切换 `smith` 变体会自动清理（编译宏不是 make 的依赖）。

烧写示例（需要 dfu-util，必要时加 `SUDO=sudo`）：

```bash
SUDO=sudo DFU_UTIL=/usr/bin/dfu-util tools/build_f072.sh flash
```

也可以直接用原来的命令：

```bash
make TARGET=F072 -j$(nproc)
dfu-util -d 0483:df11 -a 0 -s 0x08000000:leave -D build/H.bin
```

## 7. USB 运行时日志（调试构建）

调试版在 RAM 里记录运行日志，可通过 USB 串口读取：

```bash
tools/build_f072.sh debug          # 编译调试版
tools/build_f072.sh debug flash    # 编译并烧写
```

记录的内容：

- 启动版本（`boot Lite 0.16`）
- 界面切换（`view check sel 0`）
- 按键与触摸（`key 3 vmenu`、`touch 120,140 vcheck`）
- 每秒一条扫描结果（`sweep check swr 1.27 dip 14.100MHz ...`）
- 校准步骤、误判检查与保存结果（`cal measure step 1 warn 0`、`cal saved slot 0 bad 0`）

PC 端用任意串口工具（minicom、screen、PuTTY 等；Linux 一般为
`/dev/ttyACM0`，115200 8N1），先发一次回车进入命令行，然后：

```text
dtlog          一次性回读 RAM 中的日志
dtlog on       实时输出新日志（边操作边看）
dtlog off      停止实时输出
dtlog clear    清空日志
```

说明：

- 日志保存在 RAM（Lite 为 1 KB），复位即清空；满了自动丢弃最旧的行。
- 普通构建里日志代码会被编译为空，不占 Flash/RAM，行为和界面完全不变。
- 调试版资源：Flash 约 88300 / 98304 字节（余约 10 KB），RAM 15816 / 16384
  字节（余 568）。`dtlog on` 时日志由界面线程直接写 USB，主机不接收时
  可能拖慢界面，调试完请执行 `dtlog off`。

## 8. 测试

- PC 模拟器（`tools/sim/dtl_sim.c`）已同步：使用 `tools/sim/lite_font.h` 中的
  点阵字体副本，并更新了 `tools/sim/lite_golden.txt` 的界面指纹。
- 运行方法与 CI 相同：

```bash
cd tools/sim
gcc -O1 -g -w -fsanitize=address,undefined -fno-sanitize=object-size \
    -fno-sanitize-recover=undefined -o dtl_sim dtl_sim.c -lm
./dtl_sim --check lite_golden.txt
```

- 已验证：F072 默认构建、`SMITH=1` 构建、F303（H4）构建均通过；
  Lite 模拟器全部断言通过。

## 9. 已知限制

- 汉化范围限于菜单和标题，界面上其它文字仍为英文（见第 1 节）。
- 新增中文需要重新运行 `tools/cjkfont.py`，并把生成的两个文件一起提交。
- `README.md` 和 `CHANGELOG-DT.md` 中关于 Lite 的版本号、Flash 余量等描述
  针对原版发布，本仓库的实际情况以本文档为准。

## 10. 待办（记录，尚未实施）

- [ ] **5 号大数字改用平滑字体 `dt_font_huge`**（英文平滑、中文点阵方案的最后一块）。
  - 实测开销：字体 +4317 字节，RLE 解码代码约 +400 字节，去掉
    `numfont16x22` 省 1012 字节，**净增约 3.7 KB**。
  - 当前剩余 14540 字节，改后预计剩余约 10.8 KB；Smith 版再加 2.3 KB 仍够。
  - RAM 只需多约 64 字节 RLE 解码状态（当前余 1608）。
  - 显示：平滑大数字实际字高 49px（现在 numfont 3 倍为 66px）；`1.27` 宽 127px，
    数值区 166px 放得下，`12.34` 会略超但实际显示 `HIGH`（走 20px 字体）。
    与上游官方 Lite 0.16 的效果一致。
  - 实施步骤：
    1. 混合文字层加入 RLE 解码（`dt_font_huge` 为压缩字体）；
    2. size 5 切换到 `dt_font_huge`，移除 `numfont` 引用；
    3. 更新 `tools/sim/dtl_sim.c` 的像素开销测试、`lite_golden.txt` 和截图；
    4. 同步本文档第 4/4b 节和资源数字、README、CHANGELOG。
  - 验收：F072 普通版/调试版、F303 构建通过；模拟器全部断言通过；检查界面截图。
