# 木叶村 · 掌上漫游（Godot 源码重建）

从 `konoha-mobile-release-test.apk`（2026-12-28 版）中提取并重建的 Godot 工程：

- `project.godot`：从二进制工程配置还原。
- `scripts/*.gd`：从 APK 的 GDScript 字节码重建的源码（格式经过整理，可能含少量可读性差异）。
- `shaders/paper.gdshader`、`assets/*.json`、`assets/terrain/*`、`assets/audio/*`、`assets/ui/konoha_panorama.png`：随包资源。
- `assets/colliders.res`：随包的碰撞数据资源（`.res` 二进制）。
- `scenes/main.tscn`：根据主场景中的 `KonohaMobile` 节点重建。

说明：APK 中只保留了模型场景的二进制导入产物（`.godot/imported/chunk_*.scn`、`base.glb-*.scn`），未包含原始 `.glb` 文件；若需要完整运行场景，需要从原工程补充 `assets/base.glb` 与 `assets/chunks/*.glb`。
