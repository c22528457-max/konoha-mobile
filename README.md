# 木叶村 · 忍界生存战（KonohaMobile）0.8.1 Godot 源码重建

从 `KonohaMobile-0.8.1.apk`（包名 `com.konoha.village.explore`，versionName `0.8.1`，versionCode 11）中提取并重建的 Godot 4.8 工程源码。

## 已还原

- `project.godot`：从 APK 的 `project.binary` 还原（名称、版本 0.8.1、主场景、特性、窗口和渲染配置）。
- `scripts/*.gd`：22 个脚本，从 APK 的 GDScript 字节码（`.gdc`）重建。
- `scenes/main.tscn`：从主场景二进制还原，根节点 `KonohaMain` 挂载 `scripts/main.gd`。
- `shaders/`：`paper.gdshader`、`paper_fast.gdshader`、`ui_gradient.gdshader`。
- `assets/*.json`：`game.json`、`manifest.json`、角色清单、可破坏区块清单、地形高度、树木实例、火影岩地图数据。
- `assets/collision/`：529 个区块碰撞数据（`.bin`）。
- `assets/audio/`：21 个音效/BGM，由随包 QOA（`.sample`）解码为 WAV。
- `assets/ui/icon.svg`：随包图标。

## 未包含

APK 里只保留了模型和图片的二进制导入产物（`.godot/imported/` 下的 `.scn`、`.ctex`），没有原始 `.glb` 和原图。因此仓库未包含：

- `assets/actors/*.glb`、`assets/chunks/*.glb`、`assets/base*.glb`、`assets/terrain.glb`、`assets/maps/hokage_rock/*.glb` 等模型；
- 角色/怪物贴图、场景贴图、`assets/ui/vista_hero.*`、`assets/ui/heroes/*.png` 等图片；
- `.godot/` 导入缓存。

当前工程可用来阅读/检查脚本，但不能直接跑出完整画面；补齐上述资源后可恢复。

## 还原说明

- GDScript 由 token 化字节码重建，语句、常量、缩进按原字节码恢复；空白和部分括号间距与原始手写源码可能有细微差别。
- 22 个脚本均通过 Godot 4.8 `--check-only` 语法检查。
- 0.8.1 包含战斗模式、4 个可玩角色（鸣人/佐助/小樱/斑）、六道佩恩 Boss/过场、探索与英雄选择等脚本。
- 版本号以 `project.godot` 和 `assets/game.json` 中的 `0.8.1` 为准。

旧版（0.2.x）重建源码保留在 Git 历史及 `v0.2.2` 标签中。
