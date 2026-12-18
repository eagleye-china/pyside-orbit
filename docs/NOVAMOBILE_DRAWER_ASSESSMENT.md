# NovaMobile × NovaDrawer 评估与决策记录（2026-12-17）

> 来源：CSA 12-17 06:4x 一问 ——「我觉得还是有必要在 NovaMobile 组件添加 NovaDrawer（pyside-nova 库已有该组件），因为这是今后设计的大势所趋；针对具体的应用可以不用左侧抽屉，但作为一个基础移动应用组件应该有的，请评估」。
> 本记录只做评估与本轮零风险落地，**不改公共面、不重签冻结面**。

## 0. 结论速览

| 问题 | 结论 |
|---|---|
| 该不该让组件层具备左侧抽屉能力？ | **该**。用户判断成立：抽屉是移动应用基础导航范式，属于「组件能力供给」，与「某个具体应用用不用」是两个层次。 |
| 是不是要在 `NovaMobile.qml` 里焊一个公共 `drawer*` API？ | **不必现在做，且必须先经 CSA 明示重签**。现有 `overlaySlot` + `backRequested()` 已能让消费方零公共面变更装配出完整抽屉；把接线固化进组件是**增值**，不是**补缺**。 |
| 本轮落地什么？ | **路径 A**：官方装配范式（可运行 demo + 本决策记录），零门禁风险；**路径 B**（内置可选抽屉）给出完整设计与影响清单，待 CSA 明示重签 0.5.0 后实施。 |
| nova-shizi 会不会自动多出抽屉？ | **不会**。它用的是 `NovaMobileViewport`（纯几何壳），不是 `NovaMobile`；且用户已明确「具体应用可以不用」，本轮不碰应用 UI。 |

## 1. 现状盘点（实证，非推测）

### 1.1 pyside-nova 已有两个抽屉组件，且都在冻结面内

| 组件 | 模块 / 文件 | 语义 | 适用性 |
|---|---|---|---|
| `NovaDrawer` | `Nova.Controls` · `qml/Nova/Controls/NovaDrawer.qml` | 对标 Quasar QDrawer 的**常驻/推挤式**侧栏：left/right、mini 悬停展开、push/overlay 双模式、breakpoint 自动收起、宽度动画；**需 `NovaLayout` 宿主**兑现 `showIfAbove` / `autoCollapse` | 桌面/容器布局强，移动根壳不自带 NovaLayout |
| `NovaDrawerPanel` | `Nova.Composite.LayoutShell` · `qml/Nova/Composite/NovaDrawerPanel.qml` | **临时侧滑面板壳**：`open`、`side="right"`、`size`、`scrim`、`titleSlot`/`contentSlot`/`actionsSlot`、`closeRequested`/`requestClose()`；内部自带遮罩关闭、Escape 关闭、恒定锚链、单色系侧缘轨 | **最贴合移动抽屉** |

两者均已登记于 `api/nova-api-1.0.0.json` / `1.1.0.json` 冻结面（含 `openDrawer()` / `closeDrawer()` / `toggleDrawer()` / `ro zFixedDrawer:int`）。`examples/_kit/DrawerRecipe.qml` 已有一份消费侧配方，把 `NovaDrawer` 装配成完整 QLayout（9 个 Quasar Usage 变体）。

**判断**：用户口中的「NovaDrawer」在概念上指「左侧抽屉能力」；落到移动根壳应优先复用 `NovaDrawerPanel`（临时滑出 + 遮罩 + 关闭请求），而非把桌面常驻侧栏硬塞进手机壳。

### 1.2 NovaMobile 已具备抽屉装配的全部前置条件

`qml/Nova/Orbit/LayoutShell/NovaMobile.qml` 现有冻结面成员（`api/orbit-api-0.4.0.json`）：

```
props: bottomNavHeight, bottomNavSlot, contentSlot, headerHeight, headerSlot,
       isTouch, overlaySlot, safeBottom, safeTop, showBottomNav, showHeader
signals: backRequested()
```

