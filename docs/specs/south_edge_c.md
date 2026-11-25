# 南沿方案 C 接入说明（给 Grok Build）

选稿：`playtest/screenshots/south_edge_options.png` 方案 C（细阴影 + 稀疏灌木/石/蕨）。
只做本单。**不要改 `Cliffs` 层任何格子。不要改 `Farm.gd` 镜头范围**（hudedge 正在做，底边 1280→1456）。不要跑 Godot / `check.sh` 以外的并行占用；本单也不必开 Godot 画图，按下面精确改即可。不要 `git add -A`，不要提交 `data/resource_sitemap.json`、`playtest/BUGS.md`、`playtest/*.log`。不 push。

## 1. 新图（已放好，无需 bump 子模块）

`res://assets/sprites/tiles/south_lip_shadow.png`（游戏资源已写入，自绘，无第三方像素）。

- 64×64 RGBA。上 48px 全透明；下 16px 为 4px 色带（对应 16px 源图 ×4），色 `(78, 124, 58)`，alpha 自北向南约 36 / 64 / 100 / 128，最底 2px 约 148。
- 导入：nearest、无损（`compress/mode=0`），不要 filter。Godot 打开工程会生成 `.import`。
- **不进私有子模块。** 阴影在主仓，子模块缺失时游戏仍要能跑、阴影仍要显示。

私有装饰全部已在当前 gitlink 指针 `2c241c11a2aa36253bf16080de94032de8733958` 里（`git -C assets/private/topdown_farm ls-tree -r 2c241c11` 已核对）。**不必 bump 子模块。**

## 2. 阴影层（只铺第 18 行）

在 `src/world/maps/content/FarmMap.tscn` 的 `FarmMap` 下新增一层，**不要动 `Cliffs` 的 `tile_map_data`**：

- 节点路径：`FarmMap/SouthEdgeShadow`（`TileMapLayer`）
- 插入位置：`TerrainOverlay` 之后、`Cliffs` 之前（树顺序保证同 z 时阴影不会盖住崖壁角）
- `z_index = 1`（Ground 默认 0，Cliffs / TerrainOverlay 已是 1，Decoration 是 2）
- `y_sort_enabled = false`，`texture_filter = 1`（nearest）
- **无物理。** 不要给这张图加碰撞。第 19 行 `lip_n` / `lip_n_b` 已有顶部 12px 碰撞（tileset 多边形 y=-32..-20，世界 y=1216..1228）。
- 自建仅 1 格的 TileSet（可新文件 `assets/tiles/south_lip_shadow_tileset.tres`，或场景内 SubResource）：tile 64×64，source 用上面那张 PNG，atlas `(0,0)`。不要改 `farm_tileset.tres` / `cliff_tileset.tres`。
- 只铺格子 **`(1,18)` 到 `(26,18)` 共 26 格**，同一张阴影瓦。
- **不要铺** `(0,18)`、`(27,18)`（已是 `cliff_inner_sw` / `cliff_inner_se`）。也不要铺第 19 行或以外。

替代做法（若不想做 TileSet）：同一节点改成 `Node2D`，用脚本或场景在每格左上 `(c*64, 18*64)` 放 26 个 `Sprite2D`，纹理同上，`centered=false`，`scale=Vector2.ONE`（这张是 64px 瓦片，**不要**再乘 0.5）。效果必须一样。

## 3. 装饰点（私有素材，子模块缺失则跳过）

已有结构（不要搬家）：

- 场景：`Farm.tscn` → `FarmMap`（实例 `content/FarmMap.tscn`）
- 装饰根：`FarmMap/Decoration/Decor`
- 脚本：`src/world/objects/FarmMapDecor.gd`（`_ready()` 里对 `PLACEMENTS` 调 `PrivateDecor.spawn`；找不到纹理则跳过）
- 生成：`src/world/objects/PrivateDecor.gd` `spawn(parent, relative_path, feet, kind)`
  - 根路径 `res://assets/private/topdown_farm/` + 相对路径
  - `ResourceLoader.exists` 为假则 `return null`（保持这个行为）
  - `DISPLAY_SCALE = 0.5`（2px 密度），`Sprite2D.centered=true`，`sprite.position = Vector2(0, -display_h * 0.5)`（根在脚底）
  - `StaticBody2D`：`collision_layer=1`，`collision_mask=0`，`y_sort_enabled=true`
  - `CircleShape2D` 现有默认半径是 bush=10、tree=14、其他=12（仅供参考，**6 个灌木/蕨 radius=0.0（PrivateDecor.spawn 传 0 时不加碰撞），3 块石头 radius=8.0；SOUTH_EDGE_PROP_CELLS 的不能铺路/锄地拦截不变**）；`collision.position = Vector2(0, -4)`

