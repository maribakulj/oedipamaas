#!/usr/bin/env python3
"""Chantier R, phase R3 : exécution du moteur actuel sur les lignes de développement du banc R.

Spécification : /home/user/donnees/etudes/chantier_recits/R3_PROTOCOLE.md, § 1 (configurations d'entrée) ; § 2 pour ce que
mesurer.py en tire. Cet outil ne juge rien : il construit les documents, lance la commande publique du moteur, garde
la sortie brute, lit le graphe d'assertions (en lecture seule, par lire_graphe.pl) et écrit un manifeste.

Langage : Python, pour l'indépendance de l'outil de mesure envers le moteur (comme les mesures précédentes du projet,
docs/ARCHITECTURE_LANGAGES.md, § 5 : expérimentation / mesure indépendante). Aucune dépendance hors bibliothèque standard.
Le seul bout de Prolog est lire_graphe.pl : il appelle des prédicats du moteur, qu'aucun client Python ne peut atteindre
(la commande publique n'écrit pas le graphe : voir ce fichier).

Les configurations (R3_PROTOCOLE.md § 1), pour une ligne du banc ``l`` :

    C1  texte = l.description_figuree                          genre = description
    C2  titre = l.titre[0]  texte = l.description_figuree      genre = description
    C3  texte = l.titre[0]                                     genre = titre            (le cas E1 de l'audit)
    C4  texte = l.sujet_declare                                genre = notice
    C5  titre = l.titre[0], sans description (aucun genre : le défaut de la commande, « inconnu »). Si la commande refuse le
        document, il est noté « refuse » avec son code et son message, jamais ignoré (constaté : la commande l'accepte)

Deux modes : M0 (défaut) et M1 (OEDIPAMAAS_REFONTE=1, l'ancrage). Même commande, mêmes options, budget et délai par défaut de
la commande (relevés dans versions.reglages de chaque sortie et notés au manifeste).

Garde-fous :
  * seules les lignes dont le groupe est « developpement » dans la partition sont exécutées ;
  * demander une ligne ou un groupe scellé (--ids, --groupes) est une ERREUR (code 3) : rien n'est lancé ;
  * un groupe de l'entrée absent de la partition, ou une valeur de partition inconnue, est une erreur ;
  * les lignes scellées présentes dans l'entrée sont écartées au chargement (leur contenu n'est pas gardé) et comptées au manifeste ;
    --refuser-scelle-present en fait une erreur ;
  * un dossier de sortie non vide n'est pas écrasé (sauf --ecraser) : les mesures anciennes se gardent ;
  * la base n'est jamais écrite : la commande régénère requetes_index.qlf à côté de la base, l'outil lui donne donc une surcouche
    de liens symboliques dans le dossier de sortie (--base-directe pour s'en passer) et vérifie après coup que les fichiers de la
    base n'ont pas changé (empreintes avant et après).

Codes de sortie : 0 tout s'est exécuté ; 1 une commande a rendu un code non nul ou une anomalie est consignée (sortie absente,
document manquant) ; 2 erreur d'usage ; 3 ligne ou groupe scellé demandé (ou scellé présent avec --refuser-scelle-present) ;
4 ancrage inactif en M1 (versions.reglages.refonte faux) ou actif en M0 : on s'arrête, comme le demande le contrat.
"""
from __future__ import annotations

import argparse
import datetime as _dt
import hashlib
import json
import os
import shlex
import subprocess
import sys
import time
from pathlib import Path

VERSION_OUTIL = "r3-1"
SHA_ATTENDU_PAR_DEFAUT = "16e54e63e5e9a9a5ded9e12fd32c8f1044573f44"
CONFIGS = ("C1", "C2", "C3", "C4", "C5")
MODES = ("M0", "M1")
ULIMIT_V_KO = 7300000
LANG_ENV = {"LANG": "C.UTF-8", "LC_ALL": "C.UTF-8"}
# variables OEDIPAMAAS_* laissées passer : seulement les chemins de l'analyseur (UDPipe), enregistrés au manifeste.
# Toute autre (REFONTE, SURETE, ANCRAGE, SANS_SENS, SENS_EN, INDEX_PERIME, NECESSAIRE_PALIERS, ANALYSEUR, STANZA, BASE...) est retirée,
# puis REFONTE (M1) et BASE sont posées explicitement.
VARIABLES_ANALYSEUR = ("OEDIPAMAAS_UDPIPE", "OEDIPAMAAS_MODELES")
PARTITIONS_VALIDES = ("developpement", "scelle")

