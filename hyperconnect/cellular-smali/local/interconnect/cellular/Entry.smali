.class public final Llocal/interconnect/cellular/Entry;
.super Ljava/lang/Object;
.implements Lde/robv/android/xposed/IXposedHookLoadPackage;

.method public constructor <init>()V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method public handleLoadPackage(Lde/robv/android/xposed/callbacks/XC_LoadPackage$LoadPackageParam;)V
    .locals 9
    const/4 v5, 0x0
    const/4 v6, 0x0
    const/4 v7, 0x0
    :try_start
    const-string v0, "com.xiaomi.bluetooth"
    iget-object v1, p1, Lde/robv/android/xposed/callbacks/XC_LoadPackage$LoadPackageParam;->packageName:Ljava/lang/String;
    invoke-virtual {v0,v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :done
    iget-object v1, p1, Lde/robv/android/xposed/callbacks/XC_LoadPackage$LoadPackageParam;->processName:Ljava/lang/String;
    invoke-virtual {v0,v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :done
    const-string v0, "miro"
    sget-object v1, Landroid/os/Build;->DEVICE:Ljava/lang/String;
    invoke-virtual {v0,v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :done
    const-string v0, "24122RKC7G"
    sget-object v1, Landroid/os/Build;->MODEL:Ljava/lang/String;
    invoke-virtual {v0,v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :done
    const-string v0, "OS4.0.3.0.XOMMIXM"
    sget-object v1, Landroid/os/Build$VERSION;->INCREMENTAL:Ljava/lang/String;
    invoke-virtual {v0,v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :done
    invoke-static {}, Llocal/interconnect/cellular/Entry;->apkMatches()Z
    move-result v1
    if-eqz v1, :hash_changed

    iget-object v0, p1, Lde/robv/android/xposed/callbacks/XC_LoadPackage$LoadPackageParam;->classLoader:Ljava/lang/ClassLoader;
    const-string v1, "com.android.bluetooth.ble.app.easytether.EasyTetherUtils"
    invoke-static {v1,v0}, Lde/robv/android/xposed/XposedHelpers;->findClass(Ljava/lang/String;Ljava/lang/ClassLoader;)Ljava/lang/Class;
    move-result-object v1
    const-string v2, "com.android.bluetooth.ble.app.easytether.EasyTetherCoreManager"
    invoke-static {v2,v0}, Lde/robv/android/xposed/XposedHelpers;->findClass(Ljava/lang/String;Ljava/lang/ClassLoader;)Ljava/lang/Class;
    move-result-object v2
    const-string v3, "com.android.bluetooth.ble.app.easytether.EasyTetherUtils$EASY_TETHER_PHONE_NETWORK_CAP"
    invoke-static {v3,v0}, Lde/robv/android/xposed/XposedHelpers;->findClass(Ljava/lang/String;Ljava/lang/ClassLoader;)Ljava/lang/Class;
    move-result-object v3

    const/4 v4, 0x6
    new-array v4, v4, [Ljava/lang/Class;
    sget-object v8, Ljava/lang/Byte;->TYPE:Ljava/lang/Class;
    invoke-static {v4,v8}, Ljava/util/Arrays;->fill([Ljava/lang/Object;Ljava/lang/Object;)V
    const-string v8, "prepareRSPWithServiceInfo"
    invoke-virtual {v1,v8,v4}, Ljava/lang/Class;->getDeclaredMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v4
    new-instance v8, Llocal/interconnect/cellular/ServicePacket;
    invoke-direct {v8}, Llocal/interconnect/cellular/ServicePacket;-><init>()V
    invoke-static {v4,v8}, Lde/robv/android/xposed/XposedBridge;->hookMethod(Ljava/lang/reflect/Member;Lde/robv/android/xposed/XC_MethodHook;)Lde/robv/android/xposed/XC_MethodHook$Unhook;
    move-result-object v5

    sget-object v8, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;
    filled-new-array {v3,v8}, [Ljava/lang/Class;
    move-result-object v4
    const-string v8, "prepareRSPWithPhoneNetworkCap"
    invoke-virtual {v1,v8,v4}, Ljava/lang/Class;->getDeclaredMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v4
    new-instance v8, Llocal/interconnect/cellular/NetworkPacket;
    invoke-direct {v8}, Llocal/interconnect/cellular/NetworkPacket;-><init>()V
    invoke-static {v4,v8}, Lde/robv/android/xposed/XposedBridge;->hookMethod(Ljava/lang/reflect/Member;Lde/robv/android/xposed/XC_MethodHook;)Lde/robv/android/xposed/XC_MethodHook$Unhook;
    move-result-object v6

    const/4 v4, 0x0
    new-array v4, v4, [Ljava/lang/Class;
    const-string v8, "checkIsSupportCelluarShared"
    invoke-virtual {v2,v8,v4}, Ljava/lang/Class;->getDeclaredMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v4
    sget-object v8, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;
    invoke-static {v8}, Lde/robv/android/xposed/XC_MethodReplacement;->returnConstant(Ljava/lang/Object;)Lde/robv/android/xposed/XC_MethodReplacement;
    move-result-object v8
    invoke-static {v4,v8}, Lde/robv/android/xposed/XposedBridge;->hookMethod(Ljava/lang/reflect/Member;Lde/robv/android/xposed/XC_MethodHook;)Lde/robv/android/xposed/XC_MethodHook$Unhook;
    move-result-object v7
    const-string v0, "HyperCellularLocal: v2 capability and packet hooks installed"
    invoke-static {v0}, Lde/robv/android/xposed/XposedBridge;->log(Ljava/lang/String;)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :failed
    goto :done
    :hash_changed
    const-string v0, "HyperCellularLocal: Bluetooth extension fingerprint changed; skipped"
    invoke-static {v0}, Lde/robv/android/xposed/XposedBridge;->log(Ljava/lang/String;)V
    :done
    return-void
    :failed
    move-exception v0
    if-eqz v7, :no_capability
    invoke-virtual {v7}, Lde/robv/android/xposed/XC_MethodHook$Unhook;->unhook()V
    :no_capability
    if-eqz v6, :no_query
    invoke-virtual {v6}, Lde/robv/android/xposed/XC_MethodHook$Unhook;->unhook()V
    :no_query
    if-eqz v5, :no_service
    invoke-virtual {v5}, Lde/robv/android/xposed/XC_MethodHook$Unhook;->unhook()V
    :no_service
    invoke-static {v0}, Lde/robv/android/xposed/XposedBridge;->log(Ljava/lang/Throwable;)V
    return-void
.end method

.method private static apkMatches()Z
    .locals 5
    const-string v0, "SHA-256"
    invoke-static {v0}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;
    move-result-object v0
    new-instance v1, Ljava/io/FileInputStream;
    const-string v2, "/system_ext/app/BluetoothExtension/BluetoothExtension.apk"
    invoke-direct {v1,v2}, Ljava/io/FileInputStream;-><init>(Ljava/lang/String;)V
    :try_start
    const v2, 0x10000
    new-array v2, v2, [B
    const/4 v4, 0x0
    :read
    invoke-virtual {v1,v2}, Ljava/io/FileInputStream;->read([B)I
    move-result v3
    if-ltz v3, :eof
    invoke-virtual {v0,v2,v4,v3}, Ljava/security/MessageDigest;->update([BII)V
    goto :read
    :eof
    :try_end
    .catchall {:try_start .. :try_end} :close
    invoke-virtual {v1}, Ljava/io/FileInputStream;->close()V
    invoke-virtual {v0}, Ljava/security/MessageDigest;->digest()[B
    move-result-object v0
    const/16 v1, 0x20
    new-array v1, v1, [B
    fill-array-data v1, :expected
    invoke-static {v0,v1}, Ljava/util/Arrays;->equals([B[B)Z
    move-result v0
    return v0
    :close
    move-exception v0
    invoke-virtual {v1}, Ljava/io/FileInputStream;->close()V
    throw v0
    :expected
    .array-data 1
        0xfft 0xdft 0xaft 0x8bt 0x4dt 0x47t 0xe1t 0x39t
        0x28t 0x80t 0x00t 0xf8t 0x1ct 0x20t 0x6dt 0xa1t
        0x3ct 0x8dt 0xa4t 0x9bt 0x79t 0xb8t 0xadt 0xe9t
        0x45t 0x0ft 0x46t 0xb6t 0x2dt 0xact 0x99t 0x03t
    .end array-data
.end method
