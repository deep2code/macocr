# my-ocr

[![CI](https://github.com/deep2code/my-ocr/workflows/CI/badge.svg)](https://github.com/deep2code/my-ocr/actions)
[![Release](https://github.com/deep2code/my-ocr/workflows/Release/badge.svg)](https://github.com/deep2code/my-ocr/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Swift 6.0](https://img.shields.io/badge/Swift-6.0-orange.svg)](https://swift.org)
[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-blue.svg)](https://developer.apple.com/macos/)

基于 Apple Vision Framework 的高精度 OCR 命令行工具，支持中英文文本识别和位置信息提取。

## ✨ 特性

- 🎯 **高精度识别**: 使用最新 Vision Framework，支持精确模式
- 🌏 **多语言支持**: 简体中文、英文智能识别
- 📍 **位置信息**: 提供归一化坐标和像素坐标
- 📊 **置信度评分**: 每个识别区域都有可信度评估
- 💾 **JSON 输出**: 结构化数据，方便程序处理和大模型集成
- 🤖 **LLM 友好**: 支持 MCP (Model Context Protocol) 集成
- ⚡ **快速高效**: 命令行工具，易于集成到工作流

## 📋 系统要求

- **操作系统**: macOS Sonoma 14.0 或更高版本
- **Swift**: 6.0 或更高版本
- **架构**: Apple Silicon (ARM64) 或 Intel (x86_64)

## 🚀 快速开始

### 从源码编译

```bash
# 克隆仓库
git clone https://github.com/deep2code/my-ocr.git
cd my-ocr

# 编译
swift build -c release

# 运行
.build/release/my-ocr --help
```

### 从 Release 下载

访问 [Releases](https://github.com/deep2code/my-ocr/releases) 页面下载预编译的二进制包。

```bash
# 解压
tar -xzf my-ocr-1.1.0-macos-arm64.tar.gz

# 安装
sudo ./my-ocr-1.1.0-macos-arm64/install.sh
```

## 📖 使用方法

### 基本用法

```bash
# 文本格式输出（默认）
my-ocr image.png

# JSON 格式输出（推荐用于程序处理）
my-ocr --format json image.png

# 查看帮助
my-ocr --help
```

### 参数说明

| 参数 | 简写 | 说明 |
|------|------|------|
| `--format <格式>` | `-f` | 输出格式: `text` (默认) 或 `json` |
| `--help` | `-h` | 显示帮助信息 |

### 示例

```bash
# 识别图片文字
my-ocr screenshot.png

# JSON 格式输出
my-ocr -f json document.jpg

# 批量处理
for img in *.png; do
  my-ocr -f json "$img" > "${img%.png}.json"
done
```

## 📤 输出格式

### 文本格式

```
============================================================
OCR 识别结果
============================================================
共识别到 3 个文本区域

文本区域 #1:
  内容: "Hello World"
  置信度: 98.50%
  位置信息:
    归一化坐标 (0-1):
      X: 0.1234
      Y: 0.2345
      宽度: 0.3456
      高度: 0.0567
    像素坐标:
      X: 123
      Y: 234
      宽度: 345
      高度: 56

------------------------------------------------------------
纯文本输出:
------------------------------------------------------------
Hello World
这是测试文本
Additional text
```

### JSON 格式

```json
{
  "image": {
    "path": "/path/to/image.png",
    "width": 1920,
    "height": 1080
  },
  "text_regions": [
    {
      "index": 1,
      "text": "Hello World",
      "confidence": 0.985,
      "bounding_box": {
        "normalized": {
          "x": 0.1234,
          "y": 0.2345,
          "width": 0.3456,
          "height": 0.0567
        },
        "pixel": {
          "x": 237,
          "y": 253,
          "width": 664,
          "height": 61
        }
      }
    }
  ],
  "full_text": "Hello World\n这是测试文本\nAdditional text"
}
```

## 🤖 LLM / MCP 集成

### Model Context Protocol (MCP)

项目包含 MCP 服务器，可以让 AI 助手自动调用 OCR 功能：

```bash
# 安装依赖
npm install

# 启动 MCP 服务器
node mcp-server.js
```

### Python 集成示例

```python
import subprocess
import json

def ocr_image(image_path):
    result = subprocess.run(
        ["my-ocr", "--format", "json", image_path],
        capture_output=True,
        text=True
    )
    return json.loads(result.stdout)

# 使用
data = ocr_image("document.png")
print(data["full_text"])
```

更多集成示例请查看 [examples.py](examples.py) 和 [LLM_INTEGRATION.md](LLM_INTEGRATION.md)。

## 🔧 开发

### 项目结构

```
my-ocr/
├── Sources/
│   └── my-ocr/
│       └── my_ocr.swift      # 主程序
├── Tests/
│   └── my-ocrTests/
│       └── my_ocrTests.swift # 测试
├── .github/
│   └── workflows/             # CI/CD 工作流
├── Package.swift              # Swift 包配置
├── build-release.sh           # 发布打包脚本
├── mcp-server.js              # MCP 服务器
├── examples.py                # Python 集成示例
├── SKILL.md                   # LLM Skill 定义
└── README.md                  # 本文档
```

### 编译和测试

```bash
# 开发模式编译
swift build

# Release 模式编译
swift build -c release

# 运行测试
swift test

# 清理构建
swift package clean
```

### 发布新版本

```bash
# 方法 1: 使用打包脚本
./build-release.sh 1.2.0

# 方法 2: 创建 Git Tag（触发自动发布）
git tag v1.2.0
git push origin v1.2.0
```

## 🔄 CI/CD

项目使用 GitHub Actions 进行持续集成和部署：

- **CI**: 每次推送和 PR 时自动构建和测试
- **Build Matrix**: 同时构建 ARM64 和 x86_64 架构
- **Code Quality**: 代码格式和包验证
- **Release**: 创建 Tag 时自动发布到 GitHub Releases

工作流文件位于 [.github/workflows/](.github/workflows/)。

## 📝 许可证

本项目采用 MIT 许可证 - 详见 [LICENSE](LICENSE) 文件

## 🙏 致谢

- [Apple Vision Framework](https://developer.apple.com/documentation/vision) - OCR 核心引擎
- [Model Context Protocol](https://modelcontextprotocol.io/) - AI 工具集成标准
- Swift 社区 - 优秀的编程语言和生态系统

## 📮 反馈与支持

- 🐛 报告问题: [GitHub Issues](https://github.com/deep2code/my-ocr/issues)
- 💡 功能建议: [GitHub Discussions](https://github.com/deep2code/my-ocr/discussions)
- 📧 联系方式: 通过 GitHub Issues

---

**注意**: Vision Framework 的坐标系原点在图片左下角，Y 轴向上。输出的像素坐标已转换为标准图片坐标系（原点在左上角，Y 轴向下）。
