import zipfile, shutil, sys, os
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED, ZIP_STORED
# Python forces ZIP64 at 2 GB; the ZIP format only requires it above 4 GB.
zipfile.ZIP64_LIMIT = (1 << 32) - 1

orig_path, base_path, asset_path, out_path = sys.argv[1:5]
extra_replacements = {}
for arg in sys.argv[5:]:
    name, host_path = arg.split('=', 1)
    extra_replacements[name] = host_path
skip_meta = {'META-INF/MANIFEST.MF', 'META-INF/RELKEY.SF', 'META-INF/RELKEY.RSA'}
BUFSIZE = 1024 * 1024

def make_zi(name, src_info, compress):
    zi = ZipInfo(name, src_info.date_time)
    zi.compress_type = compress
    zi.external_attr = src_info.external_attr
    zi.internal_attr = src_info.internal_attr
    zi.create_system = src_info.create_system
    zi.comment = src_info.comment
    zi.extra = b''
    return zi

with ZipFile(orig_path) as zo, ZipFile(base_path) as zb, ZipFile(out_path, 'w', allowZip64=False, compression=ZIP_DEFLATED, compresslevel=6) as zout:
    orig_infos = {i.filename: i for i in zo.infolist() if not i.is_dir()}
    base_infos = {i.filename: i for i in zb.infolist() if not i.is_dir()}
    print('orig entries', len(orig_infos), 'base entries', len(base_infos))
    replaced = 0
    copied = 0
    for info in zo.infolist():
        if info.is_dir():
            continue
        name = info.filename
        if name in skip_meta:
            continue
        if name in extra_replacements:
            zi = make_zi(name, info, ZIP_DEFLATED)
            with open(extra_replacements[name], 'rb') as src, zout.open(zi, 'w') as dst:
                shutil.copyfileobj(src, dst, BUFSIZE)
            replaced += 1
        elif name in base_infos:
            bi = base_infos[name]
            compress = ZIP_STORED if name == 'resources.arsc' else ZIP_DEFLATED
            zi = make_zi(name, bi, compress)
            with zb.open(bi, 'r') as src, zout.open(zi, 'w') as dst:
                shutil.copyfileobj(src, dst, BUFSIZE)
            replaced += 1
        elif name == 'assets/twOfflinePay.xml':
            zi = make_zi(name, info, ZIP_DEFLATED)
            with open(asset_path, 'rb') as src, zout.open(zi, 'w') as dst:
                shutil.copyfileobj(src, dst, BUFSIZE)
            replaced += 1
        else:
            zi = make_zi(name, info, info.compress_type)
            with zo.open(info, 'r') as src, zout.open(zi, 'w') as dst:
                shutil.copyfileobj(src, dst, BUFSIZE)
            copied += 1
    added = 0
    for name, bi in base_infos.items():
        if name in orig_infos:
            continue
        compress = ZIP_STORED if name == 'resources.arsc' else ZIP_DEFLATED
        zi = make_zi(name, bi, compress)
        with zb.open(bi, 'r') as src, zout.open(zi, 'w') as dst:
            shutil.copyfileobj(src, dst, BUFSIZE)
        added += 1
    for name, host_path in extra_replacements.items():
        if name in orig_infos:
            continue
        zi = ZipInfo(name, date_time=(2027, 1, 1, 0, 0, 0))
        zi.compress_type = ZIP_DEFLATED
        zi.external_attr = 0o640 << 16
        with open(host_path, 'rb') as src, zout.open(zi, 'w') as dst:
            shutil.copyfileobj(src, dst, BUFSIZE)
        added += 1
    print('replaced', replaced, 'copied', copied, 'added', added)
print('out bytes', os.path.getsize(out_path))
