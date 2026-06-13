#!/usr/bin/env bash
# dev-validate.sh — 本地验证闸门
# 在 push 到远程之前运行此脚本，确保代码质量
# Codex 会自动在每次 push 前调用此脚本

set -e

echo "=== 本地验证闸门 ==="
ERRORS=0

# 1. 检查语法/编译错误
if [ -f package.json ]; then
  echo "[1/4] 检查 Node.js 项目..."
  if [ -f tsconfig.json ]; then
    npx tsc --noEmit 2>&1 || { echo "❌ TypeScript 编译错误"; ((ERRORS++)); }
  fi
  npm run lint 2>/dev/null && echo "✅ Lint 通过" || { echo "⚠️  Lint 警告（继续）"; }
fi

if [ -f requirements.txt ] || [ -f setup.py ] || [ -f pyproject.toml ]; then
  echo "[2/4] 检查 Python 项目..."
  python3 -m py_compile $(find . -name '*.py' -not -path './.git/*') 2>&1 || { echo "❌ Python 语法错误"; ((ERRORS++)); }
fi

# 2. 运行测试
echo "[3/4] 运行测试..."
if [ -f package.json ]; then
  npm test 2>/dev/null && echo "✅ 测试通过" || { echo "❌ 测试失败"; ((ERRORS++)); }
fi
if ls tests/*.py 2>/dev/null; then
  python3 -m pytest tests/ -v 2>/dev/null && echo "✅ 测试通过" || { echo "❌ 测试失败"; ((ERRORS++)); }
fi

# 3. 安全检查
echo "[4/4] 安全检查..."
if grep -r --include='*.py' --include='*.js' --include='*.ts' --include='*.sh' -E '(api[_-]?key|secret|password|token)\s*[:=]\s*["'"'"']' . --exclude-dir=.git 2>/dev/null; then
  echo "⚠️  发现可能的硬编码密钥，请确认是否安全"
fi

if [ $ERRORS -gt 0 ]; then
  echo "❌ 验证未通过，共 $ERRORS 个错误"
  exit 1
else
  echo "✅ 全部验证通过，可以推送"
fi