- `overlaySlot: alias` → `_overlay`，`anchors.fill: parent`，`z: NovaTheme.zFullscreen`（全屏浮层层级）。`NovaDrawerPanel` 自身 `visible: open` + `anchors.fill: parent`，与「注入顶层须 `anchors.fill: parent`」契约天然吻合。
- `backRequested()` → 返回键信号，可接线「返回键优先关抽屉、抽屉已关再走返回」。
- `isTouch` / `safeTop` / `safeBottom` / RTL `LayoutMirroring` → 抽屉的触控尺寸、安全区、逻辑侧镜像已有宿主基准。
- `NovaMobile.qml` 已 `import Nova.Controls`；门禁允许 `QtQuick` + `Nova.Controls/Services/Design/Behaviors`，**`Nova.Composite.LayoutShell` 不在允许列表**（见 §6）。

### 1.3 与 `NovaMobileViewport` 的职责边界（顺带回答「是组件的问题吗」）

`NovaMobileViewport` 是**视口几何壳**（`default property alias content`、`frameWidth/Height`、`safe*`），只算几何、不碰业务内容与主题装饰；`NovaMobile` 是**成品 UI 根壳**（灵动岛 / Header / NovaPage / 底导航 / home indicator）。nova-shizi 通过 `NovaMobileViewport` 接管几何，TabBar 由应用自行注入。

底部锚定问题（12-17 §8.53/§8.54）的根因是**构建链 qrc 陈旧**（改 QML 未重编 `resources_rc.py`），不是组件几何契约缺陷；`frameHeight = root.height - safeTop - safeBottom` 在 `safeBottom=0` 时即全高，几何正确。**组件不需要为此改动。**

## 2. 为什么「应该有」是对的，但「焊进公共面」要慎重

- 「组件能力供给」≠「强制每个应用启用」。用户已把这条界限定得很清楚：*针对具体应用可以不用左侧抽屉*。所以任何落地都必须是**默认关闭、按应用选用**。
- 组件库的成本不在「能不能画一个抽屉」，而在**公共面永久承诺**：一旦把 `drawerOpen`/`drawerSlot` 写进 `NovaMobile` 根层，就进入 `orbit-api-*.json` 冻结面，后续所有 minor 都要背这份契约（a11y、RTL、键盘、遮罩、返回键优先级、动画时长）。
- 现状已能零成本装配（§1.2），说明**没有功能缺口**；B 的真实收益是把 15 行标准接线固化、统一语义并让画廊可演示，属于「反向打磨库组件」的增值项。

## 3. 三条路径与影响矩阵

| | A · 官方装配范式（本轮落地） | B · 内置可选抽屉（待明示） | C · 不做 |
|---|---|---|---|
| 做法 | `examples/layout_shell/mobile_drawer/`：`overlaySlot` 注入 `NovaDrawerPanel`，`backRequested` 接线关闭；`docs` 记录决策 | `NovaMobile.qml` 增 `showDrawer`/`drawerOpen`/`drawerSide`/`drawerSlot`/`openDrawer()` 等，内部接线；画廊加演示 | 维持 0.4.0 |
| 公共面 | **零变更**，16 类型 / 指纹 `a688e0a21a1875bd` 不变 | **成员增加 → 指纹漂移 → 重签 `orbit-api-0.5.0.json`**，包版本 0.5.0 | 零变更 |
| 门禁 `check_all.py` | 59/59 不受影响（新增 examples 目录不在校验清单） | `冻结面一致` 会红，直到重签；`EXPECT`=16、qmldir、画廊页数均不变 | 59/59 |
| 应用影响 | nova-shizi 零改动 | nova-shizi 零改动（用 Viewport），但**所有 NovaMobile 消费方**多一份契约 | 无 |
| 满足「基础移动应用组件应该有」 | 部分（能力 + 官方范式） | 完全（组件自带、开箱可选） | 否 |
| 边界风险 | 无 | **需 CSA 明示重签**（项目长期边界：冻结面 / V1.3.0 / Gate 1+R4 不变；新增公共类型需 CSA 明示重签） | 无 |

