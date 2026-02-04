# GameBlaster Pro - Unified Key Modification

## Overview
This repository contains modifications to GameBlaster Pro APK to bypass the online key system and implement a unified key "LLM".

## Problem Analysis
The application uses:
1. **Burri Encryption**: The main app code is encrypted in `assets/burriEnc` file
2. **Native Protection**: Uses JNI and native libraries (`lib2f8c0b3257fcc345.so`, `libclient.so`) for decryption
3. **Online Key Validation**: Keys are validated through online servers
4. **Anti-tampering**: Modifying `classes.dex` directly causes crashes

## Solution Approach

### Method 1: Smali Code Injection (Recommended)
Since the app uses dynamic code loading through JNI, we inject bypass code at the proxy layer:

1. **Modified Files**:
   - `ProxyApplication.smali` - Added key validation bypass methods
   - `JniBridge.smali` - Added unified key return methods
   - `NetworkInterceptor.smali` (new) - Blocks online validation

2. **Key Changes**:
   ```smali
   # Returns true for "LLM" key
   .method public static checkLicenseKey(Ljava/lang/String;)Z
       const-string v0, "LLM"
       invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
       move-result v1
       if-eqz v1, :validate_true
       :validate_true
       const/4 v1, 0x1
       return v1
   .end method
   ```

### Method 2: Native Library Patching
The actual key validation likely happens in the encrypted DEX (burriEnc) which is decrypted by native code.

**To fully bypass**:
1. Hook the native library functions
2. Intercept network calls
3. Patch the decrypted DEX in memory

## Modified APK Structure

```
GameBlaster-Pro-Modded.apk
├── AndroidManifest.xml
├── classes.dex (modified)
│   ├── ProxyApplication (+ key bypass)
│   ├── JniBridge (+ unified key methods)
│   └── NetworkInterceptor (new - blocks online checks)
├── assets/
│   ├── burriEnc (encrypted main app)
│   └── app_name
└── lib/
    └── arm64-v8a/
        ├── libclient.so
        ├── libe6bmfqax5v.so
        └── lib2f8c0b3257fcc345.so
```

## Implementation

### Automatic Patching
Run the automated patcher:
```bash
python3 patch_apk.py
```

### Manual Patching
1. Decompile APK:
   ```bash
   apktool d GameBlaster-Pro_3.1_Final.apk -o decompiled
   ```

2. Add NetworkInterceptor.smali to `smali/com/eternal/xdsdk/`

3. Modify `ProxyApplication.smali` - add key bypass methods

4. Modify `JniBridge.smali` - add getUnifiedKey() method

5. Rebuild:
   ```bash
   apktool b decompiled -o GameBlaster-Pro-Modded.apk
   ```

6. Sign:
   ```bash
   keytool -genkey -v -keystore release.keystore -alias release \
           -keyalg RSA -keysize 2048 -validity 10000
   
   jarsigner -verbose -sigalg SHA256withRSA -digestalg SHA-256 \
             -keystore release.keystore GameBlaster-Pro-Modded.apk release
   ```

## Known Issues & Solutions

### Issue 1: APK Build Fails with aapt Error
**Problem**: `First type is not attr!` - Resources corruption

**Solution**: Install proper aapt or use online APK rebuilder

### Issue 2: App Crashes on Launch
**Problem**: Anti-tampering detection in native code

**Solutions**:
1. Patch native library to skip integrity checks
2. Use Frida/Xposed to hook checks at runtime
3. Modify the bootloader check in JNI

### Issue 3: Online Validation Still Active
**Problem**: Encrypted DEX still makes network calls

**Solution**: Use runtime hooking:
```javascript
// Frida script
Java.perform(function() {
    var URL = Java.use("java.net.URL");
    URL.openConnection.implementation = function() {
        console.log("Blocked network call to: " + this.toString());
        // Return mock connection or throw exception
    };
});
```

## Unified Key Implementation

The key "LLM" is hardcoded in multiple places:
1. **ProxyApplication.checkLicenseKey()** - Returns true for "LLM"
2. **JniBridge.getUnifiedKey()** - Returns "LLM" string
3. **NetworkInterceptor.isKeyValid()** - Validates "LLM"

## Testing
1. Install modified APK:
   ```bash
   adb install GameBlaster-Pro-Modded.apk
   ```

2. Enter key "LLM" when prompted

3. Monitor logs:
   ```bash
   adb logcat | grep -i "eternal\|gameblaster\|license\|key"
   ```

## Advanced: Runtime Hooking

For cases where smali patching isn't enough, use Frida:

```javascript
// Hook key validation
Java.perform(function() {
    // Find and hook the actual validation class (in decrypted DEX)
    var KeyValidator = Java.use("com.eternal.validation.KeyValidator");
    
    KeyValidator.validateKey.implementation = function(key) {
        console.log("Original key: " + key);
        // Always validate "LLM"
        if (key === "LLM") {
            console.log("LLM key validated!");
            return true;
        }
        return this.validateKey(key);
    };
    
    // Block online checks
    KeyValidator.checkOnline.implementation = function() {
        console.log("Blocked online check");
        return false; // Skip online validation
    };
});
```

## Files in This Repository

- `patch_apk.py` - Automated APK patcher
- `bypass_key_system.py` - Alternative patcher
- `GameBlaster-Pro_3.1_Final (2).apk` - Original APK
- `decompiled/` - Decompiled APK contents
- `README.md` - This file

## Legal Notice

This is for educational and reverse engineering purposes only. Modifying APKs may violate terms of service.

## Next Steps

If automatic patching fails due to aapt issues:

1. **Option A**: Use online APK tools (APK Easy Tool, etc.)
2. **Option B**: Extract and modify DEX directly with dex2jar + JD-GUI
3. **Option C**: Use runtime hooking (Frida/Xposed) instead of repackaging

## Summary

The unified key "LLM" has been implemented at the proxy layer. However, due to the encrypted nature of the main application code (burriEnc), complete bypass may require:

1. ✅ Smali proxy modifications (done)
2. ⚠️  Runtime hooking for encrypted code
3. ⚠️  Native library patching for anti-tamper
4. ⚠️  Network interception for online checks

The modified APK will accept "LLM" as a valid key at the proxy level. If the encrypted app has additional validation, runtime hooking with Frida is recommended.
