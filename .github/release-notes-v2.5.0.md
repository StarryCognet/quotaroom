# QuotaRoom v2.5.0 — 一个面板，四家额度

这次把 QuotaRoom 从「OpenCode Go 专用面板」扩展成多厂商额度面板：OpenKodo 和 Command Code 可以用 API Key 直接读取实时额度窗口，OpenDesign 的套餐档位也能在添加账户时直接看到。OpenCode 的 Cookie 登录方式保持不变。

## 多厂商额度

- **OpenKodo**：用 `ok_live_...` API Key 读取 `5 小时 / 7 天 / 本月` 三个窗口，百分比和重置时间来自官方插件同款接口。新增账户时可直接看到 Lite / Go / Pro / Max 的额度摘要。
- **Command Code**：用 Studio → API keys 创建的 Key 读取月度额度（美元）与 5 小时 / 每周窗口。Key 被拒绝时会明确提示该用 Studio 创建的 Key。
- **OpenDesign Go**：暂未公开额度查询接口，添加账户面板会展示 Go / Plus / Pro / Max 的套餐额度，但不创建账户、不伪造数据。
- **OpenCode Go**：原有 Cookie + `console/api` 路径完全保留，已登录账户不受影响。

## 数据与同步

- 数据库升级到 v4，`accounts` 新增 `provider` 列，旧数据库启动时自动迁移，默认归为 `opencode`。
- 同一凭证在不同厂商下互不冲突：账户去重按「厂商 + 凭证 + 工作区」判断。
- 用量历史同步只对 OpenCode 生效；API Key 厂商只拉额度窗口，不会触发无意义的翻页同步。
- 账户列表给非 OpenCode 账户加厂商徽标和「API Key」标注，多账户一眼可分。

## 登录

- 登录页新增「添加其他厂商（API Key）」入口，选择厂商后粘贴 Key 即可，无需打开浏览器。
- 凭证仍只保存在本机安全存储，额度请求为只读，不会创建密钥或产生费用。

## 已知限制

- Command Code 的额度接口来自官方 CLI 使用的内部端点，尚未用真实 Key 做端到端验证；如遇 401，请确认 Key 来自 Studio → API keys。
- OpenDesign 只有 Cloud 控制台可以查看实时额度，桌面端暂不读取。
