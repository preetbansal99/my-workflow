# Skill Creator

一个强大的工具包，用于在 OpenClaw 环境中创建、测试、优化和管理技能。

## 快速开始

```bash
# 创建新技能
cd /path/to/your-workspace
skill-creator

# 运行技能评估
python -m scripts.run_eval \
  --eval-set evals/evals_example.json \
  --skill-path /path/to/skill-creator \
  --agent-id your-agent

# 改进技能描述
python -m scripts.improve_description \
  --eval-results results.json \
  --skill-path /path/to/skill-creator \
  --agent-id your-agent

# 生成 HTML 报告
python -m scripts.generate_report <workspace>
```

## 概述

**Skill Creator** 帮助你：

- **创建技能** - 从零开始或编辑现有技能
- **测试技能触发** - 使用综合评估框架
- **优化描述** - 使用基于程序的 agent 改进功能
- **基准测试** - 使用方差分析和对比
- **生成报告** - 使用 HTML 查看器进行定性分析
- **打包技能** - 用于分发

## 核心功能

### OpenClaw 环境适配

所有评估和优化工具现在完全适配 OpenClaw 环境：

- **`run_eval.py`** - 使用 `openclaw agent --json` 运行测试查询
- **`improve_description.py`** - 使用 OpenClaw agent 分析失败案例并建议改进
- **`generate_report.py`** - 通用 HTML 报告生成器
- **Session 文件解析** - 通过 JSONL Session 文件检测技能调用
- **无平台依赖** - 直接与 OpenClaw CLI 协同工作

### 完整工具集

| 工具 | 用途 |
|-------|------|
| `run_eval.py` | 测试技能触发准确率 |
| `improve_description.py` | 通过程序化 agent 优化技能描述 |
| `generate_report.py` | 从评估结果生成 HTML 报告 |
| `package_skill.py` | 打包技能用于分发 |
| `quick_validate.py` | 打包前快速验证 |
| `test_skill.sh` | 单次查询测试 |
| `batch_test_skill.sh` | 从 JSON 文件批量测试 |

### 文档资源

| 资源 | 描述 |
|------|------|
| `SKILL.md` | 主要技能文档 |
| `tool-library.md` | 工具使用指南 |
| `schemas.md` | 评估 JSON 架构定义 |
| `TESTING.md` | 全面测试指南 |

## 工作流程

1. **捕获意图** - 用户想要完成什么？
2. **编写 SKILL.md** - 创建技能结构
3. **创建测试用例** - 在 `evals/evals_example.json` 中定义评估
4. **运行测试** - 使用 `run_eval.py` 评估
5. **审查结果** - 使用 `generate_review.py` 或手动分析
6. **改进** - 如果触发率低，使用 `improve_description.py`
7. **打包** - 使用 `package_skill.py` 创建可分发包

## 工具使用指南

### 评估工具

- [run_eval.py](references/tool-library.md#run_evalpy) - 运行技能触发评估
  - `--eval-set`: 评估 JSON 文件路径
  - `--skill-path`: 技能目录路径
  - `--agent-id`: OpenClaw agent ID（默认：suchi）
  - `--runs-per-query`: 每个查询运行次数（默认：1）
  - `--timeout`: 每个查询超时时间秒（默认：60）

- [improve_description.py](references/tool-library.md#improve_descriptionpy) - 改进技能描述
  - `--eval-results`: 评估结果 JSON 文件路径
  - `--agent-id`: OpenClaw agent ID（默认：suchi）
  - `--log-dir`: 保存迭代日志的目录

### 测试脚本

- [test_skill.sh](scripts/test_skill.sh) - 单次查询测试
- [batch_test_skill.sh](scripts/batch_test_skill.sh) - 从 JSON 文件批量测试

## 贡献

见 [CONTRIBUTING.md](CONTRIBUTING.md) 了解贡献指南。

## 许可证

见 [LICENSE.txt](LICENSE.txt) 了解许可信息。

## 相关资源

- [Prompt 优化框架](prompt-optimization-framework.md) - 高级 prompt 工程技术
- [工具库](references/tool-library.md) - 完整工具参考指南
- [模式定义](references/schemas.md) - 评估 JSON 架构定义
