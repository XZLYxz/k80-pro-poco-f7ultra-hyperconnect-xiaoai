package de.robv.android.xposed;
public abstract class XC_MethodHook {
 public XC_MethodHook() {}
 protected void beforeHookedMethod(MethodHookParam p) throws Throwable {}
 public static class MethodHookParam { public Object[] args; }
 public class Unhook {}
}
