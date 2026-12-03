package local.xiaoai.displayfix;

import android.content.Context;
import android.content.pm.PackageInfo;
import android.view.Display;
import java.lang.reflect.InvocationTargetException;
import de.robv.android.xposed.IXposedHookLoadPackage;
import de.robv.android.xposed.XC_MethodHook;
import de.robv.android.xposed.XposedBridge;
import de.robv.android.xposed.XposedHelpers;
import de.robv.android.xposed.callbacks.XC_LoadPackage;

public final class Entry implements IXposedHookLoadPackage {
    private static volatile Boolean versionAllowed;
    private static boolean logged;
    @Override public void handleLoadPackage(XC_LoadPackage.LoadPackageParam p) {
        if (!"com.miui.voiceassist".equals(p.packageName)) return;
        try {
            XposedHelpers.findAndHookMethod("d91.k", p.classLoader,
                    "getRefreshRate", Context.class, new XC_MethodHook() {
                @Override protected void beforeHookedMethod(MethodHookParam param) throws Throwable {
                    if (param.args.length != 1 || !(param.args[0] instanceof Context)) return;
                    Context context = (Context) param.args[0];
                    if (!"com.miui.voiceassist".equals(context.getPackageName())) return;
                    if (versionAllowed == null) {
                        PackageInfo info = context.getPackageManager().getPackageInfo("com.miui.voiceassist", 0);
                        versionAllowed = Boolean.valueOf("8.2.65.4714".equals(info.versionName));
                    }
                    if (!versionAllowed.booleanValue()) return;
                    try {
                        Context.class.getMethod("getDisplay").invoke(context);
                        return; // Preserve the original behavior for a valid display Context.
                    } catch (InvocationTargetException e) {
                        if (!(e.getCause() instanceof UnsupportedOperationException)) return;
                    }
                    Object manager = context.getSystemService("display");
                    if (manager == null) return;
                    Object display = Class.forName("android.hardware.display.DisplayManager")
                            .getMethod("getDisplay", int.class).invoke(manager, 0);
                    if (display == null) return;
                    Object visualContext = Context.class.getMethod("createDisplayContext", Display.class)
                            .invoke(context, display);
                    if (!(visualContext instanceof Context)) return;
                    param.args[0] = visualContext; // The original Xiaomi method still executes.
                    if (!logged) {
                        logged = true;
                        XposedBridge.log("XiaoAiDisplayFix: adjusted refresh-rate Context for 8.2.65.4714");
                    }
                }
            });
        } catch (Throwable e) {
            XposedBridge.log("XiaoAiDisplayFix: target not hooked: " + e.getClass().getSimpleName());
        }
    }
}