HERE = Path(__file__).resolve().parent
LIRE_GRAPHE = HERE / "lire_graphe.pl"


# ---------------------------------------------------------------------------------------------------------------------
# Erreurs
# ---------------------------------------------------------------------------------------------------------------------
class ErreurUsage(Exception):
    code = 2


class LigneScelleeDemandee(ErreurUsage):
    """Une ligne ou un groupe scellé a été demandé : c'est une erreur, pas un filtrage (code 3)."""
    code = 3


class AncrageInattendu(ErreurUsage):
    """versions.reglages.refonte ne correspond pas au mode demandé (code 4)."""
    code = 4


# ---------------------------------------------------------------------------------------------------------------------
# Partition, banc, sélection
# ---------------------------------------------------------------------------------------------------------------------
def lire_partition(chemin: Path) -> dict[str, str]:
    """partition.tsv : en-tête « groupe<TAB>partition », puis une ligne par groupe. Une valeur inconnue est une erreur."""
    partition: dict[str, str] = {}
    lignes = Path(chemin).read_text(encoding="utf-8").splitlines()
    if not lignes or lignes[0].split("\t") != ["groupe", "partition"]:
        raise ErreurUsage(f"partition illisible : l'en-tête attendu est « groupe<TAB>partition » ({chemin})")
    for n, l in enumerate(lignes[1:], start=2):
        if not l.strip():
            continue
        champs = l.split("\t")
        if len(champs) != 2:
            raise ErreurUsage(f"partition, ligne {n} : deux champs attendus")
        g, p = champs[0].strip(), champs[1].strip()
        if p not in PARTITIONS_VALIDES:
            raise ErreurUsage(f"partition, ligne {n} : valeur inconnue « {p} » pour le groupe {g} (attendu : {PARTITIONS_VALIDES})")
        if g in partition and partition[g] != p:
            raise ErreurUsage(f"partition, ligne {n} : le groupe {g} a deux partitions")
        partition[g] = p
    if not partition:
        raise ErreurUsage("partition vide")
    return partition


def lire_banc_et_partitionner(chemin: Path, partition: dict[str, str]):
    """Lit le JSONL du banc ; rend (lignes de développement, résumé des lignes scellées écartées).

    Les lignes scellées ne sont pas gardées : seuls leur nombre, leur groupe et leur id sont retenus pour pouvoir refuser
    une demande explicite ; leur contenu est abandonné dès le chargement (le protocole : ni exécutées, ni lues)."""
    dev: list[dict] = []
    scellees: list[dict] = []   # {"id", "groupe"} seulement
    vus = set()
    with open(chemin, encoding="utf-8") as f:
        for n, brut in enumerate(f, start=1):
            if not brut.strip():
                continue
            try:
                ligne = json.loads(brut)
            except json.JSONDecodeError as e:
                raise ErreurUsage(f"entrée, ligne {n} : JSON invalide ({e})")
            if not isinstance(ligne, dict) or "id" not in ligne or "groupe" not in ligne:
                raise ErreurUsage(f"entrée, ligne {n} : « id » et « groupe » sont obligatoires")
            g, i = ligne["groupe"], ligne["id"]
            if i in vus:
                raise ErreurUsage(f"entrée, ligne {n} : id en double : {i}")
            vus.add(i)
            if g not in partition:
                raise ErreurUsage(f"entrée, ligne {n} : le groupe « {g} » est absent de la partition")
            if partition[g] == "developpement":
                dev.append(ligne)
            else:
                scellees.append({"id": i, "groupe": g})
                del ligne
    return dev, scellees


