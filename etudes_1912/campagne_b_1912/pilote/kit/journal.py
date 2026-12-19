#!/usr/bin/env python3
"""Journal de relecture : en ajout seul, chaîné par empreintes SHA-256 (PROCEDURE_RELECTURE.md, § 7.1 ; modèle : `ajout(Numero,
EmpreinteEtatPrecedent, Ajouts, Empreinte)` de oedipamaas/k/format_k.pl).

Usage (depuis le dossier du kit ; `python3 -I`) :
    journal.py ajouter  --relecteur H1 --fiche ../fiches/fiche_P-1_v1.md --duree 85 --action seance [--date 2026-12-21T09:30:00Z]
    journal.py verifier [--fiches ../fiches]
    journal.py lister

Fichiers (à côté du script, ou `--journal CHEMIN`) : `journal.tsv` (une ligne par ajout) et `journal.ancre` (le numéro et l'empreinte de
chaque ajout, en ajout seul aussi : une troncature du journal se voit).

Colonnes de `journal.tsv` :
    numero  date  relecteur  famille  version  duree_min  action  empreinte_fiche  empreinte_precedente  empreinte
  - date : ISO 8601 UTC (AAAA-MM-JJThh:mm:ssZ) ; par défaut l'heure du poste ;
  - relecteur : le code (H1, H2…) ; famille et version : tirés du nom du fichier `fiche_<famille>_v<n>.md` ;
  - duree_min : minutes entières (de la séance, ou de l'acte) ;
  - action : ouverture | seance | signature | seconde_lecture | desaccord | retrait
    (« seance » s'ajoute aux cinq actions du § 7.1 pour consigner chaque séance de travail : voir CONSIGNE_PILOTE.md) ;
  - empreinte_fiche : SHA-256 du fichier de la fiche à cet instant ;
  - empreinte : SHA-256 de « empreinte_precedente \\n numero TAB date TAB … TAB empreinte_fiche » ; la première empreinte précédente est 64 zéros.

Ce que le programme garantit :
  - il n'ouvre le journal qu'en ajout ; il ne propose aucune commande pour modifier ou supprimer une ligne ;
  - avant chaque ajout, il vérifie toute la chaîne : si une ligne passée a été altérée, il REFUSE d'ajouter (code de sortie 3) ;
  - `verifier` rend 0 si la chaîne, l'ancre et (avec --fiches) les fiches signées sont intacts, 3 sinon ;
  - une fiche signée (action « signature ») ne doit plus changer : `verifier --fiches` compare son empreinte à celle de la signature ;
    une correction est une nouvelle version (`_v2`), jamais une modification sur place.
Limite : un journal ET son ancre réécrits ensemble, en entier, de façon cohérente ne se détectent pas ; garder l'empreinte de tête
(affichée à chaque ajout) hors du dossier.
"""
import fcntl
import hashlib
import os
import re
import sys
import time

COLONNES = ["numero", "date", "relecteur", "famille", "version", "duree_min", "action",
            "empreinte_fiche", "empreinte_precedente", "empreinte"]
ACTIONS = ("ouverture", "seance", "signature", "seconde_lecture", "desaccord", "retrait")
ZERO = "0" * 64
_DATE = re.compile(r"^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$")
_FICHE = re.compile(r"^fiche_(?P<famille>.+)_v(?P<version>\d+)\.md$")
_CODE = re.compile(r"^[A-Za-z0-9_-]+$")
_HEX = re.compile(r"^[0-9a-f]{64}$")

DEFAUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "journal.tsv")


class Refus(Exception):
    """Une réécriture, une chaîne altérée ou une entrée invalide : rien n'est écrit."""


def sha256_fichier(chemin):
    h = hashlib.sha256()
    with open(chemin, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""):
            h.update(b)
    return h.hexdigest()


def empreinte(precedente, champs):
    """champs : numero .. empreinte_fiche (8 chaînes)."""
    return hashlib.sha256((precedente + "\n" + "\t".join(champs)).encode("utf-8")).hexdigest()


def _ancre_de(journal):
    return os.path.splitext(journal)[0] + ".ancre"


