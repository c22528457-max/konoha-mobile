# 木叶村 · 掌上漫游（Godot 源码重建）

从 `konoha-mobile-release-test.apk`（2026-12-28 版）中提取并重建的 Godot 工程：

- `project.godot`：从二进制工程配置还原。
- `scripts/*.gd`：从 APK 的 GDScript 字节码重建的源码（格式经过整理，可能含少量可读性差异）。
- `shaders/paper.gdshader`、`assets/*.json`、`assets/terrain/*`、`assets/audio/*`、`assets/ui/konoha_panorama.png`：随包资源。
- `assets/colliders.res`：随包的碰撞数据资源（`.res` 二进制）。
- `scenes/main.tscn`：根据主场景中的 `KonohaMobile` 节点重建。

说明：APK 中只保留了模型场景的二进制导入产物（`.godot/imported/chunk_*.scn`、`base.glb-*.scn`），未包含原始 `.glb` 文件；若需要完整运行场景，需要从原工程补充 `assets/base.glb` 与 `assets/chunks/*.glb`。

## 2026-12-28 修改

- **移动键**：打开设置时清空摇杆/触摸状态并隐藏摇杆，关闭设置时再清一次，避免设置面板吞掉触摸抬起事件后角色持续移动。
- **帧率选择**：`project.godot` 中关闭 Android Swappy 的自动降帧模式（`swappy_mode=0`），帧率上限改为更精确地按 `Engine.max_fps` 执行；设置面板增加「不限」与当前屏幕刷新率提示。
- **分辨率**：手动选择 3D 渲染分辨率后会固定该比例，不再被自适应降分辨率覆盖；HUD 与设置面板会显示实际 3D 渲染像素尺寸。切回画质按钮会恢复该档位默认分辨率。
- **房屋显示**：可见区块从 3×3 扩展为带面数预算的外圈，额外区块的三角面预算约为原 3×3 视野的 1/3；外圈按「区块三角面数 + 本地物件（房屋）数量」优先级选择，本地物件多的房屋区块不切 LOD1。
- **地面碎块**：`assets/loose_cleanup.json` 记录了从 APK 导入网格中识别出的地面小型松散面片（≤4 个三角形、贴近地表的小块），运行时按顶点数/索引数及索引采样校验后剔除，共 135 个区块/LOD 条目、56,778 个三角形。若原始模型重新生成导致网格计数或索引顺序不同，会自动跳过该项清理。
