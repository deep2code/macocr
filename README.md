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
- 💾 **多格式输出**: 支持 text、json、yaml、toml 四种输出格式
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
# 文本格式输出（默认，只输出纯 OCR 识别内容）
my-ocr image.png

# JSON 格式输出（完整结构化数据）
my-ocr --format json image.png

# YAML 格式输出（带位置信息）
my-ocr --format yaml image.png

# TOML 格式输出（带位置信息）
my-ocr --format toml image.png

# 查看帮助
my-ocr --help
```

### 参数说明

| 参数 | 简写 | 说明 |
|------|------|------|
| `--format <格式>` | `-f` | 输出格式: `text` (默认), `json`, `yaml`, `toml` |
| `--help` | `-h` | 显示帮助信息 |

### 示例

```bash
# 识别图片文字
my-ocr screenshot.png

# JSON 格式输出
my-ocr -f json document.jpg

# YAML 格式输出
my-ocr -f yaml document.jpg

# TOML 格式输出
my-ocr -f toml document.jpg

# 批量处理
for img in *.png; do
  my-ocr -f json "$img" > "${img%.png}.json"
done
```

## 📤 输出格式

### 文本格式 (text)

简洁模式，只输出纯 OCR 识别的文本内容，适合快速查看和管道处理：

```bash
$ my-ocr image.png
Hello World
这是测试文本
Additional text
```

### JSON 格式 (json)

完整的结构化数据，包含图片信息、文本区域、位置信息和置信度：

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

### YAML 格式 (yaml)

人类可读的格式，包含完整的位置信息：

```yaml
# OCR Recognition Results
image:
  path: /path/to/image.png
  width: 1920
  height: 1080

text_regions:
  - index: 1
    text: "Hello World"
    confidence: 0.985000
    bounding_box:
      normalized:
        x: 0.123400
        y: 0.234500
        width: 0.345600
        height: 0.056700
      pixel:
        x: 237
        y: 253
        width: 664
        height: 61

full_text: |
  Hello World
  这是测试文本
  Additional text
```

### TOML 格式 (toml)

配置文件友好格式，同样包含完整位置信息：

```toml
# OCR Recognition Results
[image]
path = "/path/to/image.png"
width = 1920
height = 1080

[[text_regions]]
index = 1
text = "Hello World"
confidence = 0.985000

[text_regions.bounding_box.normalized]
x = 0.123400
y = 0.234500
width = 0.345600
height = 0.056700

[text_regions.bounding_box.pixel]
x = 237
y = 253
width = 664
height = 61

[full_text]
content = """
Hello World
这是测试文本
Additional text
"""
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
