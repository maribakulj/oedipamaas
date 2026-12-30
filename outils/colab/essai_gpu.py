#!/usr/bin/env python3
"""Essai d'entraînement minimal du relais Colab, sur données synthétiques (outils/colab/README.md, § 3).

Python est justifié par outils/colab/README.md, § 4 (docs/ARCHITECTURE_LANGAGES.md, § 5, règle 3) : expérimentation sur
GPU Colab, hors du moteur. Seuls torch et la bibliothèque standard sont employés (README, § 3). Aucune donnée du dépôt
n'est lue (README, §§ 3 et 5).

Usage : python outils/colab/essai_gpu.py --sortie DOSSIER --commit SHA [--epoques N] [--graine G]
"""
import argparse
import datetime
import hashlib
import json
import platform
import random
import re
import time
from pathlib import Path

import torch

FORMAT = 1  # version du format d'une sortie (README, § 2)

# Paramètres fixes de l'essai, inscrits au manifeste avec --epoques et --graine (README, § 2). Le réseau est petit pour que
# modele.pt se rapatrie facilement.
EXEMPLES = 5000
EXEMPLES_EVALUATION = 1000
DIMENSIONS = 100
LARGEUR_CACHEE = 32
TAILLE_LOT = 128
TAUX_APPRENTISSAGE = 0.01


def entier_positif(texte):
    valeur = int(texte)
    if valeur < 1:
        raise argparse.ArgumentTypeError(f"entier strictement positif attendu, reçu {texte}")
    return valeur


def graine_valide(texte):
    """Une graine dans [0, 2**32 - 1] (README, § 2)."""
    valeur = int(texte)
    if not 0 <= valeur <= 2**32 - 1:
        raise argparse.ArgumentTypeError(f"graine attendue entre 0 et 2**32 - 1, reçu {texte}")
    return valeur


def commit_complet(texte):
    """Le manifeste porte un commit d'exactement 40 caractères hexadécimaux minuscules (README, § 2)."""
    if not re.fullmatch(r"[0-9a-f]{40}", texte):
        raise argparse.ArgumentTypeError(f"SHA de 40 caractères hexadécimaux minuscules attendu, reçu {texte!r}")
    return texte


def donnees_synthetiques(graine):
    """Points gaussiens séparés par un hyperplan tiré depuis la graine (README, § 3) ; générés sur CPU, donc identiques
    quel que soit le périphérique."""
    generateur = torch.Generator().manual_seed(graine)
    normale = torch.randn(DIMENSIONS, generator=generateur)
    x = torch.randn(EXEMPLES, DIMENSIONS, generator=generateur)
    y = (x @ normale > 0).long()
    coupe = EXEMPLES - EXEMPLES_EVALUATION  # la fin est tenue à l'écart de l'entraînement
    return (x[:coupe], y[:coupe]), (x[coupe:], y[coupe:]), generateur


def entrainer(epoques, graine, peripherique):
    random.seed(graine)
    torch.manual_seed(graine)
    if peripherique == "cpu":
        torch.use_deterministic_algorithms(True)  # déterminisme attendu sur CPU seulement (README, § 3)
    (x, y), (x_eval, y_eval), generateur = donnees_synthetiques(graine)
    x, y = x.to(peripherique), y.to(peripherique)
    x_eval, y_eval = x_eval.to(peripherique), y_eval.to(peripherique)
    modele = torch.nn.Sequential(
        torch.nn.Linear(DIMENSIONS, LARGEUR_CACHEE),
        torch.nn.ReLU(),
        torch.nn.Linear(LARGEUR_CACHEE, 2),
    ).to(peripherique)
    optimiseur = torch.optim.Adam(modele.parameters(), lr=TAUX_APPRENTISSAGE)
    perte_de = torch.nn.CrossEntropyLoss()

    pertes, durees = [], []
    debut = time.perf_counter()
    for _ in range(epoques):
        debut_epoque = time.perf_counter()
        ordre = torch.randperm(len(x), generator=generateur).to(peripherique)
        somme = 0.0
        for lot in ordre.split(TAILLE_LOT):
            optimiseur.zero_grad()
            perte = perte_de(modele(x[lot]), y[lot])
            perte.backward()
            optimiseur.step()
            somme += perte.item() * len(lot)  # .item() attend la fin du calcul sur GPU : les durées sont réelles
        if peripherique == "cuda":
            torch.cuda.synchronize()
        pertes.append(somme / len(x))
        durees.append(time.perf_counter() - debut_epoque)
    with torch.no_grad():
        exactitude = (modele(x_eval).argmax(dim=1) == y_eval).float().mean().item()
    mesures = {
        "format": FORMAT,
        "perte_par_epoque": pertes,
        "exactitude_evaluation": exactitude,
        "duree_totale_s": time.perf_counter() - debut,
        "duree_par_epoque_s": durees,
        "debit_exemples_par_s": epoques * len(x) / sum(durees),
    }
    return modele, mesures