## 4. 路径 B 设计详述（供明示后直接实施）

新增公共面（全部默认关闭，保证「具体应用可以不用」）：

```
props:   showDrawer:bool = false        // 总开关，false 时内部不实例化任何抽屉 UI
         drawerOpen:bool = false        // v-model 式开关
         drawerSide:string = "left"      // 逻辑侧，RTL 由 NovaDrawerPanel.bySide 镜像
         drawerSize:real = 300
         drawerSlot:alias               // 注入 contentSlot 的业务菜单
         drawerTitleSlot:alias
signals: drawerOpened() / drawerClosed()
methods: openDrawer() / closeDrawer() / toggleDrawer()
```

内部接线要点：
1. `_overlay` 内实例化 `NovaDrawerPanel`（`showDrawer` 为真才建），`open: root.drawerOpen`，`side: root.drawerSide`，`size: root.drawerSize`，`scrim: true`，`onCloseRequested: root.closeDrawer()`。
2. `backRequested()` 语义改为「抽屉开则先关抽屉，否则照常发出」——**这是唯一会改变既有行为的地方**，需在 CHANGELOG 明示；若不愿动语义，则保留 `backRequested()` 原样，另加 `drawerCloseRequested()` 由宿主自行处理（更保守）。
3. `NovaDrawerPanel` 依赖 `Nova.Composite.LayoutShell`，而门禁 `allowed` 不含该模块 → 需在 `check_all.py` 的 `allowed_extra` 为 `NovaMobile` 开白（一次性、可审计）。
4. a11y：抽屉自身 decorative（语义由注入槽位承担），但 `openDrawer()/closeDrawer()` 需保证焦点进入/归还；`check_a11y.py` 复跑。
5. 重签链路：`__about__.py` / `pyproject.toml` → 0.5.0；`scripts/gen_api_freeze.py` **无参即写**（本脚本只有 `--check`，没有 `--write`；12-17 实施时更正）产出 `api/orbit-api-0.5.0.json`；`check_all.py` 59/59；画廊「API 冻结零漂移」文案更新；CHANGELOG / STATUS / 当日 memory 记账。

## 5. 与 nova-shizi 的边界

- 应用当前 `import Nova.Orbit` 用 `NovaMobileViewport`，**不是 NovaMobile**；A/B 均不自动给应用加抽屉。
- 用户已定：「左侧抽屉先不做，把我的页做成分组中心」（§8.54 已落地）。本轮不改应用导航范式，抽屉决策文档 §8.53 的结论「具体应用当前不加」继续有效，仅**升级为组件层能力供给**。
- 若将来应用要启用抽屉，按 §8.53 的触发条件（「我的」页 >8 项 / 新独立模块 / 平板形态）再评估。

## 6. 门禁/冻结面影响清单（本轮）

| 项 | 状态 |
|---|---|
| `api/orbit-api-0.4.0.json`（16 类型，指纹 `a688e0a21a1875bd`） | **未动** |
| `qmldir` / `EXPECT` / 物理 .qml | **未动** |
| `check_all.py` 59 项 | 本轮落地后复跑确认 59 PASS |
| `__about__.py` / `pyproject.toml` 0.4.0 | **未动** |
| gallery `layout_shells.qml` | **未动**（新增独立 demo 目录，不进组合壳画廊） |
| 新增 `examples/layout_shell/mobile_drawer/` + `docs/NOVAMOBILE_DRAWER_ASSESSMENT.md` | 消费侧 / 文档层，零门禁风险（与 `examples/_kit/DrawerRecipe.qml` 同口径） |

## 7. 决策点与触发条件

