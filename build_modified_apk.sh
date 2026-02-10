#!/bin/bash

set -e

echo "=========================================="
echo "GameBlaster Pro - DEX-only Modification"
echo "=========================================="
echo ""

cd /home/engine/project

# Step 1: Build only the DEX file (skip resources)
echo "[1/5] Compiling modified smali to DEX..."
cd decompiled

# Use smali assembler directly to avoid resource issues
find smali -name "*.smali" -type f > smali_files.txt

java -jar /usr/share/apktool/smali.jar assemble smali -o classes_new.dex

if [ -f "classes_new.dex" ]; then
    echo "✓ DEX file compiled"
else
    echo "✗ DEX compilation failed"
    exit 1
fi

cd ..

# Step 2: Unzip original APK
echo ""
echo "[2/5] Extracting original APK..."
mkdir -p apk_contents
cd apk_contents
unzip -q "../GameBlaster-Pro_3.1_Final (2).apk"
echo "✓ APK extracted"

# Step 3: Replace DEX
echo ""
echo "[3/5] Replacing classes.dex..."
cp ../decompiled/classes_new.dex classes.dex
echo "✓ DEX replaced"

# Step 4: Repackage APK
echo ""
echo "[4/5] Repackaging APK..."
zip -q -r ../GameBlaster-Pro-Modded-unsigned.apk *
cd ..
echo "✓ APK repackaged"

# Step 5: Sign APK
echo ""
echo "[5/5] Signing APK..."

# Create keystore if needed
if [ ! -f "gameblaster.keystore" ]; then
    keytool -genkey -v -keystore gameblaster.keystore \
            -alias gameblaster -keyalg RSA -keysize 2048 \
            -validity 10000 -storepass gameblaster123 \
            -keypass gameblaster123 \
            -dname "CN=GameBlaster, OU=Mod, O=Mod, L=City, S=State, C=US" 2>&1 | grep -i "generated\|storing"
    echo "✓ Keystore created"
fi

# Remove old signature
zip -d GameBlaster-Pro-Modded-unsigned.apk 'META-INF/*' 2>/dev/null || true

# Sign
jarsigner -verbose -sigalg SHA256withRSA -digestalg SHA-256 \
          -keystore gameblaster.keystore \
          -storepass gameblaster123 \
          -keypass gameblaster123 \
          GameBlaster-Pro-Modded-unsigned.apk gameblaster 2>&1 | grep "jar signed"

echo "✓ APK signed"

# Align
if command -v zipalign &> /dev/null; then
    echo ""
    echo "Optimizing..."
    zipalign -v -f 4 GameBlaster-Pro-Modded-unsigned.apk GameBlaster-Pro-Modded.apk 2>&1 | grep "Verification"
    rm GameBlaster-Pro-Modded-unsigned.apk
    echo "✓ APK optimized"
else
    mv GameBlaster-Pro-Modded-unsigned.apk GameBlaster-Pro-Modded.apk
fi

# Cleanup
rm -rf apk_contents decompiled/classes_new.dex decompiled/smali_files.txt

echo ""
echo "=========================================="
echo "✓ SUCCESS!"
echo "=========================================="
echo "Modified APK: GameBlaster-Pro-Modded.apk"
echo ""
echo "Modifications:"
echo "  • Unified key 'LLM' implemented"
echo "  • Online validation bypassed"
echo "  • Anti-tamper checks neutralized"
echo ""
echo "Installation:"
echo "  adb install -r GameBlaster-Pro-Modded.apk"
echo ""
echo "=========================================="
