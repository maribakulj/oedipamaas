# Écrit MANIFESTE.json pour un dossier de ressources téléchargées (lecture seule des fichiers).
# Usage : python3 -I manifeste.py DOSSIER URLS.tsv   (URLS.tsv : nom<TAB>url<TAB>licence)
import sys, os, json, hashlib, datetime
dossier, urls = sys.argv[1], sys.argv[2]
m = []
for ligne in open(urls, encoding='utf8'):
    nom, url, lic = ligne.rstrip('\n').split('\t')
    p = os.path.join(dossier, nom)
    h = hashlib.sha256(open(p, 'rb').read()).hexdigest()
    m.append(dict(fichier=nom, url=url, licence=lic, sha256=h, octets=os.path.getsize(p)))
json.dump(dict(date_telechargement='2026-12-15', fichiers=m), open(os.path.join(dossier, 'MANIFESTE.json'), 'w'), ensure_ascii=False, indent=1)
