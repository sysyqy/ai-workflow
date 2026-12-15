---
name: apple-design
description: >-
  当构建或重构个人主页、开源项目官网、GitHub Profile README、SVG 视觉图卡或 Web 界面，需要贯彻 Apple 极简栅格秩序、液态玻璃（Liquid Glass）光学层次、单色线性图标、等宽数字排版与真实业务文案时激活。
---

# Apple Design 工程设计规范

## 1. 统一间距与栅格系统

- **8px 基准节奏**：全站间距严格取自 `4 / 8 / 12 / 16 / 24 / 32 / 48 / 64px`，禁止出现随机像素值（如 `13px`、`22px`、`37px`）。
- **Web 12 列栅格**：主容器宽度收敛在 `1040px–1120px`，桌面端 12 列、平板 6 列、移动端单列，卡片间距统一 `16px` 或 `24px`，卡片内边距统一 `24px` 或 `32px`。
- **GitHub README / SVG 画幅对齐**：所有定制 SVG 卡片严格采用等宽画幅（如 `960px`），多卡片并排须与主画幅左右边缘像素级对齐，避免 `width="49%"` 换行错位。

## 2. 视觉降噪与液态玻璃（Liquid Glass）层次

- **极致收敛色彩**：页面以中性黑白灰阶为主骨架（Light：`#FFFFFF` / `#F5F5F7` / `#1D1D1F` / `#6E6E73`；Dark：`#0A0A0D` / `#141418` / `#F5F5F7` / `#8E8E93`），全页至多使用 **1 个** 低饱和强调色（如 `#0071E3` / `#2997FF`）用于交互焦点与主操作。
- **液态玻璃在亮色模式的显影关键**：纯白画布叠白玻璃会失去折射层次。亮色模式下底层应铺设极柔和低饱和度的冷暖漫反射氛围光场（如冰川淡蓝/珍珠微紫/浅雾青），配合半透明表面（`rgba(255,255,255,0.52)` + `backdrop-filter: blur(28px) saturate(210%)`）、顶部镜面高光内边（`inset 0 1.5px 0 rgba(255,255,255,0.95)`）与细腻的鼠标掠光边缘折射，做到通透清晰而不花哨。
- **去重描边与噪点**：禁止给卡片套重边框、霓虹彩框或堆砌彩色 Shields 徽章墙。

## 3. 零 Emoji、单色线性图标与精简图表

- **零 Emoji 铁律**：标题、正文、列表、按钮、卡片内严禁使用任何 emoji 作为装饰或状态标签。
- **单色线性图标**：统一使用 `16px` 或 `20px` 画框、`1.5px` 统一描边、`stroke-linecap="round"`、`stroke-linejoin="round"`、`fill="none"` 的极简线性 SVG 图标，颜色继承文本色（`currentColor`）。
- **精简图表呈现**：去除网格噪线、对齐基线与数轴，只呈现真实有效指标，禁止堆砌暴露 `0` 值或风格割裂的第三方统计卡片。

## 4. 字体栈与真实业务文案

- **字体规范**：
  - 英文与正文无衬线：`-apple-system, BlinkMacSystemFont, "SF Pro Display", "SF Pro Text", "Inter", "PingFang SC", "Microsoft YaHei", sans-serif`
  - 代码、版本号与数字：`ui-monospace, "SFMono-Regular", "JetBrains Mono", "Cascadia Mono", Consolas, monospace`，所有数据指标强制开启 `font-variant-numeric: tabular-nums`。
- **去 AI 废话文案**：禁止空洞营销形容词与模版套话；改为**一句话定位 + 真实机制 + 可核验数据对比**，绝不编造虚假数据。

## 5. 可选高阶背景：Gemini 交互式凹凸点阵（Web / GitHub Pages）

- **物理视觉模型**：全屏等距点阵（如 `28px` 间距）；鼠标靠近（内圈 `r < 95px`）时点半径放大、微向外推并透出强调色形成“凸起感”；过渡外圈（`95px–190px`）点半径轻微收缩且微弱压暗形成“周围凹下去”的反差势能场；远离区域回归克制底纹。
- **工程实现要求**：使用 Canvas 2D + `devicePixelRatio` 适配 + 阻尼插值（`lerp`）保证 60fps 流畅；必须遵守 `@media (prefers-reduced-motion: reduce)`；GitHub `README.md` 处于 `<img>` 沙箱，交互背景部署在 GitHub Pages 或独立 Web 站点并在 README 放入口。

## 6. 交付前自检清单

- [ ] 全页无 emoji、无彩虹徽章墙、无空壳占位或死链
- [ ] 间距全部落在 `8px` 栅格体系内，左右边缘严格对齐，锚点跳转不遮挡标题
- [ ] 亮/暗双模式下液态玻璃折射层次清晰，无多余重描边
- [ ] 英文无衬线 + 等宽数字 `tabular-nums` 已配置，所有数字均来自真实核验
