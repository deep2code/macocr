import Foundation
import Vision
import AppKit

@main
struct OCRTool {
    enum OutputFormat: String {
        case text = "text"
        case json = "json"
        case yaml = "yaml"
        case toml = "toml"
    }
    
    static func main() {
        let arguments = CommandLine.arguments
        
        // 解析命令行参数
        var imagePath: String?
        var outputFormat: OutputFormat = .text
        
        var i = 1
        while i < arguments.count {
            let arg = arguments[i]
            
            if arg == "--format" || arg == "-f" {
                if i + 1 < arguments.count {
                    let formatString = arguments[i + 1]
                    if let format = OutputFormat(rawValue: formatString) {
                        outputFormat = format
                    } else {
                        print("错误: 不支持的输出格式 '\(formatString)'，支持的格式: text, json, yaml, toml")
                        exit(1)
                    }
                    i += 2
                } else {
                    print("错误: --format 参数需要指定值")
                    exit(1)
                }
            } else if arg == "--help" || arg == "-h" {
                printUsage()
                exit(0)
            } else if !arg.hasPrefix("-") {
                imagePath = arg
                i += 1
            } else {
                print("错误: 未知参数 '\(arg)'")
                printUsage()
                exit(1)
            }
        }
        
        guard let imagePath = imagePath else {
            printUsage()
            exit(1)
        }
        
        let fileURL = URL(fileURLWithPath: imagePath)
        
        // 检查文件是否存在
        guard FileManager.default.fileExists(atPath: imagePath) else {
            printError("文件不存在", path: imagePath, format: outputFormat)
            exit(1)
        }
        
        // 加载图片
        guard let image = NSImage(contentsOf: fileURL) else {
            printError("无法加载图片", path: imagePath, format: outputFormat)
            exit(1)
        }
        
        // 执行 OCR
        performOCR(on: image, format: outputFormat)
    }
    
    static func printUsage() {
        print("""
        OCR 文字识别工具 - 基于 Apple Vision Framework
        
        使用方法:
          my-ocr [选项] <图片路径>
        
        参数:
          图片路径              要识别的图片文件路径 (支持 PNG, JPEG, TIFF 等格式)
        
        选项:
          -f, --format <格式>   输出格式: text (默认), json, yaml, toml
          -h, --help           显示此帮助信息
        
        示例:
          my-ocr image.png                              # 文本格式输出
          my-ocr --format json image.png                # JSON 格式输出
          my-ocr --format yaml image.png                # YAML 格式输出
          my-ocr --format toml image.png                # TOML 格式输出
          my-ocr -f json /path/to/document.jpg          # JSON 格式输出
        
        JSON 输出结构:
          {
            "image": {
              "path": "图片路径",
              "width": 图片宽度,
              "height": 图片高度
            },
            "text_regions": [
              {
                "index": 区域索引,
                "text": "识别的文本",
                "confidence": 置信度 (0-1),
                "bounding_box": {
                  "normalized": {
                    "x": X坐标 (0-1),
                    "y": Y坐标 (0-1),
                    "width": 宽度 (0-1),
                    "height": 高度 (0-1)
                  },
                  "pixel": {
                    "x": X坐标 (像素),
                    "y": Y坐标 (像素),
                    "width": 宽度 (像素),
                    "height": 高度 (像素)
                  }
                }
              }
            ],
            "full_text": "完整识别文本"
          }
        """)
    }
    
    static func printError(_ message: String, path: String? = nil, format: OutputFormat) {
        switch format {
        case .text:
            if let path = path {
                print("错误: \(message) - \(path)")
            } else {
                print("错误: \(message)")
            }
        case .json, .yaml, .toml:
            // For structured formats, use JSON for errors
            let errorDict: [String: Any] = [
                "error": [
                    "message": message,
                    "path": path ?? ""
                ]
            ]
            if let jsonData = try? JSONSerialization.data(withJSONObject: errorDict, options: [.prettyPrinted]),
               let jsonString = String(data: jsonData, encoding: .utf8) {
                print(jsonString)
            }
        }
    }
    
