"""Étape 5 : charge humaine recalculée par la formule du § 7 (annexe C) avec les effectifs RÉELS du tirage.

    python3 -I 05_charge.py OUT

Lit OUT/tirage/resume.json. Écrit OUT/tirage/charge_p1_c5.md et OUT/tirage/charge_p1_c5.tsv.
Hypothèses du § 7.1 (aucune n'est mesurée) : temps unitaires bas / central / haut en minutes, majoration de 20 %,
coûts fixes par annotateur, second lecteur du dispositif A à 32 % de l'échantillon, 10 % de ce qu'il lit à l'arbitrage (× 3),
dispositif B : 15 % de désaccords tranchés à deux (× 3 × 2 personnes). Les heures sont des heures-annotateur.
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cah_commun as C

T_MIN = {"P1": (0.5, 0.75, 1.5), "C5": (2.0, 3.0, 5.0)}   # § 7.1 : bas, central, haut (min par élément)
MAJORATION = 1.2                                           # § 7.1 : pauses, navigation, interruptions
FIXE_PRISE_EN_MAIN = 2.0                                   # § 7.1 : 2 h de prise en main de l'outil
FIXE_PAR_CONSIGNE = 1.0                                    # § 7.1 : 1 h par consigne (lecture + pilote)


def h1(n, t):
    return n * t * MAJORATION / 60.0


def dispositif_C(n, t):
    return h1(n, t)


def dispositif_A(n, t):
    # annexe C : + n × 0,32 × t × 1,2 / 60 × (1 + 0,10 × 3)
    return h1(n, t) + n * 0.32 * t * MAJORATION / 60.0 * (1 + 0.10 * 3)


def dispositif_B(n, t):
    # annexe C : + n × t × 1,2 / 60 + n × 0,15 × 3 × t × 2 × 1,2 / 60
    return h1(n, t) + n * t * MAJORATION / 60.0 + n * 0.15 * 3 * t * 2 * MAJORATION / 60.0


def fmt(x):
    return ("%.1f" % x).replace(".", ",")


def main(out):
    res = json.load(open(os.path.join(out, "tirage", "resume.json"), encoding="utf-8"))
    # effectifs réels ; c5 sans plancher (20 et 30, § 7.2) donné pour comparaison, non tiré
    lignes_n = [
        ("P1", "P1 (tiré)", res["P1"]["n_10"], res["P1"]["n_15"]),
        ("C5", "c5 (tiré, plancher de 40)", res["C5"]["n_10"], res["C5"]["n_15"]),
        ("C5", "c5 sans plancher (non tiré ; § 7.2)", (10 * 200 + 99) // 100, (15 * 200 + 99) // 100),
    ]
    tsv = []
    md = ["# Charge humaine recalculée (§ 7 de docs/CONTRE_ANNOTATION_HUMAINE.md) avec les effectifs réels du tirage", "",
          "> **Estimation de plan, non mesurée.** Aucun humain n'a annoté. Les temps unitaires sont des hypothèses du § 7.1 ; le pilote les",
          "> remplacera. Heures = heures-annotateur ; pas de conversion en jours-calendrier ni en coût.", "",
          "Formules (annexe C) : charge = n × t(min) × 1,2 / 60 ; dispositif A : + n × 0,32 × t × 1,2 / 60 × (1 + 0,10 × 3) ; dispositif B : "
          "+ n × t × 1,2 / 60 + n × 0,15 × 3 × t × 2 × 1,2 / 60. Temps unitaires bas / central / haut : P1 0,5 / 0,75 / 1,5 min ; "
          "c5 2 / 3 / 5 min.", "",
          "## 1. Premier lecteur seul (hors coûts fixes)", "",
          "| ensemble | n à 10 % | h (10 %) central | bas–haut | n à 15 % | h (15 %) central | bas–haut |", "|---|---|---|---|---|---|---|"]
    for camp, nom, n10, n15 in lignes_n:
        lo, ce, hi = T_MIN[camp]
        md.append("| %s | %d | %s | %s–%s | %d | %s | %s–%s |" % (nom, n10, fmt(h1(n10, ce)), fmt(h1(n10, lo)), fmt(h1(n10, hi)),
                                                              n15, fmt(h1(n15, ce)), fmt(h1(n15, lo)), fmt(h1(n15, hi))))
        for fr, n in (("10", n10), ("15", n15)):
            tsv.append(["premier_lecteur", "C (hors coûts fixes)", nom, fr, n, "%.3f" % h1(n, ce), "%.3f" % h1(n, lo), "%.3f" % h1(n, hi), ""])

    def somme(fct, ensemble, which):
        """Heures d'un ensemble de lignes (liste d'indices de lignes_n) au niveau t = bas/central/haut."""
        tot = [0.0, 0.0, 0.0]
        for ix in ensemble:
            camp, _, n10, n15 = lignes_n[ix]
            n = n10 if which == "10" else n15
            for j in range(3):
                tot[j] += fct(n, T_MIN[camp][j])
        return tot            # bas, central, haut

    md += ["", "## 2. Totaux selon le dispositif, coûts fixes compris (P1 + c5)", "",
           "Coûts fixes par annotateur : 2 h de prise en main + 1 h par consigne × 2 consignes = **4 h** (le § 7.1 compte 9 h pour 7 consignes ; "
           "avec 9 h, ajouter 5 h par annotateur). Dispositif C : 1 annotateur ; A et B : 2.", "",
           "| dispositif | ensemble | fraction | central | bas–haut | avec 9 h fixes (central) |", "|---|---|---|---|---|---|"]
    fixe = FIXE_PRISE_EN_MAIN + FIXE_PAR_CONSIGNE * 2
    for nom_ens, ens in (("P1 + c5 (plancher de 40)", [0, 1]), ("P1 + c5 sans plancher", [0, 2])):
        for nom_d, fct, nb in (("C, un humain seul", dispositif_C, 1), ("A, humain + second lecteur ciblé", dispositif_A, 2),
                               ("B, deux humains + discussion", dispositif_B, 2)):
            for which in ("10", "15"):
                lo, ce, hi = somme(fct, ens, which)
                md.append("| %s | %s | %s %% | %s h | %s–%s h | %s h |" % (nom_d, nom_ens, which, fmt(ce + nb * fixe), fmt(lo + nb * fixe),
                                                                          fmt(hi + nb * fixe), fmt(ce + nb * 9.0)))
                tsv.append(["totaux", nom_d, nom_ens, which, "", "%.3f" % (ce + nb * fixe), "%.3f" % (lo + nb * fixe),
                            "%.3f" % (hi + nb * fixe), "%.3f" % (ce + nb * 9.0)])

    # hors formule du § 7 : test-retest (§ 3.2) ; le pilote (10 éléments par consigne) est déjà dans les coûts fixes (§ 7.1 : 1 h par consigne)
    md += ["", "## 3. Hors formule du § 7 : test-retest (premier lecteur, central)", "",
           "| campagne | doublons de retest (cœur + extension) | heures supplémentaires (central) |", "|---|---|---|"]
    for camp, nom in (("P1", "P1"), ("C5", "c5")):
        r = res[camp]
        ce = T_MIN[camp][1]
        h = h1(r["doublons_retest"], ce)
        md.append("| %s | %d | %s h |" % (nom, r["doublons_retest"], ("%.2f" % h).replace(".", ",")))
        tsv.append(["retest", "premier lecteur", nom, "", r["doublons_retest"], "%.3f" % h, "", "", ""])
    md += ["", "Les doublons comptés sont ceux du cœur et de l'extension (15 %) ; à 10 %, seuls ceux du cœur. Le pilote (10 éléments par consigne) est déjà "
           "compris dans les coûts fixes du § 7.1.",
           "Les éléments en attente de texte (c5 en) ne sont pas chiffrés à part : ils font partie de n.", "",
           "## 4. Ce que ces chiffres ne disent pas", "",
           "Le temps réel dépendra de l'annotateur, de l'outil et du pilote (§ 7.5). Les fourchettes sont larges à dessein. La majoration de 20 %",
           "est une hypothèse. La consigne remise rend obligatoire une remarque pour `indecidable`, pour un doute et pour une gêne : "
           "cela peut allonger le temps unitaire de P1 (0,75 min) au-delà de l'hypothèse centrale."]
    C.ecrire_texte(os.path.join(out, "tirage", "charge_p1_c5.md"), "\n".join(md) + "\n")
    C.ecrire_tsv(os.path.join(out, "tirage", "charge_p1_c5.tsv"),
                 ["tableau", "dispositif", "ensemble", "fraction_pct", "n", "heures_central", "heures_bas", "heures_haut",
                  "heures_central_avec_9h_fixes"], tsv)
    print("\n".join(md[:30]))


if __name__ == "__main__":
    main(sys.argv[1])
