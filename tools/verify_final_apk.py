import zipfile, sys, os, hashlib
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
apk=r'out/pvz2_4.3.42_offline.apk'
z=zipfile.ZipFile(apk)
needles=[b'logRequestBody', b'reqbodies', b'v437.json', b'readResponseOverride', b'readV437TestPayload', b'resp_']
hits=[]
for zi in z.infolist():
    if zi.filename.endswith('.dex') or zi.filename.endswith('.xml'):
        d=z.read(zi)
        for nd in needles:
            if nd in d:
                hits.append((zi.filename, nd.decode('ascii','replace')))
print('debug residue hits:', hits)
print('apk size:', os.path.getsize(apk))
h=hashlib.sha256(open(apk,'rb').read()).hexdigest()
print('sha256:', h)
print('dex entries:', [zi.filename for zi in z.infolist() if zi.filename.endswith('.dex')])
# show whether INTERNET permission exists in manifest string pool
for zi in z.infolist():
    if zi.filename=='AndroidManifest.xml':
        d=z.read(zi)
        print('has INTERNET string:', b'android.permission.INTERNET' in d)