**本单改动：**

1. 给 `PrivateDecor.spawn` 增加可选参数 `radius: float = -1.0`。`radius >= 0` 时用传入值；否则仍用上面默认。不要改已有房子边灌木/石头的半径。
2. 在 `FarmMapDecor.gd` 新增 `SOUTH_EDGE_PLACEMENTS`（路径相对私有根目录），在 `_ready()` 里逐条 `PrivateDecor.spawn`：6 个灌木/蕨 radius=0.0（PrivateDecor.spawn 传 0 时不加碰撞），3 块石头 radius=8.0；SOUTH_EDGE_PROP_CELLS 的不能铺路/锄地拦截不变。不要把这些路径写进 `EDGE_PLACEMENTS`（那组是主仓 Kenney 保底）。
3. 子模块缺失时：这 9 个点全部 skip，**阴影层仍在**，场景不报错、可进农场。不必做 Kenney 替身（可选项，非本单范围）。
4. 不要改已有 `PLACEMENTS` / `EDGE_PLACEMENTS` 坐标。

约束：任意两件道具脚点至少隔 **2 个可行走格**（中心距 ≥ 192px；中间空出两格）。6 个灌木/蕨 radius=0.0（PrivateDecor.spawn 传 0 时不加碰撞），3 块石头 radius=8.0；SOUTH_EDGE_PROP_CELLS 的不能铺路/锄地拦截不变。玩家脚框是 `RectangleShape2D(24, 16)`，加上唇线 12px，这个间距不会把人卡在南沿。脚点都在第 18 行（y=1152..1215），贴唇线北侧。不要放 `(0,18)` / `(27,18)`。

### 9 个点（脚点 = 世界像素，格中心 x，y 略有 2–4px 起伏）

脚点 y 在 1210..1214（唇线世界 y=1216 以北）。显示尺寸是 x4 图再 ×0.5。

| # | kind | 相对路径 | 脚点 | 显示 | 半径 |
|---|------|----------|------|------|------|
| 1 | bush | `bushes/x4/separately/Assets_texture_shadow/Bush_simple1_2_x4.png` | `(160, 1212)` 格 (2,18) | 64×64 | 0.0 |
| 2 | rock | `rocks/x4/separately/Rock1_grass_shadow5_x4.png` | `(352, 1214)` 格 (5,18) | 32×32 | 8.0 |
| 3 | bush | `bushes/x4/separately/Assets_texture_shadow/Bush_simple2_1_x4.png` | `(544, 1210)` 格 (8,18) | 64×64 | 0.0 |
| 4 | bush | `bushes/x4/separately/Assets_texture_shadow/Bush_simple1_3_x4.png` | `(736, 1214)` 格 (11,18) | 32×32 | 0.0 |
| 5 | rock | `rocks/x4/separately/Rock1_5_x4.png` | `(928, 1214)` 格 (14,18) | 32×32 | 8.0 |
| 6 | bush | `bushes/x4/separately/Assets_texture_shadow/Fern1_2_x4.png` | `(1120, 1212)` 格 (17,18) | 64×64 | 0.0 |
| 7 | bush | `bushes/x4/separately/Assets_texture_shadow/Bush_simple2_2_x4.png` | `(1312, 1210)` 格 (20,18) | 64×64 | 0.0 |
| 8 | rock | `rocks/x4/separately/Rock1_grass_shadow5_x4.png` | `(1504, 1214)` 格 (23,18) | 32×32 | 8.0 |
| 9 | bush | `bushes/x4/separately/Assets_texture_shadow/Bush_simple1_2_x4.png` | `(1696, 1212)` 格 (26,18) | 64×64 | 0.0 |

