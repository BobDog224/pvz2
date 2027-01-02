# 复现构建说明

本仓库不包含 2.5 GB 原版 APK、104 MB 的 `libSrc.so` 原始库、完整 apktool 工程与签名私钥，仅包含改动产物、补丁脚本与文档。要完整重建最终 APK，需要自备：

- 原版目标 APK `baokai_4.3.42_1935_3_dj2.0-4.0.1-1.apk`（`com.popcap.pvz2cthdbk`，4.3.42/1935）；
- apktool 3.0.2（本次使用 `apktool.jar`）；JDK（javac / keytool）；Android build-tools（d8、zipalign、apksigner、aapt）；Python 3（`capstone` 用于 native 补丁脚本，`zstandard` 用于读会话日志非必需）；
- 自备签名 keystore（本仓库不含私钥；原交付包证书 SHA-256 `2083677438ff1192fa687dfc338c682fa9fb38878ceba17188f8fa43f17fb35b`，`CN=PVZ2 Offline`）。

## 1. 反编译原版 APK

```powershell
java -jar apktool.jar d -f -o work/apktool_src <original.apk>
```

## 2. 打 smali / manifest 补丁

两种方式任选其一：

- 直接覆盖：把 `patches/apktool_src/` 下 22 个文件按相同相对路径覆盖进 `work/apktool_src/`（`AndroidManifest.xml` 与 21 个 smali，`patches/apktool_src.diff` 是相对原版的统一 diff 便于审阅）；
- 或从原版工程依次执行脚本（顺序按历史流程，部分脚本依赖 `work/apktool_src` 目录结构）：`apply_offline_patches.py` → `patch_http_response.py` → `patch_http_profile.py` → `patch_fake_online.py` → `patch_final_helper.py`（构建 helper 并注入 `SexyAppActivity`、`AndroidHttpTransaction` 挂钩）→ `patch_final_helper2.py` → `patch_helper_addview.py` → `patch_ptr_field.py`。

注：`patch_initsdk_stub.py` 是最终稳定性修复（若最终包采用）需额外执行的脚本，见下文第 6 节。

## 3. 编译 helper（`classes7.dex`）

`tools/helper_java/com/popcap/pvz2cthddev/OfflineHttpStub.java` 为纯 Java 反射实现，不依赖 android.jar 编译期；用 `javac` 编译（`--release 8` 或兼容版本）后，用 Android build-tools 的 `d8` 将全部 class（含内部类 `OfflineHttpStub$1`）转为 dex：

```powershell
javac -encoding UTF-8 -d work/helper_classes tools/helper_java/com/popcap/pvz2cthddev/OfflineHttpStub.java
d8 --lib <android.jar> --output work/helper_dex work/helper_classes/com/popcap/pvz2cthddev/*.class
copy work/helper_dex/classes.dex work/helper_classes.dex
```

历史上 `patch_final_helper.py` / `patch_final_helper2.py` 的注释与日志保留了实际构建命令；注意 d8 **必须包含全部 class**，否则会缺少 `OfflineHttpStub$1` 导致悬浮条初始化 `NoClassDefFoundError`。

## 4. 组装 base 与替换文件

```powershell
java -jar apktool.jar b work/apktool_src -o work/base_rebuilt_final.apk
python tools/patch_assets.py                      # 生成 work/patched_assets/twOfflinePay.xml（channelClass=BaseProxy）
python tools/patch_force_salt.py                  # work/extracted_libs/libSrc.so -> work/patched_libs/libSrc.so
python tools/make_payfix_lib.py                   # libSrc_payfix.so：0x4ceae44 cbz -> NOP（发奖空指针检查绕过）
python tools/make_cloudfix2_lib.py                # libSrc_cloudfix2.so（v3）：0x2363cd8、0x2364b68 -> NOP（跳过云端清钻/清植物）
# 若采用最终稳定性修复（跳过 TwOfflineSDK 初始化），再执行：python tools/make_stab_lib.py（见第 6 节）
python tools/assemble_apk.py <original.apk> work/base_rebuilt_final.apk work/patched_assets/twOfflinePay.xml work/assembled.apk "lib/arm64-v8a/libSrc.so=work/patched_libs/libSrc_cloudfix2.so" "classes7.dex=work/helper_classes.dex"
zipalign -f -p 4 work/assembled.apk work/aligned.apk
apksigner sign --ks <keystore> --ks-key-alias <alias> --out out/pvz2_4.3.42_offline.apk work/aligned.apk
```

