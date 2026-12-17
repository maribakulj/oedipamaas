"""Produit les fichiers de référence de tests/donnees_flux/ (spécification 1 (b) : la sortie de la version de RÉFÉRENCE).

    python3 -I tests/donnees_flux/produire_attendu.py BASE_DE_LA_CI [DOSSIER_DE_SORTIE]

À lancer UNE FOIS, depuis la racine d'une extraction de la version SANS le flux : le commit c5f8ca7 (avant le passage au flux)
fusionné avec c6745e4 (main), augmenté ensuite des seuls changements de F-5 (a), du lot 1 (L11s) et du lot 2 (C15 à C19), dont la provenance fichier par fichier est dans tests/donnees_flux/LISEZMOI.md (le commit c5f8ca7 seul
ne suffit plus : la sortie diffère des changements de main). Elle demande, copiés dans l'extraction, ce script, tests/test_chaine_ci_flux.py
et tests/donnees_flux/entree_avec_fautes.jsonl ; la base de la CI est construite par outils/ci/construire_base_ci.sh DANS cette
extraction. Jamais depuis une version modifiée : les fichiers produits sont la référence, ils ne se régénèrent pas d'après la sortie
du moteur à tester (CLAUDE.md : une référence ne se modifie jamais d'après les sorties du moteur)."""
import gzip
import json
import subprocess
import sys
from pathlib import Path

ICI = Path(__file__).resolve().parent
sys.path.insert(0, str(ICI.parent))
import test_chaine_ci_flux as t          # noqa: E402  (la même normalisation que la comparaison)

base = Path(sys.argv[1]).resolve()
sortie = Path(sys.argv[2] if len(sys.argv) > 2 else ICI)
racine = ICI.parents[1]


def gz(chemin, texte):
    with open(chemin, "wb") as f, gzip.GzipFile(filename="", mode="wb", fileobj=f, mtime=0, compresslevel=9) as g:
        g.write(texte.encode("utf-8"))


import tempfile                                                     # noqa: E402
with tempfile.TemporaryDirectory() as tmp:
    tmp = Path(tmp)
    for nom, entree in t.LOTS.items():
        s = tmp / f"{nom}.jsonl"
        p = subprocess.run(["swipl", str(racine / "oedipamaas/socle/commande.pl"), "--base", str(base), "--entree", entree, "--sortie", str(s)],
                           capture_output=True, text=True, cwd=racine, env=t.ENV, check=True)
        gz(sortie / f"sortie_reference_{nom}.jsonl.gz", t.normaliser_texte(s.read_bytes().decode("utf-8")))
        m = json.loads(s.with_suffix(".manifeste.json").read_text(encoding="utf-8"))
        (sortie / f"manifeste_reference_{nom}.json").write_text(
            json.dumps(t.normaliser_manifeste(m), ensure_ascii=False, indent=1, sort_keys=True) + "\n", encoding="utf-8")
        recap = json.loads(p.stdout.strip().splitlines()[-1])
        (sortie / f"recapitulatif_reference_{nom}.json").write_text(
            json.dumps(t.normaliser_recap(recap), ensure_ascii=False, indent=1, sort_keys=True) + "\n", encoding="utf-8")
    p = subprocess.run(["swipl", str(racine / "oedipamaas/socle/commande.pl"), "--base", str(base), "--texte",
                        "A hermit prays beside a sleeping lion.", "--langue", "en"],
                       capture_output=True, text=True, cwd=racine, env=t.ENV, check=True)
    gz(sortie / "sortie_reference_texte.jsonl.gz", t.normaliser_texte(p.stdout))
