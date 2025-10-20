# 💾 Storage Cleanup Guide for Flutter Projects

## ✅ Already Cleaned (You just freed 910 MB!)

- ✅ **build/** folder - 853 MB deleted
- ✅ **.dart_tool/** folder - 59 MB deleted

---

## 🗑️ More Space to Clean

### 1. Emulator Files (~5 GB) ⚠️

**Location:** `C:\Users\[YourName]\.android\avd\`

**Files taking space:**
- `userdata-qemu.img.qcow2` - 3 GB (Emulator saved data)
- `userdata-qemu.img.qcow2` - 2 GB (Another emulator)
- `cache.img.qcow2` - 200 MB (Cache files)
- `snapshots/` folders - 500 MB - 2 GB

**What to do:**
```bash
# Delete emulator snapshots (safe)
# They'll just cold boot next time (bit slower)
cd %USERPROFILE%\.android\avd
# Manually delete "snapshots" folders in each emulator folder
```

**OR:** Delete old emulators you don't use in Android Studio

---

### 2. Pub Cache (~500 MB)

**What:** Downloaded Flutter packages

**Clean with:**
```bash
flutter pub cache clean
```

**Note:** Packages will re-download when needed

---

### 3. Gradle Cache (~1-2 GB)

**Location:** `C:\Users\[YourName]\.gradle\caches\`

**Clean with:**
```bash
# Delete the caches folder
rmdir /s /q "%USERPROFILE%\.gradle\caches"
```

**Note:** Will rebuild on next Android compile

---

## 📊 Quick Size Check Commands

### Check project size:
```powershell
Get-ChildItem -Recurse -File | Measure-Object -Property Length -Sum | ForEach-Object { "{0:N2} MB" -f ($_.Sum / 1MB) }
```

### Check folder sizes:
```bash
flutter clean  # Always safe
```

---

## 🚀 Easy Cleanup Script

**Run this anytime:**
```bash
cleanup_storage.bat
```

This will:
1. Clean Flutter build files
2. Clean pub cache
3. Delete emulator snapshots (optional)
4. Clear Gradle cache (optional)

---

## ⚠️ What NOT to Delete

❌ **lib/** - Your source code!
❌ **android/** - Android configuration
❌ **ios/** - iOS configuration  
❌ **pubspec.yaml** - Dependencies list
❌ **assets/** - Your images, icons
❌ **.git/** - Version control history

---

## 💡 Space Saving Tips

### 1. Regular Maintenance
```bash
# Run this weekly
flutter clean
```

### 2. Delete Old Emulators
- Open Android Studio
- Tools → Device Manager
- Delete emulators you don't use

### 3. Use Release Mode
```bash
# Release builds are smaller
flutter build apk --release
```

### 4. Remove Unused Dependencies
- Check `pubspec.yaml`
- Remove packages you're not using
- Run `flutter pub get`

---

## 📈 Space Usage Reference

| Item | Size | Clean? |
|------|------|--------|
| build/ folder | 500-1000 MB | ✅ Always safe |
| .dart_tool/ | 50-100 MB | ✅ Always safe |
| Emulator snapshots | 500-2000 MB | ✅ Safe |
| Emulator userdata | 2-5 GB | ⚠️ Careful |
| Pub cache | 500-1000 MB | ✅ Safe |
| Gradle cache | 1-2 GB | ✅ Safe |
| Android SDK | 10-30 GB | ❌ Keep |

---

## 🎯 Your Current Status

**Project size:** 7.24 MB ✅ (Was 918 MB)
**Emulator files:** ~5 GB (Can be cleaned)

**Recommendation:**
1. ✅ Project is clean now!
2. 🟡 Consider deleting emulator snapshots (save 2 GB)
3. 🟡 Delete unused emulators (save 3-5 GB each)

---

## 🛠️ Quick Commands

### Clean everything (safe):
```bash
flutter clean
flutter pub cache clean
```

### After cleaning, rebuild:
```bash
flutter pub get
flutter run
```

### Check if app still works:
```bash
flutter doctor
flutter run
```

---

## ❓ FAQ

**Q: Will cleaning break my app?**
A: No! All cleaned files regenerate automatically.

**Q: How often should I clean?**
A: Weekly with `flutter clean`, or when storage is low.

**Q: What's the safest cleanup?**
A: `flutter clean` - 100% safe, always works.

**Q: Can I delete the build folder manually?**
A: Yes, but use `flutter clean` instead.

**Q: Will I lose my code?**
A: No! Your code in `lib/` is never touched.

---

## ✅ Cleanup Checklist

- [x] Run `flutter clean` - **DONE! (910 MB freed)**
- [ ] Delete emulator snapshots (optional)
- [ ] Delete unused emulators (optional)
- [ ] Clean pub cache (optional)
- [ ] Clean Gradle cache (optional)

**Total potential savings: 6-8 GB**
