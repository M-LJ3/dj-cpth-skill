# dj-cpth-skill

DJ-CPTH 计算机组成原理实验系统的 AI 助手技能，同时适配 **Claude Code** 与 **Codex**。

内容来自《DJ-CPTH超强型计算机组成原理课程实习指导书》（上海第二工业大学，2008 年 9 月），已结构化为一个 skill：8 位模型机结构与 24 位控制信号、缺省指令集与微指令编码、寄存器/运算器/存储器/中断等模块实验、微程序综合实验、组合逻辑控制器（ABEL/CPLD）、自定义指令与微指令系统、8255/8253 扩展、实验仪键盘与 CPTH 集成开发环境、16 位 FPGA 扩展实验（CPT16）。

装上之后，AI 可以按这本手册帮你做实验：解释实验步骤、写汇编与微程序、查指令编码与微指令值、排错、设计新指令系统。

## 仓库结构

```
dj-cpth-skill/
├── README.md
├── LICENSE
├── install.sh            # 一键安装到 Claude Code 和 Codex
└── dj-cpth/              # skill 本体（Agent Skills 开放格式）
    ├── SKILL.md          # skill 入口：前置说明 + 路由 + 规则
    └── references/       # 按需加载的参考资料
        ├── model-machine.md
        ├── instruction-set.md
        ├── microinstruction.md
        ├── module-experiments.md
        ├── integrated-experiments.md
        ├── combinational-logic.md
        ├── design-your-own.md
        ├── keyboard-ide-fpga.md
        ├── wiring-tables.md
        ├── operating-guide.md
        └── appendix-chips.md
```

## 安装

### 一键安装（推荐）

```bash
git clone https://github.com/M-LJ3/dj-cpth-skill.git
cd dj-cpth-skill
bash install.sh
```

安装到三个位置（哪个工具读哪个）：

| 位置 | 工具 |
| --- | --- |
| `~/.claude/skills/dj-cpth` | Claude Code（个人） |
| `~/.agents/skills/dj-cpth` | Codex（个人，当前标准位置） |
| `~/.codex/skills/dj-cpth` | Codex（旧位置，仍可读） |

### 用 skills CLI 安装

```bash
npx skills add M-LJ3/dj-cpth-skill
```

### 手动安装（只装一个工具）

```bash
# Claude Code：放到个人 skills 目录，或项目里的 .claude/skills/
cp -r dj-cpth ~/.claude/skills/dj-cpth

# Codex：放到个人 skills 目录，或项目里的 .agents/skills/
cp -r dj-cpth ~/.agents/skills/dj-cpth
```

## 使用

- Claude Code 里输入 `/dj-cpth`，或直接问 DJ-CPTH 相关问题（比如“用 DJ-CPTH 写一个 R1 和 R2 相加的程序”）。
- Codex 里输入 `$dj-cpth`，或直接提问。

## 兼容性说明

本 skill 用的是开放的 [Agent Skills](https://agentskills.io) 格式：一个文件夹 + `SKILL.md`（frontmatter 里有 `name` 和 `description`）。Claude Code 与 Codex 都原生支持这种格式，区别只在 skill 的存放目录不同：

- Claude Code 读取 `~/.claude/skills/`（个人）与项目里的 `.claude/skills/`。
- Codex 读取 `~/.agents/skills/`（个人）与项目里的 `.agents/skills/`，旧的 `~/.codex/skills/` 与 `.codex/skills/` 仍可读（已标记为废弃）；Codex 不读取 `.claude/skills/`。

所以同一个 skill 文件夹复制到两边就能同时用，不需要改内容。

## 来源与局限

- 内容依据 2008 年版 DJ-CPTH 指导书整理，指令编码与微指令值已用手册第 5 章真值表与第 4 章跟踪实例交叉验证；个别以图片形式印在手册里的内容（接线表、部分插图、微指令位序表、.ASM 源文件）没有文字版，skill 里不编造，遇到时会明确告诉你去查实体手册或随机光盘。
- 手册面向 Win98/2000/XP 时代的 CPTH 软件（RS-232/USB），如果你的软件版本界面不同，以实际界面为准。
- 本仓库只含整理后的 skill 文本，不含 DJ-CPTH 软件、.mic 文件与 .ASM 源文件（这些在实验仪随机光盘上）。

## License

MIT