- **A 已完成**（本轮）：组件层具备可复制、可运行的官方抽屉装配范式，`nova-shizi` 零改动。
- **B 待 CSA 明示**：一句话「重签 0.5.0，把可选抽屉内置进 NovaMobile」即可按 §4 实施；在此之前不动公共面。
- **B 的触发条件**：出现第二个使用 `NovaMobile` 的消费方也需要抽屉，或画廊需要演示移动抽屉，或用户明确要「组件自带」而非「范式」。
- **不建议**的路径：把 `NovaDrawer`（桌面常驻侧栏）直接焊进移动壳、或让 `NovaMobileViewport` 承担抽屉 —— 两者都违背 §1.3 的职责边界。

## 8. 边界声明

零项目仓库 commit / push / tag / PyPI / 上架 / 发布；冻结面 V1.3.0 / Gate 1+R4 不变；pyside-nova 与 pyside-orbit 公共面均未改动；本轮新增内容全在 `docs/` 与 `examples/`（消费侧/文档层）。台账另记于 STATUS、CHANGELOG、当日 memory。

## 9. 路径 B 实施记录（12-17 10:0x，CSA「就按你的节奏实施」明示后）

> §0~§8 为 06:4x 评估时的**史料**，保留不回改；本节为 B 落地后的现行状态。

**决策取值**：D1 保守（`backRequested()` 语义不变，新增 `drawerCloseRequested()`）；D2 不动画廊（14 页/页名断言不动）；D3 最小面；D4 同批修 APK 缓存命名。

**实际公共面**（比 §4 设想收敛，少 3 个 props）：
```
props:   showDrawer:bool=false / drawerOpen:bool=false / drawerSlot:alias
signals: drawerOpened() / drawerClosed() / drawerCloseRequested()
methods: openDrawer() / closeDrawer() / toggleDrawer()
```
`drawerSide`/`drawerSize`/`drawerTitleSlot` 未上公共面，抽屉固定 left / 300 / showTitle:false，`scrim:true`；副作用是把永久契约压到 3+3+3。

**实现要点**：
- `_overlay` 内静态注入 `NovaDrawerPanel`，`open: showDrawer && drawerOpen`，`drawerSlot` alias 指向其 `contentSlot` 里静态 `Item` 的 data（避免 Loader + alias 无法指向动态对象）。
- **实证修复**：初版写了 `visible: root.showDrawer`，覆盖了 `NovaDrawerPanel` 内部的 `visible: open` → 面板常显，offscreen 两态截图 hash 相同（三态 `f454d7a5…` 全等）抓出；删掉外部 visible 后 closed/open/closed2 = `b4576139…`/`f454d7a5…`/`b4576139…`，**开有变化、关可还原**。
- `onCloseRequested` 同时发 `drawerCloseRequested()` 与 `closeDrawer()`；返回键优先级由宿主在 demo 里经 `onBackRequested` 自行接线，组件既有行为零变更。
- `check_all.py` 的 `allowed_extra` 为 NovaMobile 开 `Nova.Composite.LayoutShell`（orbit 首次依赖 nova 复合层，一次性可审计）；a11y 全文串扫不得出现 `Accessible.role/name`，本轮未触发。

**重签结果**：`__about__.py` / `pyproject.toml` = 0.5.0；`api/orbit-api-0.5.0.json` 由 `gen_api_freeze.py` 无参生成，**16 类型不变、指纹 `a688e0a21a1875bd` → `7e29bd2ff749cb0c`**（以工具输出为准，未预设）；`api/orbit-api-0.4.0.json` 保留不动。

**验证**：`check_all.py` **59/59 ALL GREEN**；`check_a11y.py` **16/16**；`gen_api_freeze.py --check` PASS；demo offscreen `rootObjects=1`、QML errors/warnings 0、390×780、抽屉开/合两态截图（`examples/layout_shell/mobile_drawer/state_{closed,open}.png`，中文方框系取证环境中文字库缺失，非布局缺陷）。

**联动提示**：`nova-forge` 的 7.5 段输入指纹含注入的 `pyside_orbit` 全树 → 下一轮打包必 miss 一次全量，之后命中快路径；`nova-shizi` 用 `NovaMobileViewport`，抽屉能力对它零影响。