    static func performOCR(on image: NSImage, format: OutputFormat) {
        // 将 NSImage 转换为 CGImage
        guard let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            printError("无法转换图片格式", format: format)
            exit(1)
        }
        
        let imageSize = image.size
        
        // 创建 VNImageRequestHandler
        let imageRequestHandler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        
        // 创建文本识别请求 (使用最新版本的 VNRecognizeTextRequest)
        let textRecognitionRequest = VNRecognizeTextRequest { request, error in
            if let error = error {
                printError("OCR 处理失败: \(error.localizedDescription)", format: format)
                exit(1)
            }
            
            guard let observations = request.results as? [VNRecognizedTextObservation] else {
                printError("未检测到文本", format: format)
                exit(1)
            }
            
            // 构建结果数据结构
            var textRegions: [[String: Any]] = []
            var fullTextLines: [String] = []
            
            for (index, observation) in observations.enumerated() {
                // 获取置信度最高的文本
                guard let topCandidate = observation.topCandidates(1).first else {
                    continue
                }
                
                let recognizedText = topCandidate.string
                let confidence = topCandidate.confidence
                
                // 获取文本边界框 (归一化坐标 0-1)
                let boundingBox = observation.boundingBox
                
                // 将归一化坐标转换为像素坐标
                let pixelRect = normalizeToPixelCoordinates(
                    boundingBox,
                    imageWidth: imageSize.width,
                    imageHeight: imageSize.height
                )
                
                // 构建区域数据
                let region: [String: Any] = [
                    "index": index + 1,
                    "text": recognizedText,
                    "confidence": confidence,
                    "bounding_box": [
                        "normalized": [
                            "x": Double(boundingBox.origin.x),
                            "y": Double(boundingBox.origin.y),
                            "width": Double(boundingBox.width),
                            "height": Double(boundingBox.height)
                        ],
                        "pixel": [
                            "x": Int(pixelRect.origin.x),
                            "y": Int(pixelRect.origin.y),
                            "width": Int(pixelRect.width),
                            "height": Int(pixelRect.height)
                        ]
                    ]
                ]
                
                textRegions.append(region)
                fullTextLines.append(recognizedText)
            }
            
            let fullText = fullTextLines.joined(separator: "\n")
            
            // 根据格式输出
            switch format {
            case .text:
                printTextOutput(textRegions: textRegions, fullText: fullText, count: observations.count)
            case .json:
                printJSONOutput(imagePath: CommandLine.arguments.last ?? "",
                               imageWidth: imageSize.width,
                               imageHeight: imageSize.height,
                               textRegions: textRegions,
                               fullText: fullText)
            case .yaml:
                printYAMLOutput(imagePath: CommandLine.arguments.last ?? "",
                               imageWidth: imageSize.width,
                               imageHeight: imageSize.height,
                               textRegions: textRegions,
                               fullText: fullText)
            case .toml:
                printTOMLOutput(imagePath: CommandLine.arguments.last ?? "",
                               imageWidth: imageSize.width,
                               imageHeight: imageSize.height,
                               textRegions: textRegions,
                               fullText: fullText)
            }
        }
        
        // 配置识别选项
        textRecognitionRequest.usesLanguageCorrection = true
        textRecognitionRequest.recognitionLanguages = ["zh-Hans", "en"]
        
