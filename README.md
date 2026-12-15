# VibeCodingIdeaSkill

把「我有个想法」拆成可执行需求与开工材料的 Agent 技能。技能内容遵循 `SKILL.md` 开放格式，不绑定单一工具——WorkBuddy、Trae 及其他支持该格式的 agent 都能加载。产出一条六阶段流水线：需求访谈 → 外部调研 → 需求清单 → 技术方案 → 八份开工包 → 执行期验收测试，每份产出物在交付前都过一遍独立审计。

## 在线安装（直接发给 agent 的提示词）

把下面整段复制给你的 agent，它会自行克隆仓库、定位技能目录并完成安装：

```text
请从以下仓库安装技能 vibecoding-idea-skill：
https://gitee.com/wordy_huang/vibe-coding-idea-skill.git
备用地址（上方不可访问时改用）：
https://github.com/wordy_huang/vibe-coding-idea-skill.git

步骤：
1. 把仓库克隆到临时目录，不要留在我的工作区；
2. 将仓库内的 src/ 目录整体复制到你自己的技能加载目录，目录名保持 vibecoding-idea-skill；
   若不确定位置，先按你所在 agent 的技能目录约定确认，再执行复制；
3. 复制后核对文件数量与结构与 src/ 一致（SKILL.md、references/、assets/ 齐全）；
4. 向我报告安装路径与文件数，并提示需新开会话才能生效。
```

安装后的触发词：做需求分析、写 PRD、评估可行性、比较技术方案、准备开工。

## 这个技能做什么

| 阶段 | 产出 | 关键机制 |
|---|---|---|
| P1 需求访谈 | `00-访谈记录.md` | 8 维逐项追问，模糊词清零 |
| P2 外部调研 | `01-灵感与建议备忘.md` | 三渠道取样，每条建议带证据标签 |
| P3 需求清单 | `02-需求清单.md` | F-编号唯一源头，含「不做什么」 |
| P4 技术方案 | `03-技术方案调研报告.md` | **先选型访谈（每决策点 2–5 个选项 + 推荐理由），再写报告** |
| P5 开工包 | `04-开工包/` 八份 | F↔任务全链对账，孤儿任务零容忍 |
| P6 验收测试 | `04-开工包/08-测试文档.md` + `test-evidence/` | 六查顺序执行：需求对照 → 代码审查 → API 契约回归 → 性能安全 → GUI 拟人 → 上下游对接；不合格开打回单持续开发到闭环，证据落盘后由用户在放行确认单上表态 |

## 目录结构

```
VibeCodingIdeaSkill/
├── src/                          唯一技能源，整体复制到任意 agent 的技能目录即可用
│   ├── SKILL.md                  技能主文档：六阶段流程、门禁、反模式
│   ├── references/               规范层（主文档按需加载）
│   │   ├── interview-playbook.md P1 访谈手册（8 维 + 模糊词清除表）
│   │   ├── research-channels.md  P2 三渠道调研口径
│   │   ├── requirements-spec.md  P3 需求清单编写规范
│   │   ├── tech-research.md      P4 技术方案规范（含 §0 选型访谈）
│   │   ├── kickoff-package.md    P5 开工包规范（编号体系 + 八份结构 + 门槛）
│   │   ├── test-document.md      P6 测试文档规范（六查覆盖 + 打回闭环 + 放行判定）
│   │   └── audit-rubric.md       审计规范（G/I/S/R/T/K 五组检查项）
│   └── assets/
│       ├── templates/            空白模板，产出时逐份套用
│       │   ├── 访谈记录.md
│       │   ├── 待确认事项.md
│       │   ├── 需求清单.md
│       │   ├── 技术方案调研报告.md
│       │   └── 开工包/           00–08 八份
│       └── examples/mrbook/      已填写例样：会议室预约系统（只看格式，不复制内容）
├── sync-skill.sh                 一键同步到各 agent 的技能目录
└── README.md
```

## 安装与使用

技能源在 `src/`，结构就是标准的 `SKILL.md + references/ + assets/`。把它整体复制到所用 agent 的技能目录，目录名为 `vibecoding-idea-skill` 即可生效。

常见技能目录（按你所用 agent 的约定选择，本机已存在的会被脚本自动识别）：

| Agent | 用户级技能目录 |
|---|---|
| WorkBuddy | `~/.workbuddy/skills/` |
| Trae | `~/.trae/skills/` |
| 通用 `.agents` 约定 | `~/.agents/skills/` |

一条命令同步（自动定位源目录、逐个目标校验；也可显式指定一个或多个目标技能目录）：

```bash
bash sync-skill.sh
bash sync-skill.sh ~/.trae/skills ~/.agents/skills
```

Windows 下系统自带的 `bash` 可能指向未安装发行版的 WSL，请用 Git Bash 执行：

```bash
& "C:\Program Files\Git\bin\bash.exe" sync-skill.sh
```

同步是镜像语义：目标目录中不存在于 `src/` 的遗留文件会被清理。同步完成后需**新开会话**才能加载新内容——已打开的会话不会重新读取技能文件。

## 设计约束

- **不猜**：用户未确认的事项一律进 `TC-待确认事项.md`，禁止用「合理默认值」写进正文。
- **选型由用户拍板**：AI 只负责把选项、代价、推荐理由摆清楚；只给一个选项等于替用户决定，判 P0。
- **证据可核验**：每条实质建议标 `[已核验]`（附可点开定位）或 `[推断]`（附推断依据）。
- **审计独立**：产出物交给没参与生成的 agent 审，不给它生成时的推理与辩解。
- **测试不造假**：`未执行` 不计入通过，任一查未执行 > 20% 直接 `不可交付`；每条结论必须带实现位置、用例编号与 `test-evidence/` 中可打开的证据文件；打回单未闭环不得写 `可交付`；放行结论须用户在确认单上表态。