def selectionner(dev: list[dict], scellees: list[dict], partition: dict[str, str], ids=None, groupes=None,
                 refuser_scelle_present: bool = False):
    """Applique --ids / --groupes. Une demande qui touche une ligne ou un groupe scellé lève LigneScelleeDemandee ;
    une demande qui ne touche aucune ligne connue est une erreur d'usage (pas un résultat vide silencieux)."""
    ids = list(ids or [])
    groupes = list(groupes or [])
    if refuser_scelle_present and scellees:
        raise LigneScelleeDemandee(f"{len(scellees)} ligne(s) scellée(s) présente(s) dans l'entrée (--refuser-scelle-present)")
    ids_scelles = {s["id"] for s in scellees}
    groupes_scelles = {g for g, p in partition.items() if p == "scelle"}
    for i in ids:
        if i in ids_scelles:
            raise LigneScelleeDemandee(f"ligne scellée demandée : {i}")
    for g in groupes:
        if g in groupes_scelles:
            raise LigneScelleeDemandee(f"groupe scellé demandé : {g}")
    if not ids and not groupes:
        return dev
    ids_dev = {l["id"] for l in dev}
    groupes_dev = {l["groupe"] for l in dev}
    for i in ids:
        if i not in ids_dev:
            raise ErreurUsage(f"id demandé introuvable parmi les lignes de développement : {i}")
    for g in groupes:
        if g not in groupes_dev:
            raise ErreurUsage(f"groupe demandé introuvable parmi les lignes de développement : {g}")
    return [l for l in dev if l["id"] in ids or l["groupe"] in groupes]


# ---------------------------------------------------------------------------------------------------------------------
# Les documents C1 à C5
# ---------------------------------------------------------------------------------------------------------------------
def _texte(v) -> str | None:
    """Une chaîne non vide (après suppression des blancs de bord), sinon None."""
    if isinstance(v, str) and v.strip():
        return v
    return None


def _premier_titre(ligne: dict) -> str | None:
    t = ligne.get("titre")
    if isinstance(t, list) and t:
        return _texte(t[0])
    return None


def id_document(ligne_id: str, config: str) -> str:
    return f"{ligne_id}::{config}"


def construire_documents(ligne: dict) -> dict[str, dict]:
    """Les cinq documents de la ligne : {config: {"doc": {...}} ou {"non_construit": raison}}.

    Les champs du document sont ceux du protocole d'entrée (docs/INTEGRATION_NOYAU.md, § 3) : id, texte | titre (+ description),
    langue, genre. Aucun champ n'est ajouté ; un champ source absent donne « non_construit » avec la raison (jamais un document
    vide ni un repli sur un autre champ)."""
    lid, langue = ligne["id"], ligne.get("langue")
    desc, suj, titre = _texte(ligne.get("description_figuree")), _texte(ligne.get("sujet_declare")), _premier_titre(ligne)
    sortie: dict[str, dict] = {}

    def doc(config, **champs):
        return {"doc": {"id": id_document(lid, config), **champs, "langue": langue}}

    def manque(*noms):
        return {"non_construit": "champ source absent ou vide : " + ", ".join(noms)}

    if langue not in ("fr", "en"):
        return {c: {"non_construit": f"langue inconnue : {langue!r}"} for c in CONFIGS}
    sortie["C1"] = doc("C1", texte=desc, genre="description") if desc else manque("description_figuree")
    if desc and titre:
        sortie["C2"] = doc("C2", titre=titre, texte=desc, genre="description")
    else:
        sortie["C2"] = manque(*[n for n, v in (("description_figuree", desc), ("titre[0]", titre)) if not v])
    sortie["C3"] = doc("C3", texte=titre, genre="titre") if titre else manque("titre[0]")
    sortie["C4"] = doc("C4", texte=suj, genre="notice") if suj else manque("sujet_declare")
    sortie["C5"] = doc("C5", titre=titre) if titre else manque("titre[0]")
    return sortie


# ---------------------------------------------------------------------------------------------------------------------
# Empreintes, environnement, sous-processus
# ---------------------------------------------------------------------------------------------------------------------
def sha256_fichier(chemin) -> str:
    h = hashlib.sha256()
    with open(chemin, "rb") as f:
        for bloc in iter(lambda: f.read(1 << 20), b""):
            h.update(bloc)
    return h.hexdigest()


