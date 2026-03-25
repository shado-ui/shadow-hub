#!/bin/bash
set -e

# ============================================================
# setup_llama.sh — Build llama.cpp static libraries for iOS
# Run this on macOS (CI or local) before flutter build ios
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LLAMA_DIR="$SCRIPT_DIR/llama-cpp-src"
BUILD_DIR="$SCRIPT_DIR/llama-cpp-build"
OUTPUT_DIR="$SCRIPT_DIR/llama-lib"
LLAMA_TAG="b4547"  # Pin to a known stable release

echo "=== Setting up llama.cpp for iOS (arm64) ==="

# Skip if already built
if [ -f "$OUTPUT_DIR/lib/libllama-ios.a" ] && [ -f "$OUTPUT_DIR/include/llama.h" ]; then
    echo "✅ llama.cpp already built at $OUTPUT_DIR, skipping."
    exit 0
fi

# 1. Clone llama.cpp
if [ ! -d "$LLAMA_DIR" ]; then
    echo "📥 Cloning llama.cpp ($LLAMA_TAG)..."
    git clone --depth 1 --branch "$LLAMA_TAG" https://github.com/ggerganov/llama.cpp.git "$LLAMA_DIR"
else
    echo "📂 llama.cpp source already exists"
fi

# 2. Build with cmake for iOS arm64
echo "🔨 Building llama.cpp for iOS arm64..."
rm -rf "$BUILD_DIR"
cmake -B "$BUILD_DIR" \
    -DCMAKE_SYSTEM_NAME=iOS \
    -DCMAKE_OSX_ARCHITECTURES=arm64 \
    -DCMAKE_OSX_DEPLOYMENT_TARGET=16.0 \
    -DCMAKE_BUILD_TYPE=Release \
    -DGGML_METAL=OFF \
    -DGGML_ACCELERATE=ON \
    -DBUILD_SHARED_LIBS=OFF \
    -DLLAMA_BUILD_TESTS=OFF \
    -DLLAMA_BUILD_EXAMPLES=OFF \
    -DLLAMA_BUILD_SERVER=OFF \
    "$LLAMA_DIR"

cmake --build "$BUILD_DIR" --config Release -j$(sysctl -n hw.ncpu)

# 3. Collect all static libraries and merge into one
echo "📦 Collecting static libraries..."
mkdir -p "$OUTPUT_DIR/lib" "$OUTPUT_DIR/include"

# Find all .a files produced by the build
STATIC_LIBS=$(find "$BUILD_DIR" -name "*.a" -type f)
echo "Found libraries:"
echo "$STATIC_LIBS"

# Merge into a single fat static library
libtool -static -o "$OUTPUT_DIR/lib/libllama-ios.a" $STATIC_LIBS
echo "✅ Created merged library: libllama-ios.a ($(du -h "$OUTPUT_DIR/lib/libllama-ios.a" | cut -f1))"

# 4. Copy headers
echo "📋 Copying headers..."
cp "$LLAMA_DIR/include/llama.h" "$OUTPUT_DIR/include/"
cp "$LLAMA_DIR/ggml/include/ggml.h" "$OUTPUT_DIR/include/"
cp "$LLAMA_DIR/ggml/include/ggml-alloc.h" "$OUTPUT_DIR/include/"
cp "$LLAMA_DIR/ggml/include/ggml-backend.h" "$OUTPUT_DIR/include/"
cp "$LLAMA_DIR/ggml/include/ggml-cpu.h" "$OUTPUT_DIR/include/" 2>/dev/null || true
cp "$LLAMA_DIR/ggml/include/ggml-metal.h" "$OUTPUT_DIR/include/" 2>/dev/null || true

echo ""
echo "=== ✅ llama.cpp iOS build complete ==="
echo "Library: $OUTPUT_DIR/lib/libllama-ios.a"
echo "Headers: $OUTPUT_DIR/include/"
ls -la "$OUTPUT_DIR/include/"
