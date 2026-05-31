# GitHub 工程化总结

本文档总结了 my-ocr 项目的完整工程化配置。

## 📁 项目结构

```
my-ocr/
├── .github/                    # GitHub 配置
│   ├── workflows/              # CI/CD 工作流
│   │   ├── ci.yml             # 持续集成（每次推送/PR）
│   │   ├── release.yml        # 自动发布（打 Tag 时）
│   │   ├── build-matrix.yml   # 多架构构建（ARM64 + x86_64）
│   │   └── code-quality.yml   # 代码质量检查
│   └── release.yml            # Release 配置
├── Sources/
│   └── my-ocr/
│       └── my_ocr.swift       # 主程序源码
├── Tests/
│   └── my-ocrTests/
│       └── my_ocrTests.swift  # 单元测试
├── Package.swift               # Swift 包管理配置
├── build-release.sh           # 本地打包脚本
├── mcp-server.js              # MCP 服务器
├── examples.py                # Python 集成示例
├── SKILL.md                   # LLM Skill 定义
├── LLM_INTEGRATION.md         # LLM 集成指南
├── RELEASE_NOTES.md           # 发布说明模板
├── README.md                  # 项目说明
├── LICENSE                    # MIT 许可证
├── package.json               # Node.js 依赖（MCP）
└── .gitignore                 # Git 忽略配置
```

## 🔄 CI/CD 工作流

### 1. CI (ci.yml) - 持续集成

**触发条件**: 每次 push 或 PR 到 main/master 分支

**执行步骤**:
1. ✅ 检查 Swift 版本
2. ✅ 编译项目（Debug 模式）
3. ✅ 运行单元测试
4. ✅ 编译 Release 版本
5. ✅ 验证可执行文件

**目的**: 确保代码变更不会破坏构建

### 2. Build Matrix (build-matrix.yml) - 多架构构建

**触发条件**: 源代码变更或 PR

**构建矩阵**:
- macOS 14 (Apple Silicon / ARM64)
- macOS 13 (Intel / x86_64)

**输出**:
- 两个架构的可执行文件
- 作为 Artifact 上传，保留 7 天

**目的**: 确保在所有支持的架构上都能正常构建

### 3. Release (release.yml) - 自动发布

**触发条件**:
- 创建 Git Tag (如 v1.2.0)
- 手动触发 (workflow_dispatch)

**执行流程**:
1. ✅ 确定版本号（从 Tag 或输入）
2. ✅ 编译 Release 版本
3. ✅ 运行测试
4. ✅ 执行打包脚本 (build-release.sh)
5. ✅ 验证打包结果
6. ✅ 创建 GitHub Release
7. ✅ 上传压缩包到 Release
8. ✅ 保存构建产物作为 Artifact

**输出文件**:
- `my-{version}-macos-arm64.tar.gz`

**目的**: 自动化发布流程，一键生成发行版

### 4. Code Quality (code-quality.yml) - 代码质量

**检查项**:
- Swift 代码格式检查 (swift-format)
- Package.swift 验证
- 依赖解析检查
- 包结构验证

**目的**: 保持代码质量和一致性

## 📦 发布流程

### 方法 1: Git Tag（推荐）

```bash
# 1. 更新版本号
# 在相关文件中更新版本号

# 2. 提交更改
git add .
git commit -m "Release v1.2.0"

# 3. 创建并推送 Tag
git tag v1.2.0
git push origin v1.2.0

# 4. GitHub Actions 自动:
#    - 构建所有架构
#    - 运行测试
#    - 打包发行版
#    - 创建 GitHub Release
#    - 上传安装包
```

### 方法 2: 手动触发

1. 访问 GitHub Actions → Release 工作流
2. 点击 "Run workflow"
3. 输入版本号（如 1.2.0）
4. 点击运行

### 方法 3: 本地打包

```bash
./build-release.sh 1.2.0
```

## 🎯 自动化特性

### 自动执行的检查

| 事件 | CI | Build Matrix | Code Quality | Release |
|------|----|--------------|--------------|---------|
| Push 代码 | ✅ | ✅ | ✅ | ❌ |
| PR | ✅ | ✅ | ✅ | ❌ |
| 创建 Tag | ✅ | ✅ | ✅ | ✅ |
| 手动触发 | ❌ | ❌ | ❌ | ✅ |

### 生成的产物

**CI 构建**:
- 无持久化产物

**Build Matrix**:
- `my-ocr-macos-arm64` (Artifact, 7天)
- `my-ocr-macos-x86_64` (Artifact, 7天)

**Release**:
- `my-ocr-{version}-macos-arm64.tar.gz` (永久)
- GitHub Release 页面
- Release Notes

## 📊 Badge 徽章

README 中包含以下徽章：

- **CI Status**: 显示持续集成状态
- **Release Status**: 显示最新发布状态
- **License**: MIT 许可证
- **Swift Version**: Swift 6.0
- **macOS Version**: macOS 14+

这些徽章会自动更新，显示项目的实时状态。

## 🔐 安全配置

### .gitignore 包含

- `.build/` - 构建产物
- `dist/` - 分发文件
- `node_modules/` - Node 依赖
- `.DS_Store` - macOS 系统文件
- IDE 配置文件
- 日志和临时文件

### 权限控制

- GITHUB_TOKEN 自动提供，用于创建 Release
- 无需额外的 Secrets 配置
- 所有工作流使用最小权限原则

## 📝 最佳实践

### 版本管理

遵循 [语义化版本](https://semver.org/lang/zh-CN/):
- **MAJOR**: 不兼容的 API 变更
- **MINOR**: 向后兼容的功能新增
- **PATCH**: 向后兼容的问题修复

### 提交规范

```bash
# 功能新增
git commit -m "feat: add JSON output format"

# Bug 修复
git commit -m "fix: handle empty images correctly"

# 文档更新
git commit -m "docs: update installation instructions"

# 重构
git commit -m "refactor: simplify OCR processing logic"
```

### Branch 策略

- **main/master**: 稳定分支，所有代码经过测试
- **feature/***: 功能开发分支
- **bugfix/***: Bug 修复分支
- **release/***: 发布准备分支

## 🚀 快速上手 GitHub 工程

### 对于使用者

1. ⭐ Star 项目
2. 📥 从 Releases 下载最新版本
3. 📖 查看 README 了解使用方法
4. 🐛 遇到问题提交 Issue

### 对于开发者

1. 🍴 Fork 项目
2. 🔧 克隆到本地开发
3. ✅ 确保测试通过 (`swift test`)
4. 📤 提交 PR
5. 🤖 等待 CI 检查通过
6. 💬 参与代码审查

## 📈 后续改进建议

1. **添加代码覆盖率**: 集成 Codecov 或 Coveralls
2. **性能基准测试**: 添加 benchmark 工作流
3. **依赖更新**: 使用 Dependabot 自动更新依赖
4. **Docker 支持**: 添加 Dockerfile（如果需要）
5. **文档站点**: 使用 GitHub Pages 建立文档网站
6. **Issue 模板**: 创建标准化的 Issue 模板
7. **PR 模板**: 创建 PR 检查清单

## 🎓 学习资源

- [GitHub Actions 文档](https://docs.github.com/en/actions)
- [Swift Package Manager](https://swift.org/package-manager/)
- [Model Context Protocol](https://modelcontextprotocol.io/)
- [Apple Vision Framework](https://developer.apple.com/documentation/vision)

---

**总结**: 本项目展示了如何将一个简单的命令行工具工程化为完整的 GitHub 项目，包括自动化 CI/CD、多平台支持、文档规范和社区协作机制。
