<img align="right" src="assets/moonlib.svg" width="88" height="88" alt="MoonLib" />

# MoonLib - MoonSuite 共享基础库

[English](README.md)

> **共享基础库 · 可用契约层。** 职责边界、能力状态、验收命令与发布门禁见 [产品契约](docs/PRODUCT_CONTRACT.md)。

公开包的归属划分与无常驻守护进程、无界面的设计约束记录在 [职责与可测性说明](docs/RESPONSIBILITY_AND_TESTABILITY.md)，更多文档入口见 [文档目录](docs/README.md)。

MoonLib 服务于 MoonGate、MoonClaw、MoonDesk、MoonTown、MoonBook 等多个 MoonSuite 产品，沉淀跨产品复用的底层工具与版本化数据契约。整个模块保持确定性、低依赖、无产品策略，使上层组件可以直接复用基础能力，不必引入运行时、后台守护进程、面板界面或统计系统。

## 职责边界

MoonLib 负责的内容如下：

- 跨产品共用的文件系统与路径原语
- 进程启动、操作系统、随机数、时钟、UUID、errno 与 C FFI 辅助函数
- `@moonsuite` 下的套件目录布局契约
- 轻量可移植的序列化数据契约，例如会话日志、能力声明、跨产品流水线与包清单校验结构

MoonLib 明确排除状态上报、健康判定、用量统计、守护进程托管、界面交互、业务工作流与迁移策略。MoonGate 可以在真实工作区里校验 MoonLib 定义的契约，而构造套件路径本身无需依赖 MoonGate。

## 包结构与核心能力

| 包名 | 职责说明 | 来源与定位 |
| --- | --- | --- |
| `fsx` | 文件系统操作，显式区分只读与变更行为 | 抽离自 MoonGate、MoonClaw、MoonDesk、MoonBook |
| `pathx` | 跨平台路径拼接、归一化与边界约束 | 抽离自 MoonGate、MoonClaw、MoonDesk、MoonBook |
| `spawn` | 子进程启动与参数传递 | 抽离自 MoonGate、MoonClaw |
| `uuid` | UUID 生成与格式化 | 抽离自 MoonGate、MoonClaw |
| `errno` | 系统错误码常量 | 抽离自 MoonGate、MoonClaw |
| `os` | 操作系统环境查询辅助 | 抽离自 MoonGate、MoonClaw |
| `rand` | 随机字节生成 | 抽离自 MoonGate、MoonClaw |
| `clock` | 时钟与时间戳辅助 | 抽离自 MoonGate、MoonClaw |
| `c` | C FFI 底层绑定辅助 | 抽离自 MoonGate、MoonClaw |
| `moonsuite` | MoonSuite 套件根目录、Book 与产品主目录路径契约 | 抽离自 MoonDesk 迁移方案 |
| `conversation` | 会话日志、可恢复订阅、审批、取消与结算 DTO | 抽离自 MoonDesk 与 MoonCode 整理 |
| `capability` | 能力标识、声明、证据、合规与执行词汇表 | 跨产品能力共享层 |
| `pipeline` | 跨产品运行记录、证据、消息、机器人设计与具身交接契约 | MoonSuite 流水线契约 |
| `pack` | 包清单校验与无副作用的安装、注册表、宿主规划（实验性） | 跨产品包支持层 |
| `i18n` | 区域标识与词条目录原语 | 跨产品国际化基础层 |

## 架构约束与设计约定

各包应保持短小克制，只暴露带类型的辅助函数或数据结构，不引入后台任务。当某个函数需要产品级配置时，由调用方显式传参，禁止在 MoonLib 内部自行读取产品配置文件。

`@moonsuite` 是下列路径规则的唯一标准定义处：

- 套件根目录发现规则
- `books/<book-id>` 路径拼接
- `.moonsuite/products/<product-id>` 产品主目录路径
- `.tmp/products/<product-id>` 临时目录路径
- 归属 Book 下的已验收输出路径
- 多个产品共用的产品注册表记录结构

某条路径规则或注册表结构一旦被两个以上独立消费方需要，应先沉淀到 MoonLib，再让产品侧辅助函数退化为薄适配层。

`@pipeline` 负责跨产品交换的版本化 JSON 契约标识、必填字段、质量维度与兼容规则。消费方在反序列化时忽略未知字段，同时拒绝缺失的必填字段，从而在契约演进时防止静默接受残缺数据。该包还包含确定性的合规契约与校验器：各产品传入各自的边界注册表，MoonLib 校验结构完整性、权限归属、操作责任、契约归属、验收标准归属、反向路径证据、验收评审、声明上限与工作区本地产物引用，自身不接管产品策略。

