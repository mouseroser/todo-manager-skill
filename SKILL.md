---
name: todo-manager
version: 1.0.0
description: OpenClaw 待办任务管理 skill - 自动检查、提醒和报告待办任务
author: mouseroser
homepage: https://github.com/mouseroser/todo-manager-skill
---

# Todo Manager Skill

OpenClaw 待办任务管理 skill，提供自动化的待办任务检查、提醒和报告功能。

---

## 🎯 功能

### 1. 每日自动检查
- 扫描 `~/.openclaw/todo/` 目录下的所有待办文件
- 统计各优先级任务数量（P0/P1/P2/P3）
- 提取未完成的 P0 和 P1 任务
- 生成简洁的待办摘要

### 2. 智能提醒
- P0 任务：强调提醒
- P1 任务：每天提醒
- P2 任务：每周提醒
- P3 任务：每月提醒

### 3. 自动报告
- 生成每日待办检查报告
- 推送到监控群
- 保存到 `memory/todo-check-YYYYMMDD.md`

---

## 📁 目录结构

```
~/.openclaw/todo/
└── todo-YYYY-MM-DD.md    # 待办任务文件
```

---

## 📝 待办文件格式

### 优先级标记

```markdown
## 优先级 P0（立即执行）
- [ ] 任务 1
- [x] 任务 2（已完成）

## 优先级 P1（本周执行）
- [ ] 任务 3

## 优先级 P2（需要时执行）
- [ ] 任务 4

## 优先级 P3（长期观察）
- [ ] 任务 5
```

---

## 🔧 使用方法

### 方法 1: 自动化（推荐）

**已配置 Cron 任务**：
- 时间：每天 07:00
- 自动扫描、统计、提醒

**无需手动操作**，每天早上 07:00 自动收到待办报告。

### 方法 2: 手动执行

```bash
# 运行每日检查
bash ~/.openclaw/skills/todo-manager/scripts/todo-daily-check.sh

# 查看报告
cat ~/.openclaw/workspace/memory/todo-check-$(date +%Y%m%d).md
```

---

## 📊 报告示例

```markdown
# Todo 每日检查报告

**检查时间**: 2026-03-12 07:00:00
**待办文件数**: 1

---

## 📊 任务统计

| 优先级 | 任务数 |
|--------|--------|
| P0（立即执行） | 2 |
| P1（本周执行） | 3 |
| P2（需要时执行） | 1 |
| P3（长期观察） | 0 |
| **总计** | **6** |
| **已完成** | **0** |
| **待完成** | **6** |

---

## 🎯 待办任务详情

### 📄 todo-2026-03-12.md

#### 🔴 P0（立即执行）

- [ ] 完成 Architecture Generator Phase 3 测试
- [ ] 记录今天的教训

#### 🟡 P1（本周执行）

- [ ] 编写测试文档
- [ ] 修正架构规范
- [ ] 优化性能

---

## 💡 建议

- ⚠️ 有 2 个 P0 任务需要立即执行
- 📅 有 3 个 P1 任务需要本周完成
```

---

## 🔄 Cron 任务配置

### 创建 Cron 任务

```bash
openclaw cron add \
  --name "todo-daily-check" \
  --schedule "0 7 * * *" \
  --agent main \
  --model minimax/MiniMax-M2.5 \
  --thinking low \
  --task "执行 Todo 每日检查任务：

1. 运行脚本：bash ~/.openclaw/skills/todo-manager/scripts/todo-daily-check.sh
2. 读取生成的报告
3. 推送摘要到监控群 (-5131273722)

要求：
- 统计各优先级任务数量
- 提取未完成的 P0 和 P1 任务
- 生成简洁的待办摘要
- 如果有 P0 任务，强调提醒
- 推送完成通知"
```

### 查看任务状态

```bash
openclaw cron list | grep todo
```

### 手动触发

```bash
openclaw cron trigger <job-id>
```

---

## 📚 相关文档

- `~/.openclaw/todo/` - 待办任务目录
- `DIRECTORY-CONVENTIONS.md` - 目录约定
- `memory/todo-check-*.md` - 每日检查报告

---

## 🎯 最佳实践

### 1. 创建待办任务
```bash
# 创建新的待办文件
cat > ~/.openclaw/todo/todo-$(date +%Y-%m-%d).md << 'EOF'
# 待办任务 - $(date +%Y-%m-%d)

## 优先级 P0（立即执行）
- [ ] 任务描述

## 优先级 P1（本周执行）
- [ ] 任务描述
EOF
```

### 2. 标记任务完成
```markdown
- [x] 任务描述（已完成）
```

### 3. 定期回顾
- 每天早上查看待办报告
- 每周回顾 P1 任务进度
- 每月回顾 P2/P3 任务

---

## 🔍 故障排查

### 问题 1: Cron 任务未执行
**检查**:
```bash
openclaw cron list | grep todo
openclaw cron runs <job-id>
```

### 问题 2: 报告未生成
**检查**:
```bash
bash ~/.openclaw/skills/todo-manager/scripts/todo-daily-check.sh
```

### 问题 3: 待办文件未识别
**检查**:
- 文件是否在 `~/.openclaw/todo/` 目录下
- 文件名是否为 `*.md` 格式
- 优先级标记是否正确

---

**创建时间**: 2026-03-12  
**维护者**: main (小光)  
**版本**: 1.0.0
