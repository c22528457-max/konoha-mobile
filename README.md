# 木叶村 · 忍界生存战（KonohaMobile）0.9.0 Godot 源码重建

从 `KonohaMobile-0.9.0.apk`（包名 `com.konoha.village.explore`，versionName `0.9.0`，versionCode 12）中提取并重建的 Godot 4.8 工程源码。

## 已还原

- `project.godot`：从 APK 的 `project.binary` 还原（名称、版本 0.9.0、主场景、特性、窗口和渲染配置）。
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

## 0.9.0 的主要脚本变化（相对 0.8.1）

- `main.gd`、`game_rules.gd`、`hero_skill_cinematics.gd`、`battle_fx.gd`、`battle_ui.gd`、`battle_controller.gd`、`player.gd`、`tree_collision.gd`、`original_trees.gd`、`konoha_config.gd` 共 10 个脚本有改动。
- 主要涉及斑的技能演出（半身须佐双拳砸地、陨石范围/时序）、须佐状态下的移动/转向与碰撞半径，以及战斗特效和调试测试流程。

## 还原说明

- GDScript 由 token 化字节码重建，语句、常量、缩进按原字节码恢复；空白和部分括号间距与原始手写源码可能有细微差别。
- 22 个脚本均通过 Godot 4.8 `--check-only` 语法检查。
- 版本号以 `project.godot` 和 `assets/game.json` 中的 `0.9.0` 为准。

旧版源码保留在 Git 历史及 `v0.2.2`、`v0.8.1` 标签中。
