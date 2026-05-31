#!/usr/bin/env python3
"""
OCR Tool Integration Examples for LLMs

This file demonstrates how Large Language Models can programmatically
call and integrate the my-ocr tool in various scenarios.
"""

import subprocess
import json
import sys
from pathlib import Path


def ocr_image(image_path: str, output_format: str = "json") -> dict | str:
    """
    Call the my-ocr tool to extract text from an image.

    Args:
        image_path: Path to the image file
        output_format: "json" for structured data, "text" for human-readable

    Returns:
        Parsed JSON dict if format is "json", otherwise raw text string
    """
    try:
        result = subprocess.run(
            ["my-ocr", "--format", output_format, image_path],
            capture_output=True,
            text=True,
            check=True
        )

        if output_format == "json":
            return json.loads(result.stdout)
        else:
            return result.stdout.strip()

    except subprocess.CalledProcessError as e:
        print(f"OCR failed: {e.stderr}", file=sys.stderr)
        raise
    except FileNotFoundError:
        print("my-ocr command not found. Make sure it's installed.", file=sys.stderr)
        raise


def example_1_basic_extraction():
    """Example 1: Basic text extraction from an image"""
    print("=" * 60)
    print("Example 1: Basic Text Extraction")
    print("=" * 60)

    image_path = "/path/to/document.png"

    # LLM decides to call OCR when user asks about image content
    result = ocr_image(image_path, output_format="text")

    print(f"Extracted text:\n{result}\n")


def example_2_structured_data_processing():
    """Example 2: Process structured OCR data with position information"""
    print("=" * 60)
    print("Example 2: Structured Data Processing")
    print("=" * 60)

    image_path = "/path/to/screenshot.png"

    # Get JSON output for programmatic processing
    result = ocr_image(image_path, output_format="json")

    print(f"Image size: {result['image']['width']}x{result['image']['height']}")
    print(f"Found {len(result['text_regions'])} text regions\n")

    # Process each text region
    for region in result['text_regions']:
        text = region['text']
        confidence = region['confidence']
        bbox = region['bounding_box']['pixel']

        print(f"Text: '{text}'")
        print(f"  Confidence: {confidence * 100:.1f}%")
        print(f"  Position: ({bbox['x']}, {bbox['y']})")
        print(f"  Size: {bbox['width']}x{bbox['height']}")

        # LLM can make decisions based on confidence
        if confidence < 0.7:
            print("  ⚠️  Low confidence - may need verification")

        print()


def example_3_extract_top_text():
    """Example 3: Extract only text from the top of the image"""
    print("=" * 60)
    print("Example 3: Extract Top Text")
    print("=" * 60)

    image_path = "/path/to/page.png"
    result = ocr_image(image_path, output_format="json")

    # Find text regions in the top third of the image
    top_regions = [
        r for r in result['text_regions']
        if r['bounding_box']['normalized']['y'] < 0.33
    ]

    print("Text in the top portion of the image:")
    for region in top_regions:
        print(f"  - {region['text']}")
    print()


def example_4_high_confidence_filter():
    """Example 4: Filter results by confidence threshold"""
    print("=" * 60)
    print("Example 4: High Confidence Filter")
    print("=" * 60)

    image_path = "/path/to/receipt.jpg"
    result = ocr_image(image_path, output_format="json")

    # Only show high-confidence results
    confidence_threshold = 0.8
    reliable_text = [
        r for r in result['text_regions']
        if r['confidence'] >= confidence_threshold
    ]

    print(f"High-confidence text (>{confidence_threshold*100:.0f}%):")
    for region in reliable_text:
        print(f"  ✓ {region['text']} ({region['confidence']*100:.1f}%)")

    low_confidence = [
        r for r in result['text_regions']
        if r['confidence'] < confidence_threshold
    ]
    if low_confidence:
        print(f"\n⚠️  {len(low_confidence)} regions have lower confidence:")
        for region in low_confidence:
            print(f"  ? {region['text']} ({region['confidence']*100:.1f}%)")
    print()


def example_5_search_for_keywords():
    """Example 5: Search for specific keywords in OCR results"""
    print("=" * 60)
    print("Example 5: Search for Keywords")
    print("=" * 60)

    image_path = "/path/to/business_card.png"
    result = ocr_image(image_path, output_format="json")

    keywords = ["电话", "手机", "Tel", "Phone", "@", "Email"]

    print("Searching for contact information...")
    for region in result['text_regions']:
        text = region['text']
        for keyword in keywords:
            if keyword.lower() in text.lower():
                print(f"  Found '{keyword}': {text}")
                break
    print()


def example_6_multi_step_workflow():
    """Example 6: Multi-step workflow - OCR then translate"""
    print("=" * 60)
    print("Example 6: Multi-step Workflow (OCR + Translation)")
    print("=" * 60)

    image_path = "/path/to/chinese_text.png"

    # Step 1: Extract text using OCR
    print("Step 1: Extracting text from image...")
    result = ocr_image(image_path, output_format="json")
    extracted_text = result['full_text']
    print(f"  Extracted: {extracted_text[:50]}...")

    # Step 2: LLM would typically call translation API here
    print("\nStep 2: Would call translation service...")
    print("  (Integration with translation API goes here)")
    print()


def example_7_generate_summary():
    """Example 7: Generate summary from OCR'd document"""
    print("=" * 60)
    print("Example 7: Document Summarization")
    print("=" * 60)

    image_path = "/path/to/article.png"
    result = ocr_image(image_path, output_format="json")

    full_text = result['full_text']

    print(f"Document length: {len(full_text)} characters")
    print(f"Text regions: {len(result['text_regions'])}")

    # LLM would analyze and summarize here
    print("\nLLM would now generate a summary of this content...")
    print()


def example_8_export_to_markdown():
    """Example 8: Export OCR results to Markdown"""
    print("=" * 60)
    print("Example 8: Export to Markdown")
    print("=" * 60)

    image_path = "/path/to/notes.png"
    result = ocr_image(image_path, output_format="json")

    # Generate Markdown output
    markdown = f"# OCR Results\n\n"
    markdown += f"**Image**: {result['image']['path']}\n"
    markdown += f"**Size**: {result['image']['width']}x{result['image']['height']}\n"
    markdown += f"**Regions**: {len(result['text_regions'])}\n\n"

    markdown += "## Full Text\n\n"
    markdown += f"{result['full_text']}\n\n"

    markdown += "## Text Regions\n\n"
    for region in result['text_regions']:
        bbox = region['bounding_box']['pixel']
        markdown += f"### Region {region['index']}\n"
        markdown += f"- **Text**: {region['text']}\n"
        markdown += f"- **Confidence**: {region['confidence']*100:.1f}%\n"
        markdown += f"- **Position**: ({bbox['x']}, {bbox['y']})\n\n"

    print(markdown)


def main():
    """Run all examples"""
    print("OCR Tool Integration Examples for LLMs\n")
    print("These examples show how LLMs can programmatically use the my-ocr tool.\n")

    examples = [
        example_1_basic_extraction,
        example_2_structured_data_processing,
        example_3_extract_top_text,
        example_4_high_confidence_filter,
        example_5_search_for_keywords,
        example_6_multi_step_workflow,
        example_7_generate_summary,
        example_8_export_to_markdown,
    ]

    for example in examples:
        try:
            example()
        except Exception as e:
            print(f"Example failed (expected - demo purposes): {e}\n")


if __name__ == "__main__":
    main()