        // 执行请求
        do {
            try imageRequestHandler.perform([textRecognitionRequest])
        } catch {
            printError("执行 OCR 请求失败: \(error.localizedDescription)", format: format)
            exit(1)
        }
    }
    
    static func printTextOutput(textRegions: [[String: Any]], fullText: String, count: Int) {
        // 只输出纯文本内容
        print(fullText)
    }
    
    static func printJSONOutput(imagePath: String, imageWidth: CGFloat, imageHeight: CGFloat,
                                textRegions: [[String: Any]], fullText: String) {
        let resultDict: [String: Any] = [
            "image": [
                "path": imagePath,
                "width": Int(imageWidth),
                "height": Int(imageHeight)
            ],
            "text_regions": textRegions,
            "full_text": fullText
        ]
        
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: resultDict, options: [.prettyPrinted, .sortedKeys])
            if let jsonString = String(data: jsonData, encoding: .utf8) {
                print(jsonString)
            }
        } catch {
            print("错误: 无法生成 JSON 输出 - \(error.localizedDescription)")
            exit(1)
        }
    }
    
    static func printYAMLOutput(imagePath: String, imageWidth: CGFloat, imageHeight: CGFloat,
                                textRegions: [[String: Any]], fullText: String) {
        // 手动生成 YAML（不依赖第三方库）
        var yaml = "# OCR Recognition Results\n"
        yaml += "\n"
        yaml += "image:\n"
        yaml += "  path: \"\(escapeYAMLString(imagePath))\"\n"
        yaml += "  width: \(Int(imageWidth))\n"
        yaml += "  height: \(Int(imageHeight))\n"
        yaml += "\n"
        
        yaml += "text_regions:\n"
        
        for region in textRegions {
            // Use JSON serialization round-trip to normalize nested dictionary types
            guard let regionData = try? JSONSerialization.data(withJSONObject: region),
                  let normalizedRegion = try? JSONSerialization.jsonObject(with: regionData) as? [String: Any],
                  let index = normalizedRegion["index"] as? Int,
                  let text = normalizedRegion["text"] as? String,
                  let confidence = normalizedRegion["confidence"] as? Double,
                  let bbox = normalizedRegion["bounding_box"] as? [String: Any],
                  let normalized = bbox["normalized"] as? [String: Double],
                  let pixel = bbox["pixel"] as? [String: Int] else {
                continue
            }
            
            yaml += "  - index: \(index)\n"
            yaml += "    text: \"\(escapeYAMLString(text))\"\n"
            yaml += "    confidence: \(String(format: "%.6f", confidence))\n"
            yaml += "    bounding_box:\n"
            yaml += "      normalized:\n"
            yaml += "        x: \(String(format: "%.6f", normalized["x"] ?? 0))\n"
            yaml += "        y: \(String(format: "%.6f", normalized["y"] ?? 0))\n"
            yaml += "        width: \(String(format: "%.6f", normalized["width"] ?? 0))\n"
            yaml += "        height: \(String(format: "%.6f", normalized["height"] ?? 0))\n"
            yaml += "      pixel:\n"
            yaml += "        x: \(pixel["x"] ?? 0)\n"
            yaml += "        y: \(pixel["y"] ?? 0)\n"
            yaml += "        width: \(pixel["width"] ?? 0)\n"
            yaml += "        height: \(pixel["height"] ?? 0)\n"
        }
        
        yaml += "\n"
        yaml += "full_text: |\n"
        for line in fullText.components(separatedBy: "\n") {
            yaml += "  \(line)\n"
        }
        
        print(yaml)
    }
    
    static func printTOMLOutput(imagePath: String, imageWidth: CGFloat, imageHeight: CGFloat,
                                textRegions: [[String: Any]], fullText: String) {
        // 手动生成 TOML（不依赖第三方库）
        var toml = "# OCR Recognition Results\n"
        toml += "\n"
        toml += "[image]\n"
        toml += "path = \"\(escapeTOMLString(imagePath))\"\n"
        toml += "width = \(Int(imageWidth))\n"
        toml += "height = \(Int(imageHeight))\n"
        toml += "\n"
        
        for (idx, region) in textRegions.enumerated() {
            // Use JSON serialization round-trip to normalize nested dictionary types
            guard let regionData = try? JSONSerialization.data(withJSONObject: region),
                  let normalizedRegion = try? JSONSerialization.jsonObject(with: regionData) as? [String: Any],
                  let index = normalizedRegion["index"] as? Int,
                  let text = normalizedRegion["text"] as? String,
                  let confidence = normalizedRegion["confidence"] as? Double,
                  let bbox = normalizedRegion["bounding_box"] as? [String: Any],
                  let normalized = bbox["normalized"] as? [String: Double],
                  let pixel = bbox["pixel"] as? [String: Int] else {
                continue
            }
            
            toml += "[[text_regions]]\n"
            toml += "index = \(index)\n"
            toml += "text = \"\(escapeTOMLString(text))\"\n"
            toml += "confidence = \(String(format: "%.6f", confidence))\n"
            toml += "\n"
            toml += "[text_regions.bounding_box.normalized]\n"
            toml += "x = \(String(format: "%.6f", normalized["x"] ?? 0))\n"
            toml += "y = \(String(format: "%.6f", normalized["y"] ?? 0))\n"
            toml += "width = \(String(format: "%.6f", normalized["width"] ?? 0))\n"
            toml += "height = \(String(format: "%.6f", normalized["height"] ?? 0))\n"
            toml += "\n"
            toml += "[text_regions.bounding_box.pixel]\n"
            toml += "x = \(pixel["x"] ?? 0)\n"
            toml += "y = \(pixel["y"] ?? 0)\n"
            toml += "width = \(pixel["width"] ?? 0)\n"
            toml += "height = \(pixel["height"] ?? 0)\n"
            
            if idx < textRegions.count - 1 {
                toml += "\n"
            }
        }
        
        toml += "\n"
        toml += "full_text = \"\"\"\n"
        toml += fullText
        if !fullText.hasSuffix("\n") {
            toml += "\n"
        }
        toml += "\"\"\"\n"
        
        print(toml)
    }
    
    /// Escape special characters for YAML strings
    static func escapeYAMLString(_ string: String) -> String {
        // 如果字符串包含特殊字符，使用双引号包裹
        let needsQuoting = string.contains("\"") || string.contains("\n") || 
                          string.contains("\\") || string.contains("#") ||
                          string.contains(":") || string.contains("{") ||
                          string.contains("}") || string.contains("[") ||
                          string.contains("]") || string.contains(",") ||
                          string.contains("&") || string.contains("*") ||
                          string.contains("?") || string.contains("|") ||
                          string.contains("-") || string.contains("<") ||
                          string.contains(">") || string.contains("=") ||
                          string.contains("!") || string.contains("%") ||
                          string.contains("@") || string.contains("`")
        
        if needsQuoting {
            let escaped = string.replacingOccurrences(of: "\\", with: "\\\\")
                                .replacingOccurrences(of: "\"", with: "\\\"")
                                .replacingOccurrences(of: "\n", with: "\\n")
            return escaped
        }
        return string
    }
    
    /// Escape special characters for TOML strings
    static func escapeTOMLString(_ string: String) -> String {
        let escaped = string.replacingOccurrences(of: "\\", with: "\\\\")
                            .replacingOccurrences(of: "\"", with: "\\\"")
                            .replacingOccurrences(of: "\n", with: "\\n")
                            .replacingOccurrences(of: "\t", with: "\\t")
                            .replacingOccurrences(of: "\r", with: "\\r")
        return escaped
    }
    
    /// 将归一化坐标转换为像素坐标
    /// Vision Framework 的坐标系原点在左下角，需要转换
    static func normalizeToPixelCoordinates(
        _ normalizedRect: CGRect,
        imageWidth: CGFloat,
        imageHeight: CGFloat
    ) -> CGRect {
        // Vision Framework 的 boundingBox 是归一化的 (0-1)
        // 坐标系: 原点在左下角，Y 轴向上
        // 需要转换为: 原点在左上角，Y 轴向下 (标准图片坐标)
        
        let width = normalizedRect.width * imageWidth
        let height = normalizedRect.height * imageHeight
        let x = normalizedRect.origin.x * imageWidth
        let y = (1 - normalizedRect.origin.y - normalizedRect.height) * imageHeight
        
        return CGRect(x: x, y: y, width: width, height: height)
    }
}
