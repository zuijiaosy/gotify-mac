# Architecture

Updated: 2026-12-29

## 当前实现

MVP 已实现（详见 ADR-006/007/008）：

- **Configuration**：`AppConfig.swift` 读写 `~/Library/Application Support/GotifyMac/config.json`（ADR-008/009）：服务器地址、Client Token、通知偏好、已读水位线与显示/隐藏面板的全局快捷键；缺字段容错解码、原子写后重设权限 600；load/save 路径可注入以便测试。写入由 `AppModel` 统一处理，View 不直接落盘；快捷键经 `saveShortcuts` 先保存成功再更新内存，错误反馈设置界面，不触发重连。
- **Networking**：`GotifyClient.swift`（REST：current/user、application、message 分页与补拉，`HTTPDataFetching` 协议注入可测）；`GotifyStream.swift`（WebSocket /stream，AsyncStream 封装，ping 确认握手，指数退避重连 1s→60s ±20% 抖动，取消即断开）。`sendPing`/`receive` 都不用 Foundation 的 async 版本，改由 `firstResult` 接管 completion handler：取消 wsTask 时 Foundation 可能把回调调两次，二次 resume continuation 会 SIGTRAP（ADR-014 条目下的 2026-08-20/28 记录）；ping 另加 10s 超时，防 Foundation 一次都不回调导致整条流永久挂起。
- **Message Store**：`MessageStore.swift`，纯逻辑 struct，按 id 去重/降序/保留最近 200 条（不落盘，符合 ADR-002），`merge` 返回真正新增项供通知判断。
- **Markdown 渲染**：`MarkdownRendering.swift`（ADR-010）。`GotifyMessage.extras` 解析 Gotify 约定键 `client::display.contentType`，声明 `text/markdown` 时详情页用 `MarkdownRenderer.attributedBody` 渲染样式，列表行与通知横幅用 `plainPreview` 剥标记后的纯文本（这两处无法渲染富文本）。未声明 contentType 的消息行为与改造前完全一致。extras 解码两级 `init(from:)` 均不抛错，畸形 extras 降级为 nil——`GotifyStream.decode` 用 `try?` 解码，抛错会导致实时消息被静默丢弃。
- **Notification Service**：`NotificationService.swift`，UNUserNotificationCenter 封装；非 .app 环境（swift run/测试进程）自动降级不触碰 UN API；`willPresent` 保证前台横幅；仅对 `insert` 成功的新消息通知。注意：本机 ad-hoc 签名下授权必被系统拒绝，服务静默降级，UI 入口已移除（ADR-012），提醒依赖未读圆点。
- **登录自启**：`LaunchAtLogin.swift`（ADR-014），`SMAppService.mainApp` 薄封装；系统是开关状态的唯一真值，不落 config.json；注册失败的中文提示与「待批准」提示是纯函数、有测试覆盖，`SMAppService` 本身不进单测。
- **协调者**：`AppModel.swift`（@MainActor @Observable），连接状态机（checking/unconfigured/connected/reconnecting/failed）、初始 REST 加载、流生命周期、重连后 `messagesNewer` 补拉、面板选中态、已读水位线（ADR-011：`markAllRead` 推进 `config.lastReadMessageID`，身份变化时归零）。
- **UI**：AppKit 应用生命周期持有 `MenuBarController`（ADR-015），用 `NSStatusItem` + transient `NSPopover` 承载 SwiftUI `PanelView`；鼠标与快捷键共用显示/隐藏入口，关闭时清除选中态。单栏 360 ↔ 双栏 641 两档定宽，由 popover.contentSize 控制，不再修补宿主窗口 frame。消息列表、优先级色点和详情视图继续复用；列表行只显示应用名、时间和标题，正文只在详情展示。面板与设置共用 `Views/PanelTheme.swift` 中的颜色与按钮样式。设置使用单例 `NSWindow` + SwiftUI `TabView`，手动激活并前置；通用标签包含登录自启、系统通知、面板快捷键和版本号。AppKit 编辑菜单保留输入框复制、粘贴等标准操作。
- **全局快捷键**：`GlobalShortcuts.swift` 仅注册显示/隐藏面板（默认 Control+Option+G）。Carbon `RegisterEventHotKey` 独占注册，按下/释放状态避免长按重复触发，无需辅助功能或输入监控权限。录入时暂停注册，完成、取消、设置失焦或关闭后恢复。修改失败回退旧注册并显示错误。配置缺字段采用默认，null 或非法值禁用该快捷键。退出时注销快捷键和事件处理器。
- **面板快捷键**：`MenuBarController` 在弹窗显示后安装 AppKit 本地按键监听，仅处理发往当前获得键盘焦点的面板窗口的物理 S 键（ADR-017）。忽略组合键和长按重复，允许大写锁定。快捷键和「全部已读 [s]」按钮共用 `AppModel.markAllRead()`，无未读时不写配置。面板关闭或应用退出时移除监听。旧配置中的 `markAllReadShortcut` 被忽略。
- **测试**：`Tests/GotifyMacTests/` 单元测试 + `GOTIFY_E2E=1` 门控集成测试（打真实 docker 服务端）；`scripts/test.sh` 包装 CLT 环境所需的 Testing.framework 路径；`scripts/e2e-ui-check.sh` 半自动 UI 截图验证。
- 打包 `scripts/build-app.sh` / 一键启动 `start.sh`；本地服务端 `deploy/gotify/docker-compose.yml`（2.7.3，端口 18080）。