def empreintes_base(base: Path) -> dict[str, dict]:
    """sha256 de chaque fichier de la base (liens suivis) : {nom: {sha256, taille, cible}}."""
    res = {}
    for p in sorted(Path(base).iterdir()):
        if p.is_file():
            r = Path(os.path.realpath(p))
            res[p.name] = {"sha256": sha256_fichier(p), "taille": r.stat().st_size,
                           "cible": str(r) if r != p else None}
    return res


def sha_du_code(code: Path) -> dict:
    def git(*a):
        r = subprocess.run(["git", "-C", str(code), *a], capture_output=True, text=True)
        return r.returncode, r.stdout.strip()
    rc, sha = git("rev-parse", "HEAD")
    rc2, statut = git("status", "--porcelain", "--untracked-files=no")
    return {"chemin": str(code), "sha": sha if rc == 0 else None, "modifie": bool(statut) if rc2 == 0 else None,
            "statut_git": statut}


def environnement(mode: str, base_reelle: Path, env_parent=None) -> dict[str, str]:
    """L'environnement propre d'un lancement : tout OEDIPAMAAS_* retiré (sauf les chemins de l'analyseur), puis BASE explicite,
    OEDIPAMAAS_REFONTE=1 en M1 seulement (absent en M0 : la commande ne le lit que s'il vaut '1')."""
    env = dict(os.environ if env_parent is None else env_parent)
    for k in list(env):
        if k.startswith("OEDIPAMAAS_") and k not in VARIABLES_ANALYSEUR:
            del env[k]
    env.update(LANG_ENV)
    env["OEDIPAMAAS_BASE"] = str(base_reelle)
    if mode == "M1":
        env["OEDIPAMAAS_REFONTE"] = "1"
    return env


def construire_commande(code: Path, base: Path, entree: Path, sortie: Path, budget=None, delai_ms=None) -> list[str]:
    """La commande publique, en lot. Aucune option de genre, de K ni de raisonneur : les défauts de la commande (noyau 0.4, K historique).
    Le genre est dans chaque document. ulimit -v par le shell, comme le contrat."""
    arg = ["swipl", "oedipamaas/socle/commande.pl", "--base", str(base), "--entree", str(entree), "--sortie", str(sortie)]
    if budget is not None:
        arg += ["--budget", str(budget)]
    if delai_ms is not None:
        arg += ["--delai-ms", str(delai_ms)]
    return ["bash", "-c", f"ulimit -v {ULIMIT_V_KO}; exec " + " ".join(shlex.quote(a) for a in arg)]


def construire_commande_graphe(code: Path, base: Path, entree: Path, sortie: Path) -> list[str]:
    arg = ["swipl", str(LIRE_GRAPHE), str(code), str(base), str(entree), str(sortie)]
    return ["bash", "-c", f"ulimit -v {ULIMIT_V_KO}; exec " + " ".join(shlex.quote(a) for a in arg)]


def lancer_sous_processus(cmd: list[str], cwd: Path, env: dict, timeout_s=None) -> dict:
    """Lance, attend, rend {rc, stdout, stderr, duree_s, expire}. Le seul point d'entrée vers un vrai sous-processus (les tests le remplacent)."""
    t0 = time.monotonic()
    try:
        r = subprocess.run(cmd, cwd=str(cwd), env=env, capture_output=True, text=True, encoding="utf-8",
                           errors="replace", timeout=timeout_s)
        rc, out, err, expire = r.returncode, r.stdout, r.stderr, False
    except subprocess.TimeoutExpired as e:
        rc, expire = None, True
        out = (e.stdout.decode("utf-8", "replace") if isinstance(e.stdout, bytes) else e.stdout) or ""
        err = (e.stderr.decode("utf-8", "replace") if isinstance(e.stderr, bytes) else e.stderr) or ""
    return {"rc": rc, "stdout": out, "stderr": err, "duree_s": round(time.monotonic() - t0, 3), "expire": expire}


# ---------------------------------------------------------------------------------------------------------------------
# Lecture de la sortie brute de la commande
# ---------------------------------------------------------------------------------------------------------------------
def lire_jsonl(chemin: Path) -> list[dict]:
    lignes = []
    with open(chemin, encoding="utf-8") as f:
        for brut in f:
            if brut.strip():
                lignes.append(json.loads(brut))
    return lignes


