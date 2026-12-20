"""Écrit les MANIFESTE.json manquants des dossiers bruts (Joconde) et complète ceux d'AIC et de Cleveland avec les comptes de licence.

    python3 -I ecrire_manifestes_brut.py DOSSIER_SEL_JEU

Les licences sont celles lues au moment du téléchargement (19/12/2026) : voir le champ `licence_lue`. Pour Joconde, la licence provient de l'API
de data.gouv.fr (jeu de données 5b448216a3a729752eb11d6f, champ `license` = `lov2`), lue par l'outil de lecture de pages web de la session, et de la
page https://pop.culture.gouv.fr/donnees-ouvertes (réserve sur le droit d'auteur) ; la page de l'ancien hôte data.culture.gouv.fr redirige (301) vers un hôte non joignable
depuis la session.
"""
import collections
import glob
import hashlib
import json
import os
import sys

racine = sys.argv[1]
brut = os.path.join(racine, "brut")

# Joconde
d = os.path.join(brut, "joconde_20261219")
ent = open(os.path.join(d, "entetes_http.txt"), encoding="utf-8").read()
entr = open(os.path.join(d, "entetes_reprise.txt"), encoding="utf-8").read()
def champ(t, nom):
    for l in t.splitlines():
        if l.lower().startswith(nom.lower() + ":"):
            return l.split(":", 1)[1].strip()
sha = open(os.path.join(d, "joconde.csv.sha256")).read().split()[0]
m = {"source": "joconde (POP, base Joconde, collections des musées de France)", "fichier": "joconde.csv", "taille_octets": os.path.getsize(os.path.join(d, "joconde.csv")),
     "sha256": sha, "url": "https://ministere-culture.s3.sbg.io.cloud.ovh.net/POP/joconde.csv", "etag": champ(ent, "ETag"),
     "last_modified": champ(ent, "Last-Modified"), "content_length_annonce": champ(ent, "Content-Length"),
     "debut_telechargement": open(os.path.join(d, "debut_telechargement.txt")).read().strip(),
     "note_transfert": "premier transfert interrompu à 938 520 032 octets (curl 18), repris par requête Range (HTTP 206, même ETag) ; fichier complet vérifié par sa taille et son empreinte",
     "format": "CSV, séparateur | , 68 colonnes, UTF-8", "user_agent": "bibliographie-corpus/1.0", "cle_api": None,
     "jeu_de_donnees": {"hote": "data.gouv.fr", "id": "5b448216a3a729752eb11d6f", "titre": "Collections des musées de France : base Joconde",
                        "ressource": "base-joconde.csv", "licence_lue": "champ license = lov2 (Licence Ouverte v2.0 Etalab) ; extras.dcat.license et extras.dcat.rights = https://www.etalab.gouv.fr/wp-content/uploads/2017/04/ETALAB-Licence-Ouverte-v2.0.pdf",
                        "derniere_modification_lue": "2026-12-16T03:01:56+00:00 (égale au Last-Modified du fichier)", "checksum_declare": "null ; extras.analysis:checksum = 3d7dbee81f8c58810f794ac5465f3c345fa3386a (sans lien établi avec le sha256 ci-dessus)"},
     "reserve_licence": "Page https://pop.culture.gouv.fr/donnees-ouvertes (lue le 19/12/2026) : les informations consultables sur POP sont « pour partie soumises, expressément ou supposément, au droit d'auteur » ; seules les informations publiques téléchargeables sur data.culture.gouv.fr (jeu de données) sont dites librement réutilisables. Licence retenue : Licence Ouverte v2.0 au niveau du jeu de données ; aucune licence par champ n'est publiée. Champ texte utilisé : Description. Le champ Artiste_sous_droits est conservé dans les métadonnées."}
json.dump(m, open(os.path.join(d, "MANIFESTE.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)

# Cleveland : comptes de licence
d = os.path.join(brut, "cleveland_20261219")
c = collections.Counter(); cr = collections.Counter()
for f in sorted(glob.glob(os.path.join(d, "page_*.json"))):
    for x in json.load(open(f, encoding="utf-8"))["data"]:
        c[x.get("share_license_status")] += 1
        cr[str(x.get("copyright"))[:80]] += 1
mc = json.load(open(os.path.join(d, "MANIFESTE.json"), encoding="utf-8"))
mc["licence_lue"] = {"share_license_status_par_valeur": dict(c), "copyright_par_valeur": dict(cr),
                     "texte": "CC0 1.0 : champ share_license_status de chaque notice (valeur CC0 pour toutes les notices rendues avec cc0=1) ; la licence du champ description n'est pas distinguée de celle de la notice"}
mc["ecart_de_compte"] = "total annoncé 42 635, notices lues 42 634 (une notice absente des réponses paginées, non identifiée)"
json.dump(mc, open(os.path.join(d, "MANIFESTE.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("ok", dict(c))
