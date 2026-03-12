#!/bin/bash
# Todo 每日检查脚本
# 检查待办任务并生成提醒

set -e

TODO_DIR="$HOME/.openclaw/todo"
REPORT_FILE="$HOME/.openclaw/workspace/memory/todo-check-$(date +%Y%m%d).md"

echo "📋 Todo 每日检查 - $(date '+%Y-%m-%d %H:%M:%S')"
echo ""

# Step 1: 检查 todo 目录
echo "Step 1: 检查 todo 目录..."
if [ ! -d "$TODO_DIR" ]; then
    echo "⚠️ Todo 目录不存在：$TODO_DIR"
    exit 0
fi

TODO_FILES=$(find "$TODO_DIR" -name "*.md" -type f 2>/dev/null | wc -l)
echo "✅ 找到 $TODO_FILES 个待办文件"
echo ""

if [ "$TODO_FILES" -eq 0 ]; then
    echo "ℹ️ 没有待办任务"
    exit 0
fi

# Step 2: 分析待办任务
echo "Step 2: 分析待办任务..."

cat > "$REPORT_FILE" <<EOF
# Todo 每日检查报告

**检查时间**: $(date '+%Y-%m-%d %H:%M:%S')
**待办文件数**: $TODO_FILES

---

## 📊 任务统计

EOF

# 统计各优先级任务
P0_COUNT=0
P1_COUNT=0
P2_COUNT=0
P3_COUNT=0
TOTAL_TASKS=0
COMPLETED_TASKS=0

find "$TODO_DIR" -name "*.md" -type f 2>/dev/null | while read file; do
    # 统计 P0 任务
    P0=$(grep -c "优先级 P0" "$file" 2>/dev/null || echo "0")
    P0_COUNT=$((P0_COUNT + P0))
    
    # 统计 P1 任务
    P1=$(grep -c "优先级 P1" "$file" 2>/dev/null || echo "0")
    P1_COUNT=$((P1_COUNT + P1))
    
    # 统计 P2 任务
    P2=$(grep -c "优先级 P2" "$file" 2>/dev/null || echo "0")
    P2_COUNT=$((P2_COUNT + P2))
    
    # 统计 P3 任务
    P3=$(grep -c "优先级 P3" "$file" 2>/dev/null || echo "0")
    P3_COUNT=$((P3_COUNT + P3))
    
    # 统计总任务数
    TASKS=$(grep -c "^- \[" "$file" 2>/dev/null || echo "0")
    TOTAL_TASKS=$((TOTAL_TASKS + TASKS))
    
    # 统计已完成任务
    COMPLETED=$(grep -c "^- \[x\]" "$file" 2>/dev/null || echo "0")
    COMPLETED_TASKS=$((COMPLETED_TASKS + COMPLETED))
done

PENDING_TASKS=$((TOTAL_TASKS - COMPLETED_TASKS))

cat >> "$REPORT_FILE" <<EOF
| 优先级 | 任务数 |
|--------|--------|
| P0（立即执行） | $P0_COUNT |
| P1（本周执行） | $P1_COUNT |
| P2（需要时执行） | $P2_COUNT |
| P3（长期观察） | $P3_COUNT |
| **总计** | **$TOTAL_TASKS** |
| **已完成** | **$COMPLETED_TASKS** |
| **待完成** | **$PENDING_TASKS** |

---

## 🎯 待办任务详情

EOF

# Step 3: 提取未完成的任务
echo "Step 3: 提取未完成的任务..."

find "$TODO_DIR" -name "*.md" -type f 2>/dev/null | while read file; do
    FILENAME=$(basename "$file")
    
    cat >> "$REPORT_FILE" <<EOF

### 📄 $FILENAME

EOF
    
    # 提取 P0 任务
    if grep -q "优先级 P0" "$file" 2>/dev/null; then
        cat >> "$REPORT_FILE" <<EOF
#### 🔴 P0（立即执行）

EOF
        grep -A 20 "优先级 P0" "$file" | grep "^- \[ \]" >> "$REPORT_FILE" 2>/dev/null || echo "（无待办任务）" >> "$REPORT_FILE"
    fi
    
    # 提取 P1 任务
    if grep -q "优先级 P1" "$file" 2>/dev/null; then
        cat >> "$REPORT_FILE" <<EOF

#### 🟡 P1（本周执行）

EOF
        grep -A 20 "优先级 P1" "$file" | grep "^- \[ \]" >> "$REPORT_FILE" 2>/dev/null || echo "（无待办任务）" >> "$REPORT_FILE"
    fi
done

cat >> "$REPORT_FILE" <<EOF

---

## 💡 建议

EOF

# Step 4: 生成建议
if [ "$P0_COUNT" -gt 0 ]; then
    cat >> "$REPORT_FILE" <<EOF
- ⚠️ 有 $P0_COUNT 个 P0 任务需要立即执行
EOF
fi

if [ "$P1_COUNT" -gt 0 ]; then
    cat >> "$REPORT_FILE" <<EOF
- 📅 有 $P1_COUNT 个 P1 任务需要本周完成
EOF
fi

if [ "$PENDING_TASKS" -eq 0 ]; then
    cat >> "$REPORT_FILE" <<EOF
- ✅ 所有任务已完成！
EOF
fi

cat >> "$REPORT_FILE" <<EOF

---

**报告路径**: $REPORT_FILE
EOF

echo "✅ 报告已生成：$REPORT_FILE"
echo ""

# Step 5: 生成摘要
echo "📊 Todo 检查摘要："
echo "  - 待办文件数: $TODO_FILES"
echo "  - 总任务数: $TOTAL_TASKS"
echo "  - 已完成: $COMPLETED_TASKS"
echo "  - 待完成: $PENDING_TASKS"
echo "  - P0 任务: $P0_COUNT"
echo "  - P1 任务: $P1_COUNT"
echo ""

if [ "$P0_COUNT" -gt 0 ]; then
    echo "⚠️ 有 $P0_COUNT 个 P0 任务需要立即执行！"
elif [ "$P1_COUNT" -gt 0 ]; then
    echo "📅 有 $P1_COUNT 个 P1 任务需要本周完成"
elif [ "$PENDING_TASKS" -eq 0 ]; then
    echo "✅ 所有任务已完成！"
else
    echo "ℹ️ 有 $PENDING_TASKS 个待办任务"
fi