def lire(journal):
    """Rend la liste des lignes (listes de 10 champs). Lève Refus si le fichier n'a pas la forme attendue."""
    if not os.path.exists(journal):
        raise Refus(f"journal absent : {journal}")
    with open(journal, encoding="utf-8", newline="") as f:
        texte = f.read()
    if texte == "":
        raise Refus("journal vide (sans même l'en-tête)")
    if not texte.endswith("\n"):
        raise Refus("dernière ligne sans fin de ligne (ajout interrompu ou fichier altéré)")
    lignes = texte.split("\n")[:-1]
    if lignes[0].split("\t") != COLONNES:
        raise Refus("en-tête du journal différent des colonnes attendues")
    out = []
    for i, l in enumerate(lignes[1:], start=2):
        c = l.split("\t")
        if len(c) != len(COLONNES):
            raise Refus(f"ligne {i} : {len(c)} colonnes au lieu de {len(COLONNES)}")
        out.append(c)
    return out


def verifier_chaine(lignes):
    """Rend la liste des anomalies (vide si la chaîne est intacte)."""
    anomalies, prec = [], ZERO
    for i, c in enumerate(lignes, start=1):
        d = dict(zip(COLONNES, c))
        if d["numero"] != str(i):
            anomalies.append(f"ligne {i} : numéro {d['numero']!r} au lieu de {i} (ligne insérée, retirée ou réordonnée)")
        if d["empreinte_precedente"] != prec:
            anomalies.append(f"ligne {i} : empreinte précédente différente de l'empreinte de la ligne {i-1}")
        attendu = empreinte(d["empreinte_precedente"], c[:8])
        if d["empreinte"] != attendu:
            anomalies.append(f"ligne {i} : l'empreinte ne correspond pas au contenu de la ligne (ligne altérée)")
        prec = d["empreinte"]
    return anomalies


def lire_ancre(journal):
    chemin = _ancre_de(journal)
    if not os.path.exists(chemin):
        raise Refus(f"ancre absente : {chemin}")
    with open(chemin, encoding="utf-8", newline="") as f:
        texte = f.read()
    if texte and not texte.endswith("\n"):
        raise Refus("ancre : dernière ligne sans fin de ligne")
    out = []
    for i, l in enumerate(texte.split("\n")[:-1], start=1):
        c = l.split("\t")
        if len(c) != 2:
            raise Refus(f"ancre ligne {i} mal formée")
        out.append((c[0], c[1]))
    return out


def verifier_ancre(lignes, ancre):
    """L'ancre doit être le début exact de la chaîne ; elle peut avoir UNE ligne de moins (ajout interrompu entre les deux écritures)."""
    a = []
    chaine = [(c[0], c[9]) for c in lignes]
    if len(ancre) > len(chaine):
        a.append(f"ancre : {len(ancre)} lignes pour {len(chaine)} dans le journal (journal tronqué)")
    elif len(chaine) - len(ancre) > 1:
        a.append(f"ancre : {len(ancre)} lignes pour {len(chaine)} dans le journal (ancre en retard de plus d'une ligne)")
    for i, (x, y) in enumerate(zip(chaine, ancre), start=1):
        if x != y:
            a.append(f"ancre ligne {i} : différente de la ligne du journal")
    return a


def verifier_fiches(lignes, dossier):
    """Une fiche signée ne change plus : l'empreinte du fichier doit être celle de sa dernière signature."""
    a, signees = [], {}
    for c in lignes:
        d = dict(zip(COLONNES, c))
        if d["action"] == "signature":
            signees[(d["famille"], d["version"])] = d["empreinte_fiche"]
    for (fam, ver), h in sorted(signees.items()):
        chemin = os.path.join(dossier, f"fiche_{fam}_v{ver}.md")
        if not os.path.exists(chemin):
            a.append(f"fiche signée absente : {chemin}")
        elif sha256_fichier(chemin) != h:
            a.append(f"fiche signée modifiée sur place : {chemin} (une correction est une nouvelle version)")
    return a


def verifier(journal, dossier_fiches=None):
    lignes = lire(journal)
    anomalies = verifier_chaine(lignes)
    anomalies += verifier_ancre(lignes, lire_ancre(journal))
    if dossier_fiches:
        anomalies += verifier_fiches(lignes, dossier_fiches)
    return anomalies


def _fsync_ajout(chemin, texte):
    fd = os.open(chemin, os.O_WRONLY | os.O_APPEND)   # ajout seul : jamais d'écriture à une position choisie
    try:
        os.write(fd, texte.encode("utf-8"))
        os.fsync(fd)
    finally:
        os.close(fd)


