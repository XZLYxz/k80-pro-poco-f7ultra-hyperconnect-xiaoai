"""Encode the small binary Android manifest used by each local Xposed module."""

import struct


ANDROID = 'http://schemas.android.com/apk/res/android'
NONE = 0xffffffff
RESOURCE_IDS = {
    'name': 0x01010003, 'label': 0x01010001, 'value': 0x01010024,
    'minSdkVersion': 0x0101020c, 'targetSdkVersion': 0x01010270,
    'versionCode': 0x0101021b, 'versionName': 0x0101021c,
    'hasCode': 0x0101000c, 'allowBackup': 0x01010280,
}


def manifest(package, label, description):
    strings = []
    nodes = []

    def idx(value):
        if value not in strings:
            strings.append(value)
        return strings.index(value)

    def node_header(kind, size):
        return struct.pack('<HHIII', kind, 16, size, 1, NONE)

    def begin(tag, attrs=()):
        items = []
        for key, value, kind in attrs:
            namespace = NONE if key == 'package' else idx(ANDROID)
            key_id = idx(key)
            raw = idx(value) if kind == 3 else NONE
            data = raw if kind == 3 else value
            items.append(struct.pack('<IIIHBBI', namespace, key_id, raw, 8, 0, kind, data))
        name = idx(tag)
        nodes.append(node_header(0x102, 36 + 20 * len(items))
                     + struct.pack('<IIHHHHHH', NONE, name, 20, 20, len(items), 0, 0, 0)
                     + b''.join(items))

    def end(tag):
        nodes.append(node_header(0x103, 24) + struct.pack('<II', NONE, idx(tag)))

    prefix, uri = idx('android'), idx(ANDROID)
    begin('manifest', [('package', package, 3), ('versionCode', 1, 16), ('versionName', '1.0', 3)])
    begin('uses-sdk', [('minSdkVersion', 26, 16), ('targetSdkVersion', 28, 16)])
    end('uses-sdk')
    begin('application', [('label', label, 3), ('hasCode', 1, 18), ('allowBackup', 0, 18)])
    for name, value, kind in (
        ('xposedmodule', 1, 18), ('xposeddescription', description, 3), ('xposedminversion', 82, 16)
    ):
        begin('meta-data', [('name', name, 3), ('value', value, kind)])
        end('meta-data')
    end('application')
    end('manifest')

    offsets, data = [], bytearray()
    for value in strings:
        encoded = value.encode('ascii')
        if len(encoded) >= 128:
            raise ValueError('Manifest metadata strings must have fewer than 128 ASCII bytes')
        offsets.append(len(data))
        data.extend(bytes([len(encoded)] * 2) + encoded + b'\0')
    data.extend(bytes(-len(data) % 4))
    start = 28 + 4 * len(offsets)
    pool = (struct.pack('<HH6I', 1, 28, start + len(data), len(offsets), 0, 256, start, 0)
            + struct.pack(f'<{len(offsets)}I', *offsets) + data)
    resource_map = struct.pack('<HHI', 0x180, 8, 8 + len(strings) * 4)
    resource_map += b''.join(struct.pack('<I', RESOURCE_IDS.get(value, 0)) for value in strings)
    namespace = struct.pack('<II', prefix, uri)
    body = pool + resource_map + node_header(0x100, 24) + namespace
    body += b''.join(nodes) + node_header(0x101, 24) + namespace
    return struct.pack('<HHI', 3, 8, 8 + len(body)) + body