def statut_du_document(sortie: dict | None) -> dict:
    """Le statut d'un document d'après sa ligne de sortie :
        execute        : la ligne n'a pas d'erreur (complet peut être faux : interruption notée) ;
        refuse         : la ligne porte une erreur (code, champ, message de la commande, gardés tels quels) ;
        sortie_absente : la commande n'a rien écrit pour ce document."""
    if sortie is None:
        return {"statut": "sortie_absente", "erreur": None, "complet": None, "interruption": None}
    err = sortie.get("erreur")
    if err:
        return {"statut": "refuse", "erreur": err, "complet": sortie.get("complet"), "interruption": sortie.get("interruption")}
    return {"statut": "execute", "erreur": None, "complet": sortie.get("complet"), "interruption": sortie.get("interruption")}


def reglages_effectifs(sorties: list[dict]) -> dict | None:
    """versions.reglages de la première ligne qui en porte (budget, delai_ms, garde_ms, refonte, ancrage...), avec la liste des
    valeurs distinctes si les lignes diffèrent."""
    vus = []
    for s in sorties:
        r = (s.get("versions") or {}).get("reglages")
        if isinstance(r, dict) and r not in vus:
            vus.append(r)
    if not vus:
        return None
    return {"reglages": vus[0], "distincts": len(vus), "autres": vus[1:] or None}


def controler_ancrage(mode: str, regl: dict | None, config: str):
    """Le mode demandé est-il celui que la commande déclare ? versions.reglages.refonte vaut vrai en M1, faux en M0 (INTEGRATION_NOYAU
    § 3, E10). Sinon : AncrageInattendu (on s'arrête)."""
    if regl is None:
        return
    attendu = (mode == "M1")
    if regl["reglages"].get("refonte") is not attendu:
        raise AncrageInattendu(
            f"{mode}/{config} : versions.reglages.refonte = {regl['reglages'].get('refonte')!r}, attendu {attendu!r}")