def ajouter(journal, relecteur, fiche, duree_min, action, date=None, numero=None):
    """Ajoute UNE ligne. Rend la ligne ajoutée. Lève Refus sans rien écrire si l'entrée est invalide, si la chaîne est altérée,
    ou si `numero` est donné et n'est pas le numéro suivant (tentative d'écraser ou d'insérer une ligne passée)."""
    if action not in ACTIONS:
        raise Refus(f"action inconnue : {action!r} (attendu : {', '.join(ACTIONS)})")
    if not _CODE.match(relecteur or ""):
        raise Refus(f"code de relecteur invalide : {relecteur!r}")
    m = _FICHE.match(os.path.basename(fiche))
    if not m:
        raise Refus(f"nom de fiche invalide : {os.path.basename(fiche)!r} (attendu : fiche_<famille>_v<n>.md)")
    if not os.path.isfile(fiche):
        raise Refus(f"fiche absente : {fiche}")
    try:
        duree = int(duree_min)
    except (TypeError, ValueError):
        raise Refus(f"durée invalide : {duree_min!r} (minutes entières)")
    if duree < 0:
        raise Refus("durée négative")
    if date is None:
        date = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())
    if not _DATE.match(date):
        raise Refus(f"date invalide : {date!r} (attendu AAAA-MM-JJThh:mm:ssZ)")
    if not os.path.exists(_ancre_de(journal)):
        raise Refus(f"ancre absente : {_ancre_de(journal)} (jamais recréée en silence)")
    with open(_ancre_de(journal), "a", encoding="utf-8") as verrou:   # le verrou est pris sur l'ancre
        fcntl.flock(verrou, fcntl.LOCK_EX)
        lignes = lire(journal)
        anomalies = verifier_chaine(lignes)
        if anomalies:
            raise Refus("chaîne altérée, aucun ajout : " + " ; ".join(anomalies))
        ancre = lire_ancre(journal)
        anomalies = verifier_ancre(lignes, ancre)
        if anomalies:
            raise Refus("ancre incohérente, aucun ajout : " + " ; ".join(anomalies))
        if len(ancre) == len(lignes) - 1:   # ajout interrompu : on complète l'ancre (ajout seul), puis on continue
            _fsync_ajout(_ancre_de(journal), f"{lignes[-1][0]}\t{lignes[-1][9]}\n")
        suivant = len(lignes) + 1
        if numero is not None and int(numero) != suivant:
            raise Refus(f"réécriture refusée : la ligne {numero} existe déjà ou n'est pas la suivante (prochain numéro : {suivant})")
        prec = lignes[-1][9] if lignes else ZERO
        champs = [str(suivant), date, relecteur, m.group("famille"), m.group("version"), str(duree), action, sha256_fichier(fiche)]
        ligne = champs + [prec, empreinte(prec, champs)]
        _fsync_ajout(journal, "\t".join(ligne) + "\n")
        _fsync_ajout(_ancre_de(journal), f"{ligne[0]}\t{ligne[9]}\n")
    return ligne


def _arguments(argv):
    opts, i = {}, 0
    while i < len(argv):
        a = argv[i]
        if not a.startswith("--") or i + 1 >= len(argv):
            raise Refus(f"argument inattendu : {a!r}")
        opts[a[2:]] = argv[i + 1]
        i += 2
    return opts


def main(argv):
    if not argv or argv[0] not in ("ajouter", "verifier", "lister"):
        sys.stderr.write(__doc__)
        return 2
    try:
        o = _arguments(argv[1:])
        journal = o.pop("journal", DEFAUT)
        if argv[0] == "ajouter":
            manque = [k for k in ("relecteur", "fiche", "duree", "action") if k not in o]
            if manque:
                raise Refus("options manquantes : " + ", ".join("--" + k for k in manque))
            ligne = ajouter(journal, o["relecteur"], o["fiche"], o["duree"], o["action"], o.get("date"))
            print(f"ligne {ligne[0]} ajoutée ; empreinte de tête : {ligne[9]}")
            return 0
        if argv[0] == "verifier":
            anomalies = verifier(journal, o.get("fiches"))
            if anomalies:
                for a in anomalies:
                    print("ANOMALIE : " + a)
                return 3
            print(f"journal intact : {len(lire(journal))} ligne(s)")
            return 0
        for c in lire(journal):
            print("\t".join(c[:8]))
        return 0
    except Refus as e:
        sys.stderr.write(f"REFUS : {e}\n")
        return 3


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
