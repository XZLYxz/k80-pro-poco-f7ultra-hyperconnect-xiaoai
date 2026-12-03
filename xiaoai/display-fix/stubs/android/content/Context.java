package android.content;
public abstract class Context {
 public abstract String getPackageName();
 public abstract Object getSystemService(String name);
 public abstract android.content.pm.PackageManager getPackageManager();
}