尚未实现：系统睡眠/唤醒专门处理（当前依赖重连退避兜底）。

消息面板使用不透明白底并固定浅色外观，系统深色模式下同样保持深色文字与白色阅读背景，避免桌面内容透出影响阅读。

每次通过菜单栏图标或全局快捷键打开消息面板时，`MenuBarController` 更新 `AppModel.panelPresentationID`，`PanelView` 以该标识重建消息列表，清除上次滚动位置并从顶部展示最新消息。面板打开期间该标识保持不变，阅读旧消息或切换详情时不会因此重置滚动位置。

本文件以下内容是第一版的**目标架构基线**，用于约束后续实现；代码落地后，必须根据真实实现更新，并将已经实现与尚未实现的部分分开描述。

## 目标系统边界

```text
Gotify Server
    │
    ├── REST API ──────── 获取应用和消息
    │
    └── WebSocket stream ─ 接收实时消息
               │
               ▼
          Gotify Mac
          ├── Configuration
          ├── Networking
          ├── Message Store
          ├── Notification Service
          └── SwiftUI Menu Bar UI
```

Gotify Server 是远端消息内容的权威来源。macOS 客户端负责连接、展示、通知和有限的本地状态，不承担服务端职责。

## 目标模块职责

### Configuration

- 管理服务器地址和偏好。
- 服务器地址与 Client Token 保存在本地配置文件 `~/Library/Application Support/GotifyMac/config.json`（ADR-008，仓库之外）。
- 向网络层提供经过校验的连接配置。

### Networking

- 封装 Gotify REST API。
- 管理 WebSocket stream 的连接、断开与重连。
- 将传输模型转换为应用内模型，并向上层暴露明确错误。

### Message Store

- 合并历史消息与实时消息。
- 负责排序、去重和内存/本地缓存边界。
- 对 UI 暴露可观察状态；不直接承担网络连接生命周期。

### Notification Service

- 请求并检查 macOS 通知权限。
- 根据消息和应用状态决定是否展示系统通知。
- 避免因重连或重复消息产生重复通知。

### SwiftUI Menu Bar UI

- 提供菜单栏入口、消息列表、连接状态和设置界面。
- 只通过明确的状态与服务接口协作，不直接拼接网络请求或读取 Token。

## 目标数据流

1. 用户配置服务器地址和 Client Token。
2. 客户端通过 REST API 加载初始应用与消息。
3. 客户端建立 WebSocket stream 接收后续消息。
4. Message Store 合并并去重消息，然后更新 SwiftUI。
5. Notification Service 对符合条件的新消息发出系统通知。

## 尚待决策

- 具体模块拆分粒度（单 target 内分目录，还是拆分多个 SwiftPM target）。
- 本地缓存技术、容量与淘汰策略。
- WebSocket 在网络切换、系统睡眠和唤醒后的恢复策略。
- 菜单栏应用是否同时提供常规窗口和 Dock 行为。
