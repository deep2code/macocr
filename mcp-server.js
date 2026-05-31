#!/usr/bin/env node

/**
 * MCP (Model Context Protocol) Server for OCR Tool
 *
 * This server exposes the my-ocr tool to AI assistants via the Model Context Protocol,
 * enabling LLMs to understand when and how to use OCR functionality.
 */

const { Server } = require('@modelcontextprotocol/sdk/server/index.js');
const { StdioServerTransport } = require('@modelcontextprotocol/sdk/server/stdio.js');
const { CallToolRequestSchema, ListToolsRequestSchema } = require('@modelcontextprotocol/sdk/types.js');
const { execFile } = require('child_process');
const { promisify } = require('util');
const path = require('path');

const execFileAsync = promisify(execFile);

class OCRServer {
  constructor() {
    this.server = new Server(
      {
        name: 'my-ocr-server',
        version: '1.1.0',
      },
      {
        capabilities: {
          tools: {},
        },
      }
    );

    this.setupToolHandlers();
    this.server.onerror = (error) => console.error('[MCP Error]', error);
    process.on('SIGINT', async () => {
      await this.server.close();
      process.exit(0);
    });
  }

  setupToolHandlers() {
    // List available tools
    this.server.setRequestHandler(ListToolsRequestSchema, async () => ({
      tools: [
        {
          name: 'ocr_image',
          description: `Extract text from images using Apple Vision Framework with high accuracy.

When to use:
- User provides an image file and asks to extract/read/recognize text from it
- User wants to convert scanned documents or screenshots to editable text
- User needs to identify text in photos, receipts, business cards, or documents
- User asks "what does this image say?" or "read the text in this image"
- User wants to digitize printed or handwritten text from images

Capabilities:
- Supports Chinese (Simplified) and English text recognition
- High accuracy mode with language correction
- Returns both recognized text and precise position coordinates
- Provides confidence scores for each text region
- Outputs structured JSON data for easy processing

Input: Path to an image file (PNG, JPEG, TIFF, etc.)
Output: Structured JSON with:
  - Full extracted text
  - Individual text regions with bounding boxes
  - Confidence scores (0-1)
  - Position information (both normalized and pixel coordinates)`,
          inputSchema: {
            type: 'object',
            properties: {
              image_path: {
                type: 'string',
                description: 'Absolute or relative path to the image file to process'
              },
              output_format: {
                type: 'string',
                enum: ['json', 'text'],
                default: 'json',
                description: 'Output format: "json" for structured data (recommended), "text" for human-readable format'
              }
            },
            required: ['image_path']
          }
        },
        {
          name: 'extract_text_from_image',
          description: `Quickly extract all text content from an image without position details.

Use this when:
- You only need the text content, not positions or confidence scores
- User asks "what text is in this image?" without needing layout information
- Quick text extraction for translation, summarization, or copying

This is a simplified version of ocr_image that returns just the full text.`,
          inputSchema: {
            type: 'object',
            properties: {
              image_path: {
                type: 'string',
                description: 'Path to the image file'
              }
            },
            required: ['image_path']
          }
        }
      ]
    }));

    // Handle tool calls
    this.server.setRequestHandler(CallToolRequestSchema, async (request) => {
      const { name, arguments: args } = request.params;

      try {
        if (name === 'ocr_image') {
          const imagePath = args.image_path;
          const format = args.output_format || 'json';

          if (!imagePath) {
            return {
              content: [
                {
                  type: 'text',
                  text: 'Error: image_path parameter is required'
                }
              ],
              isError: true
            };
          }

          // Get the path to the my-ocr executable
          const ocrPath = path.join(__dirname, '.build', 'release', 'my-ocr');

          try {
            const { stdout, stderr } = await execFileAsync(ocrPath, [
              '--format', format,
              imagePath
            ]);

            if (stderr && !stdout) {
              return {
                content: [
                  {
                    type: 'text',
                    text: `OCR Error: ${stderr}`
                  }
                ],
                isError: true
              };
            }

            return {
              content: [
                {
                  type: 'text',
                  text: stdout.trim()
                }
              ]
            };
          } catch (error) {
            return {
              content: [
                {
                  type: 'text',
                  text: `Failed to execute OCR: ${error.message}`
                }
              ],
              isError: true
            };
          }
        } else if (name === 'extract_text_from_image') {
          const imagePath = args.image_path;

          if (!imagePath) {
            return {
              content: [
                {
                  type: 'text',
                  text: 'Error: image_path parameter is required'
                }
              ],
              isError: true
            };
          }

          const ocrPath = path.join(__dirname, '.build', 'release', 'my-ocr');

          try {
            // First get JSON output
            const { stdout } = await execFileAsync(ocrPath, [
              '--format', 'json',
              imagePath
            ]);

            const result = JSON.parse(stdout);

            return {
              content: [
                {
                  type: 'text',
                  text: result.full_text || 'No text found in image'
                }
              ]
            };
          } catch (error) {
            return {
              content: [
                {
                  type: 'text',
                  text: `Failed to extract text: ${error.message}`
                }
              ],
              isError: true
            };
          }
        } else {
          return {
            content: [
              {
                type: 'text',
                text: `Unknown tool: ${name}`
              }
            ],
            isError: true
          };
        }
      } catch (error) {
        return {
          content: [
            {
              type: 'text',
              text: `Unexpected error: ${error.message}`
            }
          ],
          isError: true
        };
      }
    });
  }

  async run() {
    const transport = new StdioServerTransport();
    await this.server.connect(transport);
    console.error('OCR MCP Server running on stdio');
  }
}

const server = new OCRServer();
server.run().catch(console.error);