`@conversation` 负责运行时与客户端共用的会话边界，涵盖全序日志记录、断点续订规则与 `moonsuite-conversation-control.v1` 控制协议。控制契约定义了审批与取消词汇、稳定标识符、顺序要求与恢复语义，但不判断工具风险等级，不执行控制动作，也不渲染界面。

### 具身工作区契约

`@pipeline` 收录了面向具身工作区交接的无策略可移植类型：

- `DisclosureLevel`：切换用户、运维、开发三种视图层次，不改变权威状态与权限。
- `BrowserSessionScope`：将可见浏览器会话绑定到 Book 版本、代码版本、运行记录、权限信封、来源网络策略、受限上传下载目录、存储生命周期与带过期时间的能力摘要。
- `BrowserActionReceipt`：将观测到的浏览器操作归因至人工、智能体或回放来源，保留影响级别、脱敏参数、预期与实际结果、权限裁决、状态摘要与证据。
- `SpatialArtifactManifest`：描述数字空间表达的用途、血缘、坐标约定、后端、生成过程、假设条件、校验结果、消费方与声明上限。
- `RepresentationTransform`：记录不可变的父子哈希、工具与参数、带类型的血缘关系、已声明损耗、权限与校验结果。血缘关系区分建模、风格化、优化、碰撞物理派生、制造准备、校验、驳回、替代、摆放与仿真。

上述类型均不包含产品策略。MoonGate 裁决哪些产品有权执行操作，MoonDesk 决定界面呈现方式，MoonClaw 运行获准的浏览器与建模工具，MoonMold 掌管空间创作语义，MoonRobo 与 MoonMoon 各自判断工程表达或仿真表达是否满足输入要求。

便携校验规则会拒绝将风格化模型当作工程输入，也会拒绝并非派生自工程模型的制造候选件。制造候选件只是数字产物，本身无权直接驱动打印机或其他实体设备。仿真表达同样仅作输入模型使用，只有仿真器实际运行产出才能作为仿真结论证据。

## 快速上手

在 `moon.mod` 中声明依赖：

```toml
import {
  "vectie/moonlib@0.1.24",
}
```

在 MoonBit 代码中按包引入：

```moonbit
let path = @pathx.join(home, ".moonsuite")
let exists = @fsx.exists(path)
let product_home = @moonsuite.product_dir(home, "moonclaw")
```

## 验证与测试

由于多个 MoonSuite 产品直接依赖这些契约，发布前请运行完整检查与测试：

```sh
moon check
moon test
moon info
moon fmt
```

跨目标发布校验可运行：

```sh
moon check --target all
moon test --target all
```

修改 `@moonsuite` 时，需覆盖套件根目录、选中的 `books/<book-id>` 目录、产品主目录、临时目录、已验收输出路径以及占位 Book ID 等测试场景。公开路径契约变动后，发布前应在 MoonDesk 或 MoonGate 中跑一次消费方冒烟测试。

修改 `@conversation` 时，需验证未知字段容错、缺失必填字段报错、稳定归属标识、全序排列、重连游标、审批状态迁移与取消结算，并在发布公开契约修订前至少在一个运行时消费方和一个界面消费方中联合验证。

各包生成的 `pkg.generated.mbti` 文件是公开 API 的唯一依据，严禁手动编辑。每次改动公共契约后，务必检查 `moon info` 产出的接口差异。Native 测试与构建相关的已知坑点记录在 [HANDOFF.md](HANDOFF.md)。

## 维护注意事项

- 严禁从 MoonLib 反向依赖 MoonDesk、MoonGate、MoonClaw、MoonTown 或 MoonBook。
- 除明确承担发现职责的函数外，优先使用显式字符串与记录处理函数，避免隐式探测文件系统。
- 涉及 `@moonsuite` 的改动即便只移动 MoonLib 内部文件，也属于跨产品变更。
- 某个产品局部 DTO 必须获得至少两个独立消费方共同需求后，才可提升至 MoonLib。

## 演进方向

- 持续收拢各产品中重复的 MoonSuite 路径辅助代码至 `@moonsuite`。
- 待所有消费方就注册表模式达成一致后，补齐强类型的产品注册表辅助函数。
- 保持 `@conversation` 足够精简，便于 MoonCode、MoonChat 与 MoonDesk 在无界面依赖的前提下共用。
- 为跨目标支持完善 CI，并为共享 DTO 变更维护版本化兼容说明。

## 发布

确认所有消费方可见的 `.mbti` 差异均符合预期后执行发布：

```sh
moon publish
```
