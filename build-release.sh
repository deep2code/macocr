#!/bin/bash

# OCR 工具发行版打包脚本
# 该脚本会构建 Release 版本并打包成 .tar.gz 文件

set -e

echo "========================================="
echo "OCR 工具发行版打包"
echo "========================================="
echo ""

# 获取版本号和架构
VERSION=${1:-"1.0.0"}
ARCH=$(uname -m)
BUILD_DIR=".build/apple-macosx/release"
RELEASE_NAME="my-ocr-${VERSION}-macos-${ARCH}"
DIST_DIR="dist/${RELEASE_NAME}"

echo "版本: ${VERSION}"
echo "架构: ${ARCH}"
echo ""

# 清理旧的构建文件
echo "清理旧的构建文件..."
rm -rf dist
mkdir -p dist

# 构建 Release 版本
echo "构建 Release 版本..."
swift build -c release --product my-ocr

# 检查构建是否成功
if [ ! -f ".build/release/my-ocr" ]; then
    echo "错误: 构建失败，未找到可执行文件"
    exit 1
fi

# 创建发布目录结构
echo "创建发布包..."
mkdir -p "${DIST_DIR}/bin"
mkdir -p "${DIST_DIR}/lib"

# 复制可执行文件
cp .build/release/my-ocr "${DIST_DIR}/bin/"
chmod +x "${DIST_DIR}/bin/my-ocr"

# 复制 README
cp README.md "${DIST_DIR}/"

# 创建 LICENSE 文件（如果不存在）
if [ ! -f LICENSE ]; then
    cat > LICENSE << 'EOF'
MIT License

Copyright (c) 2026

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
EOF
fi

cp LICENSE "${DIST_DIR}/"

# 创建安装脚本
cat > "${DIST_DIR}/install.sh" << 'INSTALL_EOF'
#!/bin/bash

# 安装脚本
set -e

echo "正在安装 my-ocr..."

# 检测安装路径
INSTALL_DIR="/usr/local"
BIN_DIR="${INSTALL_DIR}/bin"

# 创建目录（如果需要）
sudo mkdir -p "${BIN_DIR}"

# 复制可执行文件
sudo cp bin/my-ocr "${BIN_DIR}/"
sudo chmod +x "${BIN_DIR}/my-ocr"

echo ""
echo "安装完成！"
echo "可以使用以下命令测试："
echo "  my-ocr --help"
echo "  my-ocr <图片路径>"
INSTALL_EOF

chmod +x "${DIST_DIR}/install.sh"

# 打包成 tar.gz
echo "打包成 ${RELEASE_NAME}.tar.gz..."
cd dist
tar -czf "${RELEASE_NAME}.tar.gz" "${RELEASE_NAME}"
cd ..

# 显示文件大小
FILE_SIZE=$(du -h "dist/${RELEASE_NAME}.tar.gz" | cut -f1)

echo ""
echo "========================================="
echo "打包完成！"
echo "========================================="
echo ""
echo "发布包位置: dist/${RELEASE_NAME}.tar.gz"
echo "文件大小: ${FILE_SIZE}"
echo ""
echo "包含内容:"
echo "  - bin/my-ocr (可执行文件)"
echo "  - install.sh (安装脚本)"
echo "  - README.md (使用说明)"
echo "  - LICENSE (许可证)"
echo ""
echo "安装方法:"
echo "  1. 解压: tar -xzf ${RELEASE_NAME}.tar.gz"
echo "  2. 进入目录: cd ${RELEASE_NAME}"
echo "  3. 运行安装脚本: sudo ./install.sh"
echo ""
echo "或者直接运行:"
echo "  ./dist/${RELEASE_NAME}/bin/my-ocr <图片路径>"
echo ""
