# DT-2.0 上游同步记录

基于 BA7OGJ 原有 Lite 汉化 `6f6ea044ef58c2e73f7f2d8ca82597e6973b2888`，共同上游基线 `baed922f2fb4ceb7e1c3ffb599e48e4fe38a721d`，同步 HamRadioDude/NanoVNA-DipStick 的 `22ff9166dafd42b63e51986d071bf4995a773118`（DT-2.0-test5 `3c180cd` 后新增 key-font Part B 优化）。上游仓库与本仓库不是同一个 GitHub fork network，因此通过三方内容合并同步，保留原始历史、作者署名及 GPL 许可，不伪造上游合并父提交。

相关上游 PR: https://github.com/HamRadioDude/NanoVNA-DipStick/pull/254 和 https://github.com/HamRadioDude/NanoVNA-DipStick/pull/258 。本阶段仅同步 DT-2.0 基础架构；我们的 H4 SOLT/S21 和双语扩展将在后续独立适配。H4 不可再使用单个连续 BIN 刷写；原厂槽 0 保留，其他原厂槽可能被覆盖，仍需完整备份。原作者仓库写操作由 GitHub App 拒绝（403），此分支是待作者合并的预备基线，不是正式发布。
