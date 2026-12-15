"""Construit un MANIFESTE.json par dossier de ressource téléchargée (étude de licences O5/O6/D7).
Usage : python3 -I manifestes.py   (aucun argument ; les entrées sont écrites en dur ci-dessous)
Les fichiers ne sont jamais interprétés : seules les empreintes et les tailles sont calculées."""
import hashlib, json, os, shutil, sys
RACINE = "/home/user/donnees/ressources"
DATE = "2026-12-15"
ENTREES = [
 ("dbnary_statistiques_en_fr_20261214", None, [
   ("en_dbnary_statistics.ttl.bz2", "https://kaiko.getalp.org/static/ontolex/latest/en_dbnary_statistics.ttl.bz2"),
   ("fr_dbnary_statistics.ttl.bz2", "https://kaiko.getalp.org/static/ontolex/latest/fr_dbnary_statistics.ttl.bz2"),
   ("en_dbnary_statistics.ttl", "décompressé localement (bunzip2 -k) à partir du .bz2 du même dossier"),
   ("fr_dbnary_statistics.ttl", "décompressé localement (bunzip2 -k) à partir du .bz2 du même dossier")],
  "Statistiques de DBnary (dump Wiktionnaire 20261201), éditions anglaise et française. Licence annoncée par le site : CC BY-SA 4.0 ; métadonnées Zenodo : CC BY 4.0 (discordance, voir l'étude)."),
 ("omw_wikt_cldr_fra_20261215", None, [
   ("wn-wikt-fra.tab", "https://raw.githubusercontent.com/omwn/omw-data/main/wns/wikt/wn-wikt-fra.tab"),
   ("LICENSE", "https://raw.githubusercontent.com/omwn/omw-data/main/wns/wikt/LICENSE"),
   ("citation.bib", "https://raw.githubusercontent.com/omwn/omw-data/main/wns/wikt/citation.bib")],
  "Lemmes français liés à des synsets, extraits automatiquement du Wiktionnaire (OMW, répertoire wns/wikt). En-tête : CC BY-SA ; LICENSE : CC BY-SA 3.0 Unported et GFDL."),
]
SIMPLES = [
 ("omw_data_index_toml_20261215", "index.toml", "/tmp/lic_w3/index.toml", "https://raw.githubusercontent.com/omwn/omw-data/main/index.toml",
  "Index des paquets d'OMW (licence, étiquette, langue de chaque wordnet). Fichier de description : aucune licence propre déclarée."),
 ("omw_fra_licence_cecill_c_20261215", "LICENSE.html", "/tmp/lic_w3/cecill.html", "https://raw.githubusercontent.com/omwn/omw-data/main/wns/fra/LICENSE",
  "Texte de la CeCILL-C (version 1) joint à WOLF dans omw-data."),
 ("cc_by_sa_4_0_legalcode_20261215", "legalcode_by-sa-4.0.html", "/tmp/lic_w1/bysa4.html", "https://creativecommons.org/licenses/by-sa/4.0/legalcode.en",
  "Texte officiel de CC BY-SA 4.0."),
 ("cc_by_sa_3_0_legalcode_20261215", "legalcode_by-sa-3.0.html", "/tmp/lic_w4/bysa3.html", "https://creativecommons.org/licenses/by-sa/3.0/legalcode",
  "Texte officiel de CC BY-SA 3.0 Unported."),
 ("wonef_gwc2014_20261215", "W14-0105.pdf", "/tmp/lic_w2/wonef.pdf", "https://aclanthology.org/W14-0105.pdf",
  "Pradet, de Chalendar, Baguenier Desormeaux, GWC 2014 (article). Droits : ACL Anthology."),
 ("wonef_taln2013_20261215", "F13-1006.pdf", "/tmp/lic_w2/taln.pdf", "https://aclanthology.org/F13-1006.pdf",
  "Pradet, Baguenier-Desormeaux, de Chalendar, Danlos, TALN 2013 (article)."),
 ("ivir_sharealike_ml_20261215", "Share-Alike-and-ML.pdf", "/tmp/lic_w2/sa.pdf", "https://ivir.nl/publicaties/download/Share-Alike-and-ML.pdf",
  "Szkalej et Senftleben, IViR, 12/06/2024 (rapport, CC BY 4.0 selon sa page de titre)."),
]
def sha(p):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""): h.update(b)
    return h.hexdigest()
def ecrire(dossier, fichiers, note):
    d = os.path.join(RACINE, dossier)
    m = {"dossier": dossier, "date_recuperation": DATE, "note": note, "statut": "donnée non fiable, jamais exécutée ; lue en texte",
         "fichiers": [{"nom": n, "source": s, "sha256": sha(os.path.join(d, n)), "octets": os.path.getsize(os.path.join(d, n))} for n, s in fichiers]}
    with open(os.path.join(d, "MANIFESTE.json"), "w", encoding="utf-8") as f:
        json.dump(m, f, ensure_ascii=False, indent=1)
for dossier, _, fichiers, note in ENTREES:
    ecrire(dossier, fichiers, note)
for dossier, nom, src, url, note in SIMPLES:
    d = os.path.join(RACINE, dossier)
    os.makedirs(d, exist_ok=False)
    shutil.copy2(src, os.path.join(d, nom))
    ecrire(dossier, [(nom, url)], note)
print("ok")
