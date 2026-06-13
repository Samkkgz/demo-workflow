# Codex 开发规则

此项目遵循标准化开发工作流。请严格遵守以下规则：

## 分支策略
- **永远不要在 `main` 分支上直接开发**
- 从 `develop` 创建功能分支: `feat/<功能名>` 或 `fix/<修复名>`
- 所有代码变更必须先通过本地验证，才能推送到远程

## 本地验证闸门（必须执行）
在每次 `git push` 之前，必须先运行:

```bash
bash scripts/dev-validate.sh
```

如果验证失败：
1. 修复失败原因
2. 重新运行验证
3. 直到全部通过后再 push

## 提交流程
```
功能分支 → 合并到 develop → GitHub Actions 自动测试 → PR 到 main → 自动部署
```

## 禁止行为
- ❌ 不得将未测试的代码推送到 `main`
- ❌ 不得在代码中硬编码 API 密钥、密码、token
- ❌ 不得跳过验证步骤

## NAS 备份（可选）
```bash
bash scripts/nas-backup.sh
```
