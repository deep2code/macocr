---
name: ocr-image-text-extraction
description: Extract text from images using Apple Vision Framework. Use when users provide images and ask to read, recognize, extract, or convert text from them. Supports Chinese and English with high accuracy.
---

# OCR Image Text Extraction

Extract text from images using the `my-ocr` command-line tool powered by Apple Vision Framework.

## When to Use

**Automatically invoke this skill when:**
- User provides an image and asks to extract/read/recognize text
- User says "what does this image say?"
- User wants to convert a screenshot, photo, or scan to editable text
- User mentions OCR, text recognition, or image-to-text
- User needs to digitize printed documents, receipts, business cards, etc.
- User wants to process text from images for translation, summarization, or analysis

## How to Use

### Basic Usage

```bash
my-ocr <image_path>
```

### Recommended: JSON Format

For structured data with positions and confidence scores:

```bash
my-ocr --format json <image_path>
```

### Help

```bash
my-ocr --help
```

## Output Formats

### Text Format (Default)

Human-readable output with formatted text regions and positions.

### JSON Format

Structured JSON with:
- `image`: path, width, height
- `text_regions`: array of detected text regions with:
  - `text`: recognized text
  - `confidence`: confidence score (0-1)
  - `bounding_box`: normalized and pixel coordinates
- `full_text`: complete extracted text

## Decision Guide

**Use JSON format when:**
- You need to process the results programmatically
- User needs position information
- You want to filter by confidence
- Further analysis is needed

**Use text format when:**
- User just wants to see the text
- Quick preview is sufficient
- No further processing needed

## Common Scenarios

1. **Document digitization**: Convert scanned documents to text
2. **Screenshot reading**: Extract text from screenshots
3. **Receipt processing**: Get amounts and items from receipts
4. **Business card extraction**: Pull contact info from cards
5. **Translation prep**: Extract text before translating
6. **Note taking**: Convert photos of notes/whiteboards to digital text

## Tips

- Always check confidence scores - warn user if below 70%
- For multi-step tasks (OCR + translate), use JSON format
- If image quality is poor, suggest retaking the photo
- Support formats: PNG, JPEG, TIFF, and other common image formats
- Works best with clear, well-lit images with horizontal text

## Limitations

- macOS only (requires Apple Vision Framework)
- Best with Simplified Chinese and English
- Printed text works better than handwriting
- Requires clear, readable images