说明：`work/extracted_libs/libSrc.so` 与 `work/assets/twOfflinePay.xml` 需从原版 APK 解包得到（`assets/twOfflinePay.xml`、`lib/arm64-v8a/libSrc.so`）。`patch_assets.py` 读取 `work/assets/twOfflinePay.xml`；若目录不存在请自行从原版 APK 提取。

## 5. 验证

```powershell
apksigner verify --verbose --print-certs out/pvz2_4.3.42_offline.apk
aapt dump badging out/pvz2_4.3.42_offline.apk | findstr /i "package: uses-permission"
zipalign -c -p 4 out/pvz2_4.3.42_offline.apk
certutil -hashfile out/pvz2_4.3.42_offline.apk SHA256
```

安装（MuMu/模拟器或真机，不要先卸载）：

```powershell
adb install -r -t --bypass-low-target-sdk-block out/pvz2_4.3.42_offline.apk
```

## 6. 稳定性修复（Native_SDKInitEnd 崩溃，按最终方案）

- 症状：部分冷启动在 `TWPurchase.Native_SDKInitEnd` 报 `Scudo ERROR: invalid chunk state when deallocating address ...` → SIGABRT；删除 `TW_OFFLINE_RECORD` 数据库无效（`databases/` 为空仍复现）。
- 实验 A（`tools/make_stab_lib.py`）：把 `libSrc.so` 的 `0x4cffdc0`（`Native_SDKInitEnd`）改为 `ret`。崩溃率由约 2/3 降到约 1/6，但崩溃点转移到 `SDKLoginStartHook` 之后，说明根因在 TwOfflineSDK 初始化/登录回调链。
- 实验 B / 最终方案（`tools/patch_initsdk_stub.py`）：在 smali 中把 `TWPurchase.InitializeSDK(String)` 入口改为 `return-void`，保留 `TWPurchase` 单例、`mNativeDriverPtr` 与 `FirePaymentComplete` 直通购买路径；不启动 TwOfflineSDK 的 init/login 回调链。
- 构建时用对应版本的 `libSrc`（若采用 A）与 smali（若采用 B）重新执行第 2–4 节。最终采用方案与验收结果见 `docs/acceptance-report.md` 与 README。


## 7. v3 云同步清档修复（必打）

- 现象：v2 每次「启动→开始游戏→确定→进地图」把本地 `g` 清零、植物 `p` 清空（金币/进度不变）；v2 的 at_0204 备份 `p=[]` 由此而来。
- 根因：V316（`S2C_ICloud_GetPlayerInfo`）成功回调应用空云端数据：`0x2363cd8` 调 `0x25543a0`（内部按 `p.g1` 调 SetGems）清钻石；`0x2364b68` 调 `0x25810dc(player, pl)` 用空植物列表覆盖本地。
- 修复：`tools/make_cloudfix2_lib.py` 把 `0x2363cd8`、`0x2364b68` 两处 BL 改为 NOP（`1f2003d5`）；保留 V316 成功流程（可正常进图），本地钻石/植物不再被覆盖。helper 的 V316 正常成功响应即可。
- 不要改 `GetNetworkStatus=2`：实测改成 0 会弹离线提示且点开始被拦回标题，无法进游戏；V316 外层 `r=1` 虽保数据但点确定退回标题；V205 `m/s=true` 弹本地/云端对比且选本地后仍会发 V316 清档——均弃用。
- helper 最终版必须移除 override 读取（`tools/cleanup_helper_final.py` 清理 `readOverride`/`OVERRIDE_DIR`/`ERR:` 等）；最终 dex 不应含 `stub_override`。
- 构建顺序：`patch_force_salt.py` → `make_payfix_lib.py` → `make_cloudfix2_lib.py` → 用 `libSrc_cloudfix2.so` 组装；`patch_initsdk_stub.py` 等稳定性实验脚本仅作记录，不要用于最终包。
- 最终 APK：大小 2,509,235,106；SHA-256 `f9cbf6590056fb9008dd255d8fd8c525473cf5f7a8896e33591783b9b9aa5fff`；包内 helper SHA `569aee85…`、libSrc SHA `f655faf8…`。
