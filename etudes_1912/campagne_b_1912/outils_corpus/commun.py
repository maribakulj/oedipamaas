"""Utilitaires communs de la constitution du corpus de descriptions réelles (campagne B, 19/12/2026).

Python (et non Prolog) : outillage de moisson externe, analyseur de sources tierces (ARCHITECTURE_LANGAGES, § 5),
comme outils/moisson/ du dépôt. Exécuter en `python3 -I`, depuis un dossier qui n'est pas celui des données.
Le User-Agent est générique : aucune information sur le projet ni sur la propriétaire n'est envoyée.
"""
import datetime
import hashlib
import html
import json
import re
import sys
import time
import urllib.error
import urllib.request

AGENT = "corpus-descriptions-recherche/0.1"
GRAINE = 20261219
RACINE = "/home/user/donnees/campagne_b_1912"
RESSOURCES = "/home/user/donnees/ressources"


def maintenant():
    return datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds")


def sha256_fichier(chemin):
    h = hashlib.sha256()
    with open(chemin, "rb") as f:
        for bloc in iter(lambda: f.read(1 << 22), b""):
            h.update(bloc)
    return h.hexdigest()


def obtenir_json(url, essais=6, pause=0.5):
    """GET JSON ; reprise sur erreur (429 : attente plus longue). Renvoie (objet, octets_bruts)."""
    for i in range(essais):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": AGENT, "Accept": "application/json"})
            with urllib.request.urlopen(req, timeout=120) as r:
                brut = r.read()
            time.sleep(pause)
            return json.loads(brut.decode("utf-8")), brut
        except urllib.error.HTTPError as e:
            if e.code in (400, 403, 404):  # refus définitif (ex. pagination trop profonde) : pas de nouvel essai
                raise RuntimeError(f"HTTP {e.code} : {url}")
            attente = 30 * (i + 1) if e.code == 429 else 5 * (i + 1)
            print(f"  HTTP {e.code} ; nouvel essai dans {attente} s", file=sys.stderr)
            time.sleep(attente)
        except Exception as e:  # réseau
            print(f"  {e} ; nouvel essai", file=sys.stderr)
            time.sleep(5 * (i + 1))
    raise RuntimeError("échec définitif : " + url)


def sans_balises(t):
    """Retire le balisage HTML, décode les entités ; ne change aucun mot.
    <br>, </p>, </li>, </blockquote>, </ol> -> saut de ligne ; les autres balises sont retirées sans insérer d'espace ;
    l'espace insécable devient une espace ; les suites d'espaces sont réduites à une ; les lignes vides sont supprimées."""
    t = t or ""
    t = re.sub(r"(?i)<br\s*/?>|</(p|li|blockquote|ol|ul|pre)\s*>", "\n", t)
    t = re.sub(r"<[^>]+>", "", t)
    t = html.unescape(t).replace("\xa0", " ")
    lignes = [re.sub(r"[ \t]+", " ", l).strip() for l in t.split("\n")]
    return "\n".join(l for l in lignes if l)


def a_balisage(t):
    return bool(re.search(r"<[^>]+>", t or ""))


def ecrire_jsonl(chemin, objets):
    with open(chemin, "w", encoding="utf-8") as f:
        for o in objets:
            f.write(json.dumps(o, ensure_ascii=False, sort_keys=True) + "\n")


def lire_jsonl(chemin):
    with open(chemin, encoding="utf-8") as f:
        for l in f:
            yield json.loads(l)