# ---------------------------------------------------------------------------------------------------------------------
# L'exécution
# ---------------------------------------------------------------------------------------------------------------------
def maintenant() -> str:
    return _dt.datetime.now(_dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def ecrire_jsonl(chemin: Path, objets):
    with open(chemin, "w", encoding="utf-8") as f:
        for o in objets:
            f.write(json.dumps(o, ensure_ascii=False) + "\n")


def surcouche_de_base(base: Path, dest: Path) -> Path:
    """Un dossier de liens symboliques vers chaque fichier de la base : la commande y régénère requetes_index.qlf sans toucher la base."""
    dest.mkdir(parents=True, exist_ok=True)
    for p in sorted(Path(base).iterdir()):
        if p.is_file():
            lien = dest / p.name
            if lien.is_symlink() or lien.exists():
                lien.unlink()
            lien.symlink_to(os.path.realpath(p))
    return dest


def executer(*, entree: Path, partition: Path, sortie: Path, code: Path, base: Path, ids=None, groupes=None,
             configs=CONFIGS, modes=MODES, budget=None, delai_ms=None, sha_attendu=SHA_ATTENDU_PAR_DEFAUT,
             refuser_scelle_present=False, ecraser=False, base_directe=False, timeout_s=None, lanceur=None,
             journal=sys.stderr) -> int:
    """Exécute le lot ; rend le code de sortie. ``lanceur`` remplace lancer_sous_processus (tests)."""
    lanceur = lanceur or lancer_sous_processus
    # chemins absolus (la commande tourne dans le dépôt du moteur) ; sans suivre les liens
    entree, partition, sortie, code, base = (Path(os.path.abspath(x)) for x in (entree, partition, sortie, code, base))
    for c in configs:
        if c not in CONFIGS:
            raise ErreurUsage(f"configuration inconnue : {c}")
    for m in modes:
        if m not in MODES:
            raise ErreurUsage(f"mode inconnu : {m}")
    t_debut, debut = time.monotonic(), maintenant()
    log = lambda m: print(f"[executer {maintenant()}] {m}", file=journal, flush=True)

    # 1. partition, banc, sélection : toute erreur de scellé AVANT le moindre lancement
    part = lire_partition(partition)
    dev, scellees = lire_banc_et_partitionner(entree, part)
    lignes = selectionner(dev, scellees, part, ids=ids, groupes=groupes, refuser_scelle_present=refuser_scelle_present)
    if not lignes:
        raise ErreurUsage("aucune ligne de développement à exécuter")
    # un dossier de sortie non vide n'est pas écrasé
    if sortie.exists() and any(sortie.iterdir()) and not ecraser:
        raise ErreurUsage(f"le dossier de sortie n'est pas vide : {sortie} (--ecraser pour réécrire)")
    code_info = sha_du_code(code)
    if sha_attendu and code_info["sha"] != sha_attendu:
        raise ErreurUsage(f"le code est à {code_info['sha']}, attendu {sha_attendu}")
    for sous in ("entrees", "brut", "graphes", "journaux"):
        (sortie / sous).mkdir(parents=True, exist_ok=True)

    # 2. les documents
    documents = []     # une entrée par (ligne, config) : ce qui est construit, ou la raison de ne pas le construire
    for l in lignes:
        for c, r in construire_documents(l).items():
            documents.append({"ligne_id": l["id"], "groupe": l["groupe"], "cas": l.get("cas"),
                              "famille_principale": l.get("famille_principale"), "familles": l.get("familles"),
                              "langue": l.get("langue"), "config": c, **r})
    ecrire_jsonl(sortie / "documents.jsonl", documents)
    par_config = {c: [d for d in documents if d["config"] == c and "doc" in d] for c in CONFIGS}
    for c in configs:
        ecrire_jsonl(sortie / "entrees" / f"{c}.jsonl", [d["doc"] for d in par_config[c]])

    # 3. la base : empreintes avant, surcouche
    log("empreintes de la base")
    emp_avant = empreintes_base(base)
    base_cmd = base if base_directe else surcouche_de_base(base, sortie / "base_lecture")

    # 4. les lancements : un par (mode, config), l'un après l'autre (une seule charge de K à la fois)
    runs, resultats, anomalies = [], [], []
    rc_global = 0
    arret = None         # AncrageInattendu : on termine le manifeste, puis on rend le code 4
    for mode in modes:
        if arret:
            break
        env = environnement(mode, base)
        for c in configs:
            if arret:
                break
            docs = par_config[c]
            run = {"mode": mode, "config": c, "documents_envoyes": len(docs)}
            if not docs:
                run["note"] = "aucun document construit pour cette configuration"
                runs.append(run)
                continue
            f_in = sortie / "entrees" / f"{c}.jsonl"
            f_out = sortie / "brut" / mode / f"{c}.jsonl"
            f_gr = sortie / "graphes" / mode / f"{c}.jsonl"
            f_out.parent.mkdir(parents=True, exist_ok=True)
            f_gr.parent.mkdir(parents=True, exist_ok=True)
            cmd = construire_commande(code, base_cmd, f_in, f_out, budget, delai_ms)
            log(f"{mode}/{c} : commande, {len(docs)} document(s)")
            res = lanceur(cmd, code, env, timeout_s)
            (sortie / "journaux" / f"{mode}_{c}.stdout.txt").write_text(res["stdout"], encoding="utf-8")
            (sortie / "journaux" / f"{mode}_{c}.stderr.txt").write_text(res["stderr"], encoding="utf-8")
            run.update({"commande": cmd, "rc": res["rc"], "duree_s": res["duree_s"], "expire": res["expire"],
                        "sortie": str(f_out.relative_to(sortie)),
                        "resume_stdout": res["stdout"].strip().splitlines()[-1] if res["stdout"].strip() else None})
            if res["rc"] != 0:
                rc_global = 1
                anomalies.append(f"{mode}/{c} : la commande a rendu le code {res['rc']}" + (" (délai de l'outil dépassé)" if res["expire"] else ""))
            sorties = []
            if f_out.exists():
                sorties = lire_jsonl(f_out)
                run["sha256_sortie"] = sha256_fichier(f_out)
                run["lignes_sortie"] = len(sorties)
                man = f_out.with_suffix(".manifeste.json")
                if man.exists():
                    run["manifeste_moteur"] = json.loads(man.read_text(encoding="utf-8"))
            else:
                anomalies.append(f"{mode}/{c} : aucun fichier de sortie")
            reg = reglages_effectifs(sorties)
            run["reglages_effectifs"] = reg
            try:
                controler_ancrage(mode, reg, c)
            except AncrageInattendu as e:      # on s'arrête : la sortie brute de ce lancement est gardée, rien n'est ignoré
                arret = str(e)
                anomalies.append("ARRÊT : " + arret)
            par_id = {s.get("document"): s for s in sorties}
            if len(par_id) != len(sorties):
                anomalies.append(f"{mode}/{c} : identifiants de sortie en double")
            inconnus = [i for i in par_id if i not in {d["doc"]["id"] for d in docs}]
            if inconnus:
                anomalies.append(f"{mode}/{c} : documents de sortie inconnus : {inconnus[:5]}")
            for d in docs:
                st = statut_du_document(par_id.get(d["doc"]["id"]))
                if st["statut"] == "sortie_absente":
                    anomalies.append(f"{mode}/{c} : sortie absente pour {d['doc']['id']}")
                resultats.append({"mode": mode, "config": c, "ligne_id": d["ligne_id"], "document": d["doc"]["id"], **st})
            # le graphe, en lecture seule (même environnement, même mode)
            cmd_g = construire_commande_graphe(code, base_cmd, f_in, f_gr)
            log(f"{mode}/{c} : lecture du graphe")
            rg = lanceur(cmd_g, code, env, timeout_s)
            (sortie / "journaux" / f"{mode}_{c}.graphe.stderr.txt").write_text(rg["stderr"], encoding="utf-8")
            run["graphe"] = {"rc": rg["rc"], "duree_s": rg["duree_s"], "sortie": str(f_gr.relative_to(sortie))}
            if rg["rc"] != 0 or not f_gr.exists():
                rc_global = 1
                anomalies.append(f"{mode}/{c} : lecture du graphe en échec (rc={rg['rc']})")
            elif f_gr.exists():
                nb = len(lire_jsonl(f_gr))
                run["graphe"]["lignes"] = nb
                if nb != len(docs):
                    anomalies.append(f"{mode}/{c} : {nb} graphes pour {len(docs)} documents")
            runs.append(run)
    for d in documents:      # les non construits sont enregistrés, pour chaque mode
        if "non_construit" in d and d["config"] in configs:
            for mode in modes:
                resultats.append({"mode": mode, "config": d["config"], "ligne_id": d["ligne_id"], "document": None,
                                  "statut": "non_construit", "erreur": {"code": "non_construit", "champ": None,
                                                                          "message": d["non_construit"]},
                                  "complet": None, "interruption": None})
    ecrire_jsonl(sortie / "resultats.jsonl", resultats)

    # 5. la base n'a pas changé
    emp_apres = empreintes_base(base)
    base_inchangee = emp_avant == emp_apres
    if not base_inchangee:
        anomalies.append("LA BASE A CHANGÉ pendant l'exécution (empreintes avant et après différentes)")
        rc_global = 1

    # 6. le manifeste
    comptes = {}
    for r in resultats:
        k = f"{r['mode']}/{r['config']}"
        comptes.setdefault(k, {}).setdefault(r["statut"], 0)
        comptes[k][r["statut"]] += 1
    regl_tous = [r["reglages_effectifs"]["reglages"] for r in runs if r.get("reglages_effectifs")]
    manifeste = {
        "outil": {"nom": "executer.py", "version": VERSION_OUTIL, "sha256_executer": sha256_fichier(Path(__file__)),
                  "sha256_lire_graphe": sha256_fichier(LIRE_GRAPHE), "python": sys.version.split()[0]},
        "debut": debut, "fin": maintenant(), "duree_totale_s": round(time.monotonic() - t_debut, 1),
        "code": code_info,
        "base": {"chemin": str(base), "utilisee": str(base_cmd), "surcouche": not base_directe,
                 "fichiers": emp_avant, "inchangee": base_inchangee},
        "entree": {"chemin": str(entree), "sha256": sha256_fichier(entree), "partition": str(partition),
                   "sha256_partition": sha256_fichier(partition),
                   "lignes_developpement_executees": len(lignes), "lignes_developpement_dans_l_entree": len(dev),
                   "lignes_scellees_ecartees": len(scellees), "selection": {"ids": list(ids or []), "groupes": list(groupes or [])},
                   "refuser_scelle_present": refuser_scelle_present},
        "options": {"configs": list(configs), "modes": list(modes), "budget_passe": budget, "delai_ms_passe": delai_ms,
                    "budget_et_delai": "valeurs par défaut de la commande si rien n'est passé ; valeurs effectives dans reglages_effectifs",
                    "ulimit_v_ko": ULIMIT_V_KO, "lang": LANG_ENV, "timeout_outil_s": timeout_s},
        "environnement": {k: v for k, v in sorted(os.environ.items()) if k in VARIABLES_ANALYSEUR},
        "reglages_effectifs": regl_tous[0] if regl_tous else None,
        "documents": {"construits": sum(1 for d in documents if "doc" in d), "non_construits": sum(1 for d in documents if "non_construit" in d),
                      "statuts_par_mode_config": comptes},
        "runs": runs,
        "anomalies": anomalies,
        "arret": arret,
        "code_de_sortie": AncrageInattendu.code if arret else rc_global,
    }
    (sortie / "manifeste.json").write_text(json.dumps(manifeste, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    log(f"terminé : code {manifeste['code_de_sortie']}, {len(anomalies)} anomalie(s)")
    return manifeste["code_de_sortie"]


def analyser(argv=None):
    p = argparse.ArgumentParser(description="R3 : exécute le moteur (M0, M1) sur les lignes de développement du banc R.")
    p.add_argument("--entree", required=True, type=Path, help="JSONL du banc (format de banc/cas.jsonl)")
    p.add_argument("--partition", required=True, type=Path, help="partition.tsv (groupe<TAB>partition)")
    p.add_argument("--sortie", required=True, type=Path, help="dossier des résultats (non écrasé s'il n'est pas vide)")
    p.add_argument("--code", type=Path, default=Path("/home/user/oedipamaas-r3-wt"), help="worktree du moteur (lecture seule)")
    p.add_argument("--base", type=Path, default=Path("/home/user/donnees/base_mesure_r3"))
    p.add_argument("--ids", nargs="*", default=[], help="ne garder que ces lignes (une ligne scellée est une erreur)")
    p.add_argument("--groupes", nargs="*", default=[], help="ne garder que ces groupes (un groupe scellé est une erreur)")
    p.add_argument("--configs", nargs="*", default=list(CONFIGS), choices=CONFIGS)
    p.add_argument("--modes", nargs="*", default=list(MODES), choices=MODES)
    p.add_argument("--budget", type=int, default=None, help="passé à la commande ; sinon son défaut")
    p.add_argument("--delai-ms", type=int, default=None, help="passé à la commande ; sinon son défaut")
    p.add_argument("--sha-attendu", default=SHA_ATTENDU_PAR_DEFAUT, help="sha du code attendu (vide : pas de contrôle)")
    p.add_argument("--refuser-scelle-present", action="store_true", help="erreur si l'entrée contient une ligne scellée")
    p.add_argument("--ecraser", action="store_true")
    p.add_argument("--base-directe", action="store_true", help="donne la base elle-même à la commande (elle y écrira requetes_index.qlf)")
    p.add_argument("--timeout-s", type=int, default=None, help="délai de l'outil par lancement (aucun par défaut)")
    return p.parse_args(argv)


def main(argv=None) -> int:
    a = analyser(argv)
    try:
        return executer(entree=a.entree, partition=a.partition, sortie=a.sortie, code=a.code, base=a.base, ids=a.ids,
                        groupes=a.groupes, configs=tuple(a.configs), modes=tuple(a.modes), budget=a.budget,
                        delai_ms=a.delai_ms, sha_attendu=a.sha_attendu, refuser_scelle_present=a.refuser_scelle_present,
                        ecraser=a.ecraser, base_directe=a.base_directe, timeout_s=a.timeout_s)
    except ErreurUsage as e:
        print(f"erreur ({type(e).__name__}) : {e}", file=sys.stderr)
        return e.code


if __name__ == "__main__":
    sys.exit(main())
