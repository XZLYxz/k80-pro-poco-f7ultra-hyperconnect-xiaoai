# K80 Pro / POCO F7 Ultra 通信共享与超级小爱

面向刷国际版 HyperOS 的 Redmi K80 Pro（`miro`，系统报告型号 `24122RKC7G`）。实测手机固件为 `OS4.0.3.0.XOMMIXM`。通信共享使用国行小米平板 9 Pro Max（`yingtian`，`OS4.0.16.0.XBMCNXM`）验证。

仓库提供本地构建所需的源码。手机需要已有可用的 Magisk root 和 Vector/LSPosed。构建依赖由使用者取得。

## 通信共享

平板根据小米互联发布的 `PropBuildRegion` 筛选附近设备，且「移动数据」直连只识别含蜂窝能力状态的 v2 或更高版本报文。

| 模块 | Vector 作用域 | 实现 |
| --- | --- | --- |
| `local.interconnect.region` | `com.xiaomi.mi_connect_service/0` | 当前版本的互联库在指定调用点读出 `cn`。补丁检查库的 Build ID、目标指令和导入函数。 |
| `local.interconnect.cellular` | `com.xiaomi.bluetooth/0` | 启用目前固件中已有的 EasyTether 蜂窝路径，按 v2 格式发送系统实际算出的能力和连接状态。检查设备、ROM 和蓝牙扩展 APK 哈希。 |

两台设备仍需登录相同的小米账号并打开蓝牙和 WLAN。若要测试手机蜂窝流量，还需让手机使用蜂窝网络作为默认上游。关闭手机普通热点、让平板暂时断开其他 WLAN，可避免并发连接干扰。连接通过平板控制中心的「移动数据」发起。

### 构建与启用

准备 Python 3、支持 AArch64 Android 目标的 Clang、LLD、Java 和含 Smali 汇编器的 JAR，例如 JADX 的完整 JAR。地区模块使用 ARM64 Android 的 `libc.so`、`libdl.so` 和 `liblog.so` 作为链接输入，可以从目标设备获取。生成的 APK 中只包含本模块的代码。

```sh
python3 tools/build.py region --smali-jar /path/to/jadx-all.jar --link-libs /path/to/android-arm64-link-libs
python3 tools/build.py cellular --smali-jar /path/to/jadx-all.jar
```

通过 `--linker 'zig ld.lld'` 可以使用 Zig 附带的 LLD。产物位于 `build/`。使用 Android Build Tools 的 `apksigner` 给自己的模块签名，再安装到手机。在 Vector 中仅勾选表中对应的目标和用户 0，重启后验证。平板使用原厂系统即可。

诊断时可以检查平板的 EasyTether 日志是否收到 `version: 2` 和 `Celluar tether is onLine`。分享日志前请移除账号、设备标识、网络名称和地址。停用两个 Vector 模块并重启手机可恢复原行为。

## 超级小爱

适配目标为原版超级小爱 `8.2.65.4714`，包名 `com.miui.voiceassist`，SHA-256 已锁定在助手模块脚本中。

- `xiaoai_signature_permissions` v1.5 为官方 APK 恢复此前验证所需的六项签名权限，覆盖活动监听、媒体控制、安全设置、状态栏、状态栏服务和内部系统窗口。
- `local.xiaoai.displayfix` 在 `com.miui.voiceassist/0` 给触发异常的刷新率调用提供有效的显示 Context，其余调用沿用原实现。
- `k80_xiaoai_assistant` v1.1 等待首次解锁，并核对 APK、全部六项权限和显示补丁作用域，随后设置系统默认助手及长按电源键。启动脚本只设置角色和键位。

### 构建与启用

```sh
python3 tools/build.py magisk
python3 tools/build.py display --r8-jar /path/to/r8.jar
```

显示补丁构建还需要带 `javac` 的 JDK，也可通过 `--ecj-jar` 指定 Eclipse Java 编译器。使用自己的密钥签名并安装 `build/display-unsigned.apk`，在 Vector 中只选 `com.miui.voiceassist/0`。在 Magisk 中安装 `build/xiaoai-permissions.zip` 和 `build/xiaoai-assistant.zip`，重启并解锁，再长按电源键验证。

原版小爱 APK 和构建工具需要自行取得。安装权限模块前应核对官方 APK 的来源和哈希。停用助手模块的「操作」会恢复 Google 助手（已安装时）和原电源键映射。权限模块须单独停用，再重启以撤下其权限清单。

## 实测范围

- 通信共享：平板收到了 12 字节 v2 报文，标记蜂窝共享服务上线并建立直连。操作者确认控制中心功能可用。抓到连接时手机默认上游为 Wi-Fi，纯蜂窝上游和模块整机重启后的端到端连接尚未单独验证。
- 超级小爱：适配后实测重启，六项权限、默认助手、语音交互服务和电源键映射均已就绪。操作人员确认长按电源键能弹出小爱并得到语音回复。
- 其他机型、国际版平板、后续 OTA 和长期稳定性仍待验证。

相关源码仓库：[触控模式](https://github.com/XZLYxz/k80-pro-poco-f7ultra-touch-unlock)、[6 GHz Wi-Fi](https://github.com/XZLYxz/k80-pro-poco-f7ultra-6ghz-unlock)、[小米钱包](https://github.com/XZLYxz/k80-pro-poco-f7ultra-xiaomi-wallet)。
