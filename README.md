# VibeCodingIdeaSkill

把「我有个想法」拆成可执行需求与开工材料的 WorkBuddy 技能。产出一条五阶段流水线：需求访谈 → 外部调研 → 需求清单 → 技术方案 → 七份开工包，每份产出物在交付前都过一遍独立审计。

## 这个技能做什么

| 阶段 | 产出 | 关键机制 |
|---|---|---|
| P1 需求访谈 | `00-访谈记录.md` | 8 维逐项追问，模糊词清零 |
| P2 外部调研 | `01-灵感与建议备忘.md` | 三渠道取样，每条建议带证据标签 |
| P3 需求清单 | `02-需求清单.md` | F-编号唯一源头，含「不做什么」 |
| P4 技术方案 | `03-技术方案调研报告.md` | **先选型访谈（每决策点 2–5 个选项 + 推荐理由），再写报告** |
| P5 开工包 | `04-开工包/` 七份 | F↔任务全链对账，孤儿任务零容忍 |

## 目录结构

```
vibecoding-idea-skill/            ← 工作区路径：.workbuddy/skills/vibecoding-idea-skill/
├── SKILL.md                      技能主文档：五阶段流程、门禁、反模式
├── references/                   规范层（主文档按需加载）
│   ├── interview-playbook.md     P1 访谈手册（8 维 + 模糊词清除表）
│   ├── research-channels.md      P2 三渠道调研口径
│   ├── requirements-spec.md      P3 需求清单编写规范
│   ├── tech-research.md          P4 技术方案规范（含 §0 选型访谈）
│   ├── kickoff-package.md        P5 开工包规范（编号体系 + 七份结构 + 门槛）
│   └── audit-rubric.md           审计规范（G/I/S/R/T/K 五组检查项）
└── assets/
    ├── templates/                空白模板，产出时逐份套用
    │   ├── 访谈记录.md
    │   ├── 待确认事项.md
    │   ├── 需求清单.md
    │   ├── 技术方案调研报告.md
    │   └── 开工包/               00–07 七份
    └── examples/mrbook/          已填写例样：会议室预约系统（只看格式，不复制内容）
```

## 安装与使用

本技能已安装在 WorkBuddy 用户级目录（`~/.workbuddy/skills/vibecoding-idea-skill`），新建会话即可触发。触发词：做需求分析、写 PRD、评估可行性、比较技术方案、准备开工。

工作区内的这份是**编辑主副本**，改动后需手动同步到用户级目录：

```bash
cd "E:/framework/VibeCodingIdeaSkill/.workbuddy/skills/vibecoding-idea-skill" && \
cp -rp . "C:/Users/Administrator/.workbuddy/skills/vibecoding-idea-skill/" && \
diff -rq . "C:/Users/Administrator/.workbuddy/skills/vibecoding-idea-skill" && echo OK
```

## 设计约束

- **不猜**：用户未确认的事项一律进 `TC-待确认事项.md`，禁止用「合理默认值」写进正文。
- **选型由用户拍板**：AI 只负责把选项、代价、推荐理由摆清楚；只给一个选项等于替用户决定，判 P0。
- **证据可核验**：每条实质建议标 `[已核验]`（附可点开定位）或 `[推断]`（附推断依据）。
- **审计独立**：产出物交给没参与生成的 agent 审，不给它生成时的推理与辩解。
