"""Les cas réels des bancs écrits dans la syntaxe concrète (semantique_reference/exemples/*.json), évalués par
l'interpréteur et comparés à leur référence adjugée, copiée dans le dossier sans modification (docs/LANGAGE_REFERENCE.md,
§ 8). Usage : python3 -m semantique_reference.banc [-v]

Avec -v, la sortie dit en plus, pour chaque ligne gardée de chaque classe, si une dérivation existe et si elle est
certifiée, séparément pour chaque signe (§ 3.13, D2 : « la sortie dit les deux, séparément, pour chaque solution »).
Les réfutations locales (§ 3.13, D1) et les réunions d'hypothèses écartées (D2) sont montrées dès qu'il y en a.
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

from . import formation, interprete as I, json_concret as J

ICI = Path(__file__).resolve().parent / "exemples"


def dossiers() -> list:
    return sorted(ICI.glob("*.json"))


def evaluer_dossier(chemin) -> list:
    """Pour chaque cas du dossier : (identifiant, niveau, statut calculé, statut de référence, comparaison, détail)."""
    d = json.loads(Path(chemin).read_text(encoding="utf-8"))
    lignes = []
    for x in d["cas"]:
        c = J.lire_cas(x)
        defauts = formation.verifier(c)
        ev = I.evaluer(c)
        s = ev.principal
        ref = (x.get("reference_adjugee") or {}).get("statut_reference")
        p = ev.profils[I.RACINE]
        detail = {
            "classes": [(cl.statut, len(cl.interpretations)) for cl in p.classes],
            "hypotheses": sorted({(h.nature, h.contenu) for _, h in s.hypotheses}),
            "couverture_plus": s.couverture_plus, "couverture_moins": s.couverture_moins,
            "uniforme": s.uniforme_plus, "refutation_fermee": s.refutation_fermee,
            "fermeture_declaree": s.fermeture_declaree,
            # § 3.13, D1 : (classe, branche, σ, hypothèses) de chaque réfutation locale
            "refutations_locales": [(k, b, {v: sorted(x) if isinstance(x, frozenset) else x for v, x in r.sigma},
                                     sorted(h.nature for h in r.hypotheses)) for (k, b, r) in s.refutations_locales],
            # § 3.13, D2 : les réunions d'hypothèses écartées, (classe, critère, lieu)
            "ecarts": [(k, e.critere, e.lieu) for (k, e) in s.ecarts],
            # § 3.13, D2 : par ligne gardée, (classe, branche, σ, dérivable +, certifiée +, dérivable −, certifiée −)
            "solutions": [(k, b, {v: sorted(x) if isinstance(x, frozenset) else x for v, x in l.sigma},
                           l.derivable_plus, bool(l.c_plus), l.derivable_moins, bool(l.c_moins))
                          for k, cl in enumerate(p.classes) for b, br in enumerate(cl.resultat.branches)
                          for l in br.lignes],
            "contextes": {k: v.nom for k, v in ev.statuts.items() if k != I.RACINE},
            "defauts": [str(f) for f in defauts],
        }
        lignes.append((c.id, x["comparaison"]["niveau"], s.nom, ref, x["comparaison"], detail))
    return lignes


def main(argv=None):
    verbeux = "-v" in (sys.argv[1:] if argv is None else argv)
    for ch in dossiers():
        for (ident, niveau, calc, ref, comp, det) in evaluer_dossier(ch):
            marque = "=" if calc == ref else "≠"
            print(f"{ident:32} ({niveau}) calculé {calc:26} {marque} référence {ref or '—':26} "
                  f"classes {det['classes']} hyp {[n for n, _ in det['hypotheses']]} ctx {det['contextes']}"
                  + (f" DÉFAUTS {det['defauts']}" if det["defauts"] else "")
                  + (f" REFUTATIONS_LOCALES {det['refutations_locales']}" if det["refutations_locales"] else "")
                  + (f" ECARTS {det['ecarts']}" if det["ecarts"] else ""))
            if verbeux:
                for (k, b, sig, dp, cp, dm, cm) in det["solutions"]:
                    print(f"    classe {k} branche {b} σ={sig} : dérivation + {dp}, certifiée + {cp} ; "
                          f"dérivation − {dm}, certifiée − {cm}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
