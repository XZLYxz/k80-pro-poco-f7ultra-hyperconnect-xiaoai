#include <stddef.h>
#include <stdint.h>

struct dl_info {
    const char *name;
    void *base;
    const char *symbol;
    void *address;
};

extern void *dlsym(void *, const char *);
extern int dladdr(const void *, struct dl_info *);
extern int mprotect(void *, size_t, int);
extern int getpagesize(void);
extern int __android_log_write(int, const char *, const char *);
extern int strcmp(const char *, const char *);
extern int memcmp(const void *, const void *, size_t);
extern size_t strlen(const char *);

typedef void (*library_callback)(const char *, void *);
typedef int (*property_get)(const char *, char *);

static const char region_property[] = "ro.miui.build.region";
static const char library[] = "libmicontinuity.so";
static const char tag[] = "HyperRegionLocal";
static const unsigned char build_id[] = {
    0xc4, 0xa3, 0x04, 0xac, 0x13, 0x30, 0x16, 0x80, 0x55, 0xfe,
    0xf6, 0xf3, 0x50, 0xb9, 0xbc, 0xed, 0x8c, 0x6d, 0x0b, 0x50,
};
static const uintptr_t build_id_offset = 0x2e0;
static const uintptr_t property_literal_offset = 0x17254f;
static const uintptr_t region_return_offset = 0x4e9b6c;
static const uintptr_t property_slot_offset = 0x7fe288;
static uintptr_t library_base;
static property_get stock_property_get;

static int scoped_property_get(const char *name, char *value) {
    const uintptr_t from = (uintptr_t)__builtin_return_address(0);
    if (from == library_base + region_return_offset && name && value
        && strcmp(name, region_property) == 0) {
        value[0] = 'c';
        value[1] = 'n';
        value[2] = '\0';
        __android_log_write(4, tag, "BuildRegion read overridden for Xiaomi continuity");
        return 2;
    }
    return stock_property_get(name, value);
}

static void on_library_loaded(const char *name, void *handle) {
    if (!name || !handle || library_base) return;
    const size_t length = strlen(name);
    if (length < sizeof(library) - 1
        || strcmp(name + length - sizeof(library) + 1, library) != 0) return;

    struct dl_info info;
    const void *anchor = dlsym(handle,
        "Java_com_xiaomi_continuity_identity_DeviceInfoNative_NativeOnDeviceRegionChanged");
    if (!anchor || !dladdr(anchor, &info) || !info.base) return;
    const uintptr_t base = (uintptr_t)info.base;
    if ((uintptr_t)anchor != base + 0x4e9e90
        || memcmp((void *)(base + build_id_offset), build_id, sizeof(build_id)) != 0
        || memcmp((void *)(base + property_literal_offset), region_property, sizeof(region_property)) != 0
        || *(const uint32_t *)(base + region_return_offset - 4) != 0x940a8ead) {
        __android_log_write(5, tag, "Skipped because the native library build changed");
        return;
    }
    property_get *const slot = (property_get *)(base + property_slot_offset);
    const int page_size = getpagesize();
    const property_get original = (property_get)dlsym(NULL, "__system_property_get");
    if (!original || *slot != original || page_size <= 0 || (page_size & (page_size - 1))) {
        __android_log_write(5, tag, "Skipped because the library import did not match");
        return;
    }
    void *const page = (void *)((uintptr_t)slot & ~(uintptr_t)(page_size - 1));
    if (mprotect(page, (size_t)page_size, 3)) {
        __android_log_write(5, tag, "Could not access the library import page");
        return;
    }
    library_base = base;
    stock_property_get = original;
    __atomic_store_n(slot, &scoped_property_get, __ATOMIC_RELEASE);
    if (mprotect(page, (size_t)page_size, 1)) {
        __atomic_store_n(slot, original, __ATOMIC_RELEASE);
        library_base = 0;
        mprotect(page, (size_t)page_size, 1);
        __android_log_write(5, tag, "Rolled back the change to the library import page");
        return;
    }
    __android_log_write(4, tag, "Scoped Xiaomi continuity library import ready");
}

__attribute__((visibility("default"), used))
library_callback native_init(const void *api) {
    (void)api;
    return on_library_loaded;
}
