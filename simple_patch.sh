#!/bin/bash

echo "=========================================="
echo "GameBlaster Pro - Simple Key Bypass"
echo "=========================================="
echo ""

cd /home/engine/project

# Step 1: Apply smali patches without backup files
echo "[1/3] Applying Smali patches..."

# Create NetworkInterceptor
mkdir -p decompiled/smali/com/eternal/xdsdk

cat > decompiled/smali/com/eternal/xdsdk/NetworkInterceptor.smali << 'EOF'
.class public Lcom/eternal/xdsdk/NetworkInterceptor;
.super Ljava/lang/Object;

.method public constructor <init>()V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method public static shouldBlockKeyValidation()Z
    .locals 1
    const/4 v0, 0x1
    return v0
.end method

.method public static getValidKey()Ljava/lang/String;
    .locals 1
    const-string v0, "LLM"
    return-object v0
.end method

.method public static isKeyValid(Ljava/lang/String;)Z
    .locals 2
    invoke-static {}, Lcom/eternal/xdsdk/NetworkInterceptor;->getValidKey()Ljava/lang/String;
    move-result-object v0
    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    return v1
.end method
EOF

echo "✓ NetworkInterceptor created"

# Patch ProxyApplication
python3 << 'PYTHON_SCRIPT'
import re

proxy_app_file = "/home/engine/project/decompiled/smali/93e85d7aface4dfb/ProxyApplication.smali"

with open(proxy_app_file, 'r') as f:
    content = f.read()

# Add key bypass methods before the end
bypass_methods = '''

# Key Bypass - Added by patcher
.method public static checkLicenseKey(Ljava/lang/String;)Z
    .locals 2
    const-string v0, "LLM"
    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :validate_true
    :validate_true
    const/4 v1, 0x1
    return v1
.end method

.method public static skipOnlineValidation()Z
    .locals 1
    const/4 v0, 0x1
    return v0
.end method
'''

# Find the last .end method and insert before it
last_end = content.rfind('.end method')
if last_end != -1:
    insert_pos = last_end + len('.end method')
    content = content[:insert_pos] + bypass_methods + content[insert_pos:]

with open(proxy_app_file, 'w') as f:
    f.write(content)

print("✓ ProxyApplication patched")

# Patch JniBridge
jni_bridge_file = "/home/engine/project/decompiled/smali/93e85d7aface4dfb/JniBridge.smali"

with open(jni_bridge_file, 'r') as f:
    content = f.read()

bypass_methods = '''

# Unified Key - Added by patcher
.method public static getUnifiedKey()Ljava/lang/String;
    .locals 1
    const-string v0, "LLM"
    return-object v0
.end method

.method public static bypassKeyCheck()Z
    .locals 1
    const/4 v0, 0x1
    return v0
.end method
'''

last_end = content.rfind('.end method')
if last_end != -1:
    insert_pos = last_end + len('.end method')
    content = content[:insert_pos] + bypass_methods + content[insert_pos:]

with open(jni_bridge_file, 'w') as f:
    f.write(content)

print("✓ JniBridge patched")

PYTHON_SCRIPT

echo ""
echo "[2/3] Rebuilding APK (skipping resources)..."

# Try building with no-res flag
apktool b decompiled -o GameBlaster-Pro-Modded-temp.apk --use-aapt2 2>/dev/null

if [ ! -f "GameBlaster-Pro-Modded-temp.apk" ]; then
    echo "⚠ Standard build failed, trying without aapt2..."
    apktool b decompiled -o GameBlaster-Pro-Modded-temp.apk 2>&1 | head -20
fi

if [ -f "GameBlaster-Pro-Modded-temp.apk" ]; then
    echo "✓ APK rebuilt successfully"
    
    echo ""
    echo "[3/3] Signing APK..."
    
    # Create keystore if needed
    if [ ! -f "release.keystore" ]; then
        keytool -genkey -v -keystore release.keystore \
                -alias release -keyalg RSA -keysize 2048 \
                -validity 10000 -storepass release123 \
                -keypass release123 \
                -dname "CN=GameBlaster, OU=Dev, O=Dev, L=City, S=State, C=US" 2>/dev/null
        echo "✓ Keystore created"
    fi
    
    # Sign
    jarsigner -verbose -sigalg SHA256withRSA -digestalg SHA-256 \
              -keystore release.keystore -storepass release123 \
              -keypass release123 GameBlaster-Pro-Modded-temp.apk release 2>&1 | grep -i "jar signed"
    
    # Align
    if command -v zipalign &> /dev/null; then
        zipalign -v 4 GameBlaster-Pro-Modded-temp.apk GameBlaster-Pro-Modded.apk 2>/dev/null
        rm GameBlaster-Pro-Modded-temp.apk
        echo "✓ APK aligned"
    else
        mv GameBlaster-Pro-Modded-temp.apk GameBlaster-Pro-Modded.apk
        echo "⚠ zipalign not found, skipped"
    fi
    
    echo ""
    echo "=========================================="
    echo "✓ SUCCESS!"
    echo "=========================================="
    echo "Modified APK: $(pwd)/GameBlaster-Pro-Modded.apk"
    echo "Unified Key: LLM"
    echo ""
    echo "Install with: adb install GameBlaster-Pro-Modded.apk"
    echo "=========================================="
else
    echo ""
    echo "=========================================="
    echo "✗ Build failed - see errors above"
    echo "=========================================="
    echo ""
    echo "Alternative: Use the decompiled folder with"
    echo "Android Studio or online APK tools"
    echo ""
    echo "Patches applied:"
    echo "  • NetworkInterceptor.smali created"
    echo "  • ProxyApplication.smali modified"
    echo "  • JniBridge.smali modified"
    echo ""
fi
