# Current State

Updated: 2026-12-29

## Completed

- **面板快捷键修复（2026-12-29，v0.5.2）**：0.5.1 有未读消息时按 S 仍可能无效。面板改为按物理 S 键识别，在弹窗关闭或应用退出时移除本地监听。已备份 0.5.1，安装并重启 0.5.2 (12) 双架构本机构建。用户已在本机确认，打开弹窗单按 s 后未读数字消失。
  验证：99 项单元测试通过。原生冒烟脚本将按键投递到 AppKit 事件队列，验证单栏、双栏、重新打开、非拉丁字符、大写锁定、组合键和长按重复，以及设置窗口中的 S 不改变已读状态。测试使用虚构消息与临时配置。
  **[v0.5.2 已发布](https://github.com/zuijiaosy/gotify-mac/releases/tag/v0.5.2)**：提交 `f3b23a9`，[Release #12](https://github.com/zuijiaosy/gotify-mac/actions/runs/52429273126) 的测试、双架构构建、打包和发布均成功。已匿名下载 `Gotify-Mac-0.5.2.dmg`，核对 GitHub SHA-256、镜像完整性、版本 0.5.2 (12)、arm64 / x86_64 架构、签名和 `Applications` 链接。本机保留用户已验证的同源本地构建，公开安装包由 GitHub Actions 生成。

- **面板内按 s 全部已读（2026-12-29，ADR-017）**：单栏和双栏的工具栏均显示「全部已读 [s]」。单按 s 与点击按钮执行相同操作，无未读时按钮和提示一起变灰。关闭面板后，s、旧的 Control+Option+R 和自定义已读快捷键均不会触发已读。设置中仅保留显示/隐藏面板的全局快捷键，默认 Control+Option+G。旧配置无需手动修改。
  验证：96 项单元测试、Release 构建和 `bash scripts/shortcut-ui-smoke.sh` 通过。原生测试用虚构消息和进程内按键事件验证了 S 在单栏与双栏中的行为、已读水位线落盘、Command+S 和设置窗口中的 S 不触发已读。临时副本移除 S 绑定后，测试按预期失败。
  **[v0.5.1 已发布](https://github.com/zuijiaosy/gotify-mac/releases/tag/v0.5.1)**：提交 `ead8a36`。[Release #11](https://github.com/zuijiaosy/gotify-mac/actions/runs/52421094061) 排队 15 分钟仍未获得 macOS 构建机器，任务取消，未执行任何步骤。改用该标签的干净源码在本机重新跑通 96 项单元测试，构建并签名 arm64 / x86_64 通用应用，使用项目打包脚本生成并上传 `Gotify-Mac-0.5.1.dmg`。
  公开下载验证通过，SHA-256 与 GitHub 资产摘要一致。已检查镜像完整性、版本 `0.5.1 (11)`、双架构、签名与 `Applications` 链接。已备份 0.5.0，使用下载的 DMG 替换安装并重启，确认应用文件与发布包逐一一致，只有 `/Applications` 中的新版在运行。

- **界面改版（2026-11-25，v0.5.0）**：让 Gemini 4 Neon 与 Claude Opus 5.5 在独立 worktree 各出一版 UI 优化，用户对比截图后选定 Neon 版并实机试用后再调整。面板：单行工具栏（标题 + 未读数胶囊 + 连接状态胶囊 + 全部已读 + 齿轮菜单，齿轮去掉打开时的蓝色焦点框）；列表行只显示「优先级色点 + 应用名 + 时间」和标题两行，未读蓝点在标题左侧独立轨道，**不再显示正文摘要**（用户实测真实消息正文很长、列表过密），无标题消息用正文首段折叠成一行代替「（无标题）」；行间缩进细分隔线、悬停/选中态。详情：图标容器 + 标题 + 应用名·完整时间 + 优先级胶囊，正文字号行距放大，「复制内容」点击后短暂显示「已复制」。设置：服务器标签分组 + Token 显示/隐藏切换 + 未保存提示 + 测试结果独立一行；通用标签开关带副标题、快捷键键帽式录入控件。新增 `Views/PanelTheme.swift` 收拢面板与设置共用的颜色和按钮样式。系统通知横幅正文仍用 `previewText` 摘要，不受列表改动影响。
  另修复 `scripts/shortcut-ui-smoke.swift` 在 `536af69` 后无法编译（`GeneralSettingsTab` 新增 `model` 参数未同步）。
  验证：95 项单元测试通过，release 构建通过，已替换安装 `/Applications` 并由用户实机确认。**已知问题**：本机菜单栏右侧图标过满时，冒烟脚本新建的 `NSStatusItem` 宿主窗口高度为 0、`popover.show` 失败（"Panel did not open"），与 UI 改动无关，本次冒烟脚本未能完整跑通；README 截图改用离屏渲染真实 View + 虚构消息生成（`panel-list.png`、`panel-detail.png`、`settings-server.png`）。
  **v0.5.0 已发布**：提交 `33de7b7`，Release workflow 测试、双架构构建与 DMG 发布全部成功，产物 `Gotify-Mac-0.5.0.dmg`，<https://github.com/zuijiaosy/gotify-mac/releases/tag/v0.5.0>。下载验证：SHA256 与 GitHub 资产摘要一致，版本 `0.5.0 (10)`，包含 `arm64` / `x86_64`，ad-hoc 签名验证通过，`Applications` 链接正确；已用该 DMG 中的应用替换 `/Applications` 安装。

- **新消息系统通知横幅（2026-10-16，ADR-016）**：收到新消息时通过 `osascript display notification` 弹出系统横幅，标题「应用名: 消息标题」，正文为列表行摘要（与主界面一致）。「设置 → 通用」新增「新消息弹出系统通知」开关，即时写入 config.json 的 `notificationsEnabled` 字段，默认开启。点击横幅后需自行打开主界面查看详情。**v0.4.0 已发布**（提交 `536af69`，<https://github.com/zuijiaosy/gotify-mac/releases/tag/v0.4.0>，此前未记录）。ad-hoc 签名下 UNUserNotificationCenter 授权被系统拒绝，NSUserNotificationCenter 投递也被静默，改用 osascript 绕过该限制，实测 `/Applications` 路径下可正常弹出横幅。95 项单元测试通过。未替换已安装应用。

- **重新打开面板回到最新消息（2026-10-12）**：菜单栏图标和全局快捷键共用打开入口，每次打开时更新展示标识并重建消息列表，清除上次浏览旧消息留下的滚动位置。面板保持打开时，查看旧消息、切换详情和全部已读不会触发该重置。95 项单元测试通过；`bash scripts/shortcut-ui-smoke.sh` 使用虚构消息验证单栏、双栏滚到旧消息后，分别通过图标和快捷键重开时实际滚动位置回到顶部，原有尺寸、白底、全部已读、设置与 Carbon 检查也通过。独立副本移除列表展示标识后，回归检查检出重开未回到最新消息的问题。跨应用物理按键与点击外部关闭仍待手工验收。**v0.3.2 已发布**：提交 `3c51136`，Release workflow 测试、双架构构建与 DMG 发布全部成功，产物 `Gotify-Mac-0.3.2.dmg`，<https://github.com/zuijiaosy/gotify-mac/releases/tag/v0.3.2>。未替换已安装应用。

  安装包下载验证：DMG 完整性及 SHA256 与 GitHub 资产摘要一致，版本 `0.3.2 (8)`，包含 `arm64` / `x86_64`，ad-hoc 签名验证通过，`Applications` 链接正确；已卸载验证用挂载卷，未运行或安装应用。

- **面板白底优化（2026-09-05）**：消息面板改为不透明白底，固定浅色主题与深色文字，避免半透明底色影响阅读。原生 UI 冒烟检查增加深色应用外观下的原始像素检查，已验证单栏、双栏背景为不透明白色。**v0.3.1 已发布**：提交 `ca0388b`，Release workflow 测试、双架构构建与 DMG 发布全部成功，产物 `Gotify-Mac-0.3.1.dmg`。
- **v0.3.0 已发布（2026-09-05）**：提交 `f1db953`，Release workflow 成功，包含 Apple Silicon / Intel 通用 DMG。

- **两个全局快捷键（2026-09-05，ADR-015）**：默认 Control+Option+G 显示/隐藏消息面板，Control+Option+R 后台全部已读；「设置 → 通用」仅增加这两项，支持录入、清除、立即保存、冲突提示与失败回退。Carbon 独占注册，不申请辅助功能或输入监控权限；录入期间暂停注册，取消、失焦、关闭或切换标签后恢复，按下/释放去除长按重复。配置兼容旧文件，null 表示用户禁用，错误快捷键字段不影响其他配置。菜单栏改由 NSStatusItem + transient NSPopover 承载原 SwiftUI 面板，鼠标与快捷键使用同一入口；设置改为控制器持有的 NSWindow + SwiftUI TabView，保留顶部标签与标准编辑菜单。全部已读在无未读时为空操作，避免空列表将持久化水位线清零。
  验证：95 项单元测试通过（新增 13 项），Release 构建通过；`bash scripts/shortcut-ui-smoke.sh` 使用虚构消息和临时配置验证单栏/双栏尺寸、鼠标与快捷键动作交替、关闭重置、后台全部已读落盘、设置窗口和录入暂停/恢复，截图位于忽略目录 `build/shortcut-ui/`。真实跨应用键盘输入、点击面板外部关闭仍待手工验收；自动化进程未获辅助功能权限。未替换已安装应用，未发布。

- 项目文档、协作规则、ADR-001~008。
- SwiftPM 工程 + 打包脚本（ad-hoc 签名 .app）+ `start.sh` 一键启动。
- 本地 Gotify 服务端（docker，18080 端口），健康与消息收发验证通过。
- **MVP 功能全部落地**：
  - REST 消息/应用加载（GotifyClient）。
  - 菜单栏面板 UI：单栏简洁列表 ↔ 点击展开双栏详情（用户选定方案 1+5），优先级四档色点。
  - WebSocket 实时接收（ping 确认握手、指数退避重连、重连后补拉去重）。
  - 系统通知（前台横幅、仅新消息、非 .app 环境安全降级）。（2026-08-09 已移除 UI 入口，ADR-012）
- 测试：37 个用例全绿（单元 35 + 集成 2）；集成测试打真实服务端（`GOTIFY_E2E=1 scripts/test.sh`）。
- **设置窗口**（方案 2：Settings scene + TabView 顶部标签，ADR-009）：
  - 服务器标签：地址/Token 草稿编辑 + 「测试连接」（复用 currentUser，错误分类文案）+ 「保存并连接」显式提交（仅身份变化触发重连）。
  - 通知标签：启用/声音开关即时生效（AppConfig 新增 notificationsEnabled/soundEnabled）。（2026-08-09 标签已随 ADR-012 移除，配置字段保留）
  - AppConfig 支持 save（目录创建、原子写后重设 600、prettyPrinted）与缺字段容错解码；路径可注入，磁盘往返/权限/兼容均有测试。
  - 入口：面板 gearshape 菜单「设置…」；LSUIElement 下打开前手动 activate + makeKeyAndOrderFront 双保险。
- `scripts/test.sh`：解决纯 CLT 环境 Testing.framework 不在默认搜索路径的问题。
- `scripts/e2e-ui-check.sh`：半自动端到端验证（起服务端→发消息→AX 开面板→截图）。
- **开源准备（2026-08-09）**：MIT LICENSE（© zuijiaosy）、README 重写为标准开源格式（徽章/截图/安装/配置/贡献指南）、功能截图入库 `docs/screenshots/`（面板列表、设置-服务器、设置-通知）。

- Codex 多轮对抗审查 6 轮共 17 条发现，全部核实为真并修复（含连接恢复、通知恰好一次语义、并发竞态、测试隔离等）。

- **发布流程（2026-08-09，ADR-013）**：`scripts/make-dmg.sh` 把 `.app` 打成含 `/Applications` 快捷方式的 DMG；`build-app.sh` 新增 `APP_VERSION`/`APP_BUILD`/`APP_ARCHS` 环境变量；`.github/workflows/release.yml` 在推 `v*` 标签时跑测试 → 出 arm64+x86_64 通用二进制 → 打 DMG → `gh release create` 上传到 Releases。签名仍为 ad-hoc、不公证，用户首次打开需手动放行。**v0.2.0 已发布（2026-08-09）**：workflow 一次跑通，`lipo` 确认 x86_64+arm64 双架构，DMG 下载挂载验证通过。

- **全部已读（2026-08-09，ADR-011）**：面板右上角 `checkmark.circle` 按钮把已读水位线 `lastReadMessageID` 推到当前最大消息 id 并落盘 config.json；未读消息标题前显示 accent 色小蓝点，菜单栏铃铛在有未读时变为 `bell.badge`；换服务器身份时水位线归零。测试 67 个用例全绿（新增水位线读写往返与旧配置兼容 2 个）。
- **Markdown 正文渲染（2026-08-09，ADR-010）**：解析 `extras.client::display.contentType`，详情页渲染加粗/斜体/行内代码/链接/无序列表/ATX 标题，列表行与通知横幅显示剥标记后的纯文本；畸形 extras 降级为纯文本且不影响整条消息解码。测试 58 个用例全绿（新增 21 个，含畸形 extras 参数化与 markdown 端到端）。动因：codexzh / cczh / auto-gpt-plus 三个项目把管理员通知从邮件迁到 Gotify，正文改用 Markdown。

- **面板"鬼影"窗口修复（2026-08-10）**：用户实测出现窗口停在 641pt（双栏宽）而内容 360pt 居中、四周露出一圈空白鬼影的状态（截图几何比例 1.78 与 641/360 精确吻合）。程序化探针验证了 6 条状态切换路径（离屏/可见/竞态的展开与收窄、关闭重开）窗口 resize 均正常，未能复现精确触发点——嫌疑最大的是"展开详情后点击面板外部关闭"这条需要真实鼠标事件的路径（本机 agent shell 无辅助功能权限，无法模拟）。修复采用自愈兜底：`PanelView` 的 background 挂 `PanelWindowSizeEnforcer`（NSViewRepresentable），布局时发现窗口 frame 与内容尺寸不一致即缩回内容大小（保持顶边与水平中心）并 `invalidateShadow()`；正常路径下尺寸一致为空操作，探针复测确认对 6 条正常路径零影响。67 测试全绿。**待用户按原路径实测确认鬼影不再出现。**无回归单测：需要真实 WindowServer 交互，超出单元测试能力。**v0.2.1 已发布（2026-08-10）**：workflow 全绿，Release 含 `Gotify-Mac-0.2.1.dmg`。

- **工具栏可点性优化（2026-08-14）**：「全部已读」由 borderless 图标按钮改为 `.bordered` 的图标+文字按钮（点击区从 ~16pt 图标扩大到整枚按钮），是高频操作；连接状态不再展示用户名（`statusText` 的 connected 分支改为「已连接」），改为彩色圆点（绿=已连接／橙=检查中·重连中／红=失败／灰=未配置）+ 短文案，移到标题右侧，右侧留给操作按钮。67 测试全绿。

- **列表相对时间（2026-08-14）**：消息行时间从「14:32」改为「5 分钟前 · 14:32」，绝对时间保留；相对时间为分钟粒度（<1 分钟「刚刚」，<60 分钟按分钟，<24 小时按小时），超 24 小时只留绝对日期时间（窄栏 240pt 放不下两段，且日期本身已说明远近）；服务器时钟超前导致的未来时间显示「刚刚」。`PanelView` 持 `@State now`，60 秒 Timer 推进 + `onAppear` 复位，面板常开时相对时间自动跟进。新增 `MessageRowViewTests` 6 例，73 测试全绿。

- **v0.2.2 已发布（2026-08-14）**：含上面两项面板 UI 优化；release workflow 全绿（测试 → 通用二进制 → DMG → Release），产物 `Gotify-Mac-0.2.2.dmg`（571 KB），下载地址见 <https://github.com/zuijiaosy/gotify-mac/releases/tag/v0.2.2>。

- **断联时点「重新连接」崩溃修复（2026-08-20）**：4 份崩溃报告（0.2.1/0.2.2）栈完全一致——`GotifyStream.ping` 里 `CheckedContinuation` 被二次 resume 触发 SIGTRAP。根因：断联退避期间流循环挂起在 `sendPing` 上，此时 `refresh()` 取消旧流触发 `wsTask.cancel()`，Foundation 会把 `pongReceiveHandler` 回调两次（一次 ping 失败、一次取消）；已连接时挂起点在 `receive()`，无此问题，故只在断联重连时崩。修复：`ping` 的 continuation 用 `OSAllocatedUnfairLock` 做只 resume 一次保护，并抽出可注入 `send` 的重载供测试。回归测试 2 例（去掉保护实测复现同款 `SWIFT TASK CONTINUATION MISUSE` 崩溃，加回后通过），75 测试全绿。**v0.2.3 已发布（2026-08-20）**：workflow 全绿（测试 → 通用二进制 → DMG → Release），产物 `Gotify-Mac-0.2.3.dmg`（573 KB），<https://github.com/zuijiaosy/gotify-mac/releases/tag/v0.2.3>。

- **设置窗口「通用」标签 + 开机自启（2026-08-28，ADR-014）**：`LaunchAtLogin.swift` 封装 `SMAppService.mainApp` 的 register/unregister；开关状态**不落 config.json**，每次标签出现时读 `SMAppService.mainApp.status` 作唯一真值，注册失败开关回弹到系统真实状态并显示系统原文 + 「确认应用在应用程序文件夹」指引，`requiresApproval` 时提示去系统设置允许。同标签展示 bundle 版本号（动因见下条：用户此前无从判断自己跑的是哪个版本）。`build-app.sh` 无需改动（`mainApp` 不需要 helper bundle）。**ad-hoc 签名下的真实行为待用户实测**（BTM 以 code signature 标识登录项，ad-hoc 每次构建 cdhash 都变）。

- **重连闪退收尾：真因是没升级，外加三项预防性加固（2026-08-28）**：用户报「重新检查连接仍会闪退」，取证后确认**不是代码回归**——`/Applications/Gotify Mac.app` 装的仍是 0.2.2（8-14 构建），三份新崩溃报告（8-24/25/26）`app_version` 全是 0.2.2，栈里符号是旧签名 `ping(_:)`（修复后应落在 `ping(send:)`），即 v0.2.3 的修复从未装到机器上。已本地构建 0.2.4 替换安装。
  在此之上做了三项**预防性**加固（均无崩溃报告佐证）：
  1. `receive()` 补同款保护——它与已修的 `sendPing` 完全同构，且此前用的是 Foundation 自动生成的 async thunk，continuation 不由我们掌握、无从保护；现改用 completion handler 版，与 ping 共用新的 `firstResult` 收敛器（只认首次回调）。
  2. `ping` 加 10s 超时——原实现只防「多回调」没防「零回调」，Foundation 在 wsTask 已终态时若吞掉回调，continuation 永不 resume，整条流永久挂起且 `cancel` 唤不醒，每点一次重连再泄漏一个 Task。超时任务的取消放在 `defer` 而非 `finish` 里，避免 `OSAllocatedUnfairLock` 不可重入导致死锁。
  3. 「重新检查连接」加节流——`AppModel.isRefreshing` + 按钮 `.disabled`，连点不再并发起多条 WebSocket（这正是用户描述的操作特征）。`scheduleRetry` 撞上进行中的刷新时跳过该次重试，是预期行为。
  明确**不做**「refresh 等旧流真正退出再开新流」：做完 1、2 之后新旧连接短暂并存的唯一危害只剩多一次幂等补拉，而 `await streamTask?.value` 有引入新死锁的实际风险。
  另排除一个误报：曾怀疑 `GotifyClient.makeRequest` 的两处 `!` 会崩，实测否掉——能通过 `URL(string:)` 的输入都不会让 `URLComponents.url` 返回 nil，`"127.0.0.1:18080"` 这类畸形输入在 `URL(string:)` 就被挡掉并走 `.unconfigured`。
  测试 82 例全绿（新增 7：receive 二次回调 2、ping 超时/正常 2、LaunchAtLogin 纯函数 3）。摘掉保护实测复现同款 `SWIFT TASK CONTINUATION MISUSE` + signal 5，加回后通过。三轮 docker down/up 断连重连压测应用全程存活、无新增崩溃报告。

- 快捷键原生补充验证已通过：Carbon 注册、真实 C 回调分发、长按去重及注销后重新注册；该检查发送进程内 Carbon 事件，不模拟跨应用物理按键。

## In Progress

- 快捷键实机验收：面板内单按 s 已确认。跨应用显示/隐藏、点击外部关闭、修改组合键及重启后恢复、冲突提示仍待手工验收。

- 设置窗口手工验收剩余项（截图已确认：窗口可打开前置、TabView 为顶部工具栏标签样式、连接状态正常，见 `docs/screenshots/`）：
  1. 服务器标签：错 token 测试连接显示「Token 无效（401）」；逐键输入不触发重连。
  2. 保存后 `cat` config.json 新字段写入、`ls -l` 权限 `-rw-------`（单测已覆盖，实盘顺手确认即可）。

## Not Implemented

- 系统睡眠/唤醒专门处理（当前靠重连退避兜底）、网络切换主动探测。
- 消息删除、逐条已读（当前只有全部已读水位线，ADR-011）。
- PR/push 的持续集成（当前只有打标签触发的发布 workflow）、应用内自动更新、公证。

## Known Issues

- 菜单栏空间不足时，新建的状态栏按钮可能没有可用高度。原生冒烟脚本此时将同一个按钮放到临时窗口中，继续验证弹窗与快捷键。该处理仅用于测试。
- 端口 8080 被本机 nginx/OrbStack 占用，服务端固定用 18080。
- **v0.2.3 以前的版本存在 `GotifyStream.ping` continuation 二次 resume 崩溃**（断联时点「重新连接」触发）。本机曾因迟迟未升级而在 8-24/25/26 持续复现同一个已修 bug，一度被误判为修复失效——排查崩溃前先用设置窗口「通用」标签核对运行中的版本号。
- 开机自启在 ad-hoc 签名下的行为未经验证（ADR-014），可能注册失败或在系统登录项里显示异常。
- Token 明文存 config.json（权限 600，ADR-008 已知取舍）。
- macOS 26 实测系统通知授权对 ad-hoc / 自签名 / Apple Development 证书均难以稳定通过（拒绝记录绑定应用路径且无法在系统设置中重置），已决策放弃系统通知横幅并移除其 UI 入口（工具栏警示图标、设置「通知」标签），以菜单栏未读圆点为唯一提醒（ADR-012）。
- 面板宽度两档硬切无动画（NSPanel resize 与 SwiftUI 动画不同步，属有意取舍）。
- 发布脚本的双架构构建（`APP_ARCHS="arm64 x86_64"`）走 xcbuild，需要完整 Xcode。本机纯 CLT 环境可以分别构建 arm64 和 x86_64，再用 `lipo -create` 合并并重新签名，0.5.1 已验证。

## Next

1. 有未读消息时，在其他应用中按 S 和原已读组合键，确认未读角标保留。用户授权终端权限后跑 `scripts/e2e-ui-check.sh` 完成 UI 截图验收；按上面清单手工验收设置窗口。
2. 在真实 Mac 上手工验证 v0.2.0 DMG 的 Gatekeeper 放行步骤（右键打开 / xattr）与安装体验。
3. 实测开机自启在 ad-hoc 签名下是否真的生效（打开开关 → 系统设置查登录项 → 重启验证），结果回填 ADR-014。
4. 后续迭代：睡眠/唤醒处理。