相邻脚点 x 差均为 192。许可：CraftPix Freebie（灌木包 / 石块包），只走私有子模块，禁止把 PNG 拷进主仓。

## 4. 测试（加在 `tests/unit/test_core.gd` 或同目录新文件）

- 阴影只出现在 `(1..26, 18)`，`(0,18)` / `(27,18)` 以及第 19 行没有阴影瓦。
- `Cliffs` 层 row 18–22 与改前一致（可用格子集合或 atlas 对照；row 19 仍是 `lip_n`/`lip_n_b` 交错，row 20–22 仍是 `grass_high` `(4,2)`）。
- 9 个脚点两两 x 差 ≥ 192；6 个灌木/蕨 radius=0.0（PrivateDecor.spawn 传 0 时不加碰撞），3 块石头 radius=8.0；SOUTH_EDGE_PROP_CELLS 的不能铺路/锄地拦截不变。
- `PrivateDecor.spawn` 对不存在的路径返回 `null`，不抛错。

## 5. 提交范围（本地 commit，等 Codex APPROVE + 游戏测试 PASS）

只加/改：

- `assets/sprites/tiles/south_lip_shadow.png`（及 Godot 生成的 `.import`）
- `assets/tiles/south_lip_shadow_tileset.tres`（若采用 TileSet 方案）
- `src/world/maps/content/FarmMap.tscn`（只新增阴影层）
- `src/world/objects/FarmMapDecor.gd`
- `src/world/objects/PrivateDecor.gd`
- 对应测试
- 本文件 `docs/specs/south_edge_c.md`

## 附录：hudedge 镜头下沿（本单不改，只记录）

当前 `Farm.gd`：`HUD_BOTTOM_CAMERA_MARGIN = 176`，`farm_core_camera_limits()` = `Rect2i(0, -256, 1792, 1536+176)`，即 `limit_bottom=1456`。可见世界 y=1280..1456 = 第 20–21 行整行 + 第 22 行顶部 48px；右缘 x=1792 是第 28 列左沿。

**农场 `FarmMap.tscn`（已从 tile_map_data 解析，未跑 Godot）：**

- 地图默认 `size_in_tiles=(50, 35)`（场景未覆盖，与 Ground 格子 x=0..49、y=0..34 一致）。`SkyRect`（`Farm.tscn`，色 `Color(0.45, 0.75, 0.95)`，z=-10）按 `get_world_rect()` 加大边，铺在整张 3200×2240 后面。
- **Ground**：第 20–22 行（以及一直到第 34 行）cols 0–49 都有草瓦 atlas `(0,0)`。不是空的。
- **Cliffs**：第 20–22 行（及更南）x=-2..49 **全部是 `grass_high` atlas `(4,2)`**，含 cols 0–27 以及 x=1792 以东的第 28 列。第 19 行 cols 0–27 是 `lip_n` / `lip_n_b`，cols 28–49 是 `grass_high`。第 18 行仅 `(0,18)=inner_sw`、`(27,18)=inner_se`，cols 28–49 为 `grass_high`。
- 结论：镜头下放到 1456 后，y=1280..1456、x=0..1792 **看到的是高地草，不是蓝天 / 空板**。本单不必补第 20–22 行。

**海滩：** `Beach.gd` 已做 `limit_bottom += Farm.HUD_BOTTOM_CAMERA_MARGIN`（200→376）。`BeachMap` `position=(-980,-760)`，`size_in_tiles=(31,15)`，本地世界高 960，全局底边 y=200。Ground 只铺到本地 row 14（全局 y=0..200）。`Background` / `WaterLayer` 两个 ColorRect 在 `_setup_map` 里被设为 `visible=false`。真正垫底的是 `BeachMap/Decoration/IllustratedBackdrop`（`map_style="beach"`，节点本地 (980,760)，**全局原点 (0,0)**）。`_draw_beach()` 用海瓦从本地/全局 y=128 填到 y=2100（`OUTER_RECT` 高 3000）。因此全局 y=200..376 看到的是岸下水瓦，不是蓝空。本单不动海滩。