def ecrire_json(chemin, contenu):
    texte = json.dumps(contenu, ensure_ascii=False, indent=2, allow_nan=False) + "\n"
    chemin.write_text(texte, encoding="utf-8")


def decrire(chemin):
    octets = chemin.read_bytes()
    return {"nom": chemin.name, "taille": len(octets), "sha256": hashlib.sha256(octets).hexdigest()}


def main(argv=None):
    analyseur = argparse.ArgumentParser(description="Essai d'entraînement minimal du relais Colab (données synthétiques).")
    analyseur.add_argument("--sortie", required=True, type=Path, help="dossier de sortie, absent ou vide")
    analyseur.add_argument("--commit", required=True, type=commit_complet, help="commit du dépôt exécuté, inscrit au manifeste")
    analyseur.add_argument("--epoques", type=entier_positif, default=5)
    analyseur.add_argument("--graine", type=graine_valide, default=0)
    args = analyseur.parse_args(argv)

    # README, § 2 : un dossier absent ou vide ; rien n'est écrasé ni mêlé à une autre exécution.
    if args.sortie.exists() and not args.sortie.is_dir():
        analyseur.error(f"--sortie désigne un fichier existant, pas un dossier : {args.sortie}")
    if args.sortie.is_dir() and any(args.sortie.iterdir()):
        analyseur.error(f"le dossier de sortie n'est pas vide : {args.sortie}")
    try:
        args.sortie.mkdir(parents=True, exist_ok=True)
    except OSError as erreur:  # un parent qui est un fichier, un lien cassé, des droits manquants
        analyseur.error(f"impossible de créer le dossier de sortie : {erreur}")

    # README, § 1 (étape 4) : cuda si disponible, sinon cpu, et le manifeste dit lequel.
    peripherique = "cuda" if torch.cuda.is_available() else "cpu"
    gpu = torch.cuda.get_device_name(0) if peripherique == "cuda" else None
    print(f"périphérique : {peripherique}" + (f" ({gpu})" if gpu else " (aucun GPU disponible)"))

    modele, mesures = entrainer(args.epoques, args.graine, peripherique)
    torch.save({nom: t.detach().cpu() for nom, t in modele.state_dict().items()}, args.sortie / "modele.pt")
    ecrire_json(args.sortie / "mesures.json", mesures)

    # README, § 2 : le manifeste est écrit en dernier et ne se liste pas ; son absence marque une exécution incomplète.
    ecrire_json(args.sortie / "manifeste.json", {
        "format": FORMAT,
        "commit": args.commit,
        "horodatage_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "peripherique": peripherique,
        "gpu": gpu,
        "versions": {"python": platform.python_version(), "torch": str(torch.__version__)},
        "parametres": {
            "epoques": args.epoques,
            "graine": args.graine,
            "exemples": EXEMPLES,
            "exemples_evaluation": EXEMPLES_EVALUATION,
            "dimensions": DIMENSIONS,
            "largeur_cachee": LARGEUR_CACHEE,
            "taille_lot": TAILLE_LOT,
            "taux_apprentissage": TAUX_APPRENTISSAGE,
        },
        "fichiers": [decrire(args.sortie / nom) for nom in ("modele.pt", "mesures.json")],
    })
    print(f"exactitude d'évaluation : {mesures['exactitude_evaluation']:.4f} ; sorties : {args.sortie}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
