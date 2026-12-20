"""Étape 5 : durée et charge humaine recalculées pour le dispositif retenu (CAH.Q1 et Q2 du 20/12 : un annotateur externe H1,
second lecteur ciblé H2, arbitrage indépendant H3 si nécessaire ; la propriétaire peut être arbitre de dernier recours),
par la formule du § 7 (annexe C) avec les effectifs RÉELS du tirage.

    python3 -I 05_charge.py OUT

Lit OUT/tirage/resume.json et OUT/cle/*_cle_tirage.tsv (comptes de doublons par groupe). Écrit OUT/tirage/charge_v2.md, charge_v2.tsv et
pouvoir_q10.tsv. Hypothèses du § 7.1 (aucune n'est mesurée) : temps unitaires bas / central / haut en minutes, majoration de 20 %,
coûts fixes par annotateur, second lecteur à 32 % de l'échantillon (15 % supposés contestés + 20 % de témoins parmi les 85 % restants),
10 % de ce qu'il lit va à l'arbitrage (3 × le temps unitaire). Les heures sont des heures-annotateur, pas des jours-calendrier ni un coût.
"""
import json
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cah_commun as C
import cah_analyse as A
from fractions import Fraction

T_MIN = {"P1": (0.5, 0.75, 1.5), "C5": (2.0, 3.0, 5.0)}   # § 7.1 : bas, central, haut (min par élément)
MAJORATION = 1.2                                           # § 7.1 : pauses, navigation, interruptions
PART_H2 = 0.32                                             # § 7.1 : 15 % contestés + 20 % × 85 % de témoins
PART_ARBITRAGE = 0.10                                      # § 7.1 : 10 % de ce que lit H2 va à l'arbitrage
PART_ARBITRAGE_HAUTE = 0.25                                # sensibilité (hypothèse, non du § 7) : les cas « H1 = agents ≠ H2 » s'ajoutent (CAH.Q13)
FACTEUR_ARBITRAGE = 3.0                                    # § 7.1 : 3 × le temps unitaire
FIXE_PRISE_EN_MAIN = 2.0                                   # § 7.1 : 2 h de prise en main de l'outil
FIXE_PAR_CONSIGNE = 1.0                                    # § 7.1 : 1 h par consigne (lecture + pilote)
SEANCE_H = 1.5                                             # § 5.0 : séances de 90 minutes au plus
N_SIM_POUVOIR = 600                                        # simulations du pouvoir sur le plan réel (graine fixe : octets reproductibles)
SEANCES_PAR_SEMAINE = 3                                    # hypothèse de calendrier (non du § 7), à remplacer par la disponibilité réelle


def h1(n, t):
    return n * t * MAJORATION / 60.0


def h2(n, t):
    return n * PART_H2 * t * MAJORATION / 60.0


def h3(n, t, part=PART_ARBITRAGE):
    return n * PART_H2 * part * FACTEUR_ARBITRAGE * t * MAJORATION / 60.0


def dispositif_A(n, t):
    """Annexe C : h1 + n × 0,32 × t × 1,2 / 60 × (1 + 0,10 × 3) = H1 + H2 + H3."""
    return h1(n, t) + h2(n, t) + h3(n, t)


def fmt(x):
    return ("%.1f" % x).replace(".", ",")


def retests(out):
    res = {}
    for camp, nom in (("P1", "p1"), ("C5", "c5")):
        _, cle = C.lire_tsv(os.path.join(out, "cle", "%s_cle_tirage.tsv" % nom))
        res[camp] = {g: sum(1 for r in cle if r["temoin"] == "1" and r["echantillon"] == g) for g in ("coeur", "extension")}
    return res


def main(out):
    res = json.load(open(os.path.join(out, "tirage", "resume.json"), encoding="utf-8"))
    rt = retests(out)
    n = {"10": {c: res[c]["n_10"] for c in ("P1", "C5")}, "15": {c: res[c]["n_15"] for c in ("P1", "C5")}}
    dbl = {"10": {c: rt[c]["coeur"] for c in rt}, "15": {c: rt[c]["coeur"] + rt[c]["extension"] for c in rt}}
    fixe = FIXE_PRISE_EN_MAIN + FIXE_PAR_CONSIGNE * 2
    md = ["# Durée et charge humaine du dispositif retenu (CAH.Q1, Q2 ; § 7 de docs/CONTRE_ANNOTATION_HUMAINE.md) avec les effectifs réels", "",
          "> **Estimation de plan, non mesurée.** Aucun humain n'a annoté. Les temps unitaires sont des hypothèses du § 7.1 ; le pilote les remplacera.",
          "> Heures = heures-annotateur (majoration de 20 % pour pauses et interruptions comprise) ; ni jours-calendrier, ni coût.", "",
          "Dispositif A : H1 (annotateur externe) lit tout l'échantillon ; H2 (second lecteur ciblé, autre personne que H1, à l'aveugle de H1) lit 32 %",
          "(les éléments où H1 ≠ agents, plus 20 % de témoins tirés parmi les autres) ; H3 (troisième lecteur indépendant, à l'aveugle de H1, H2 et des",
          "agents) lit les éléments à départager (CAH.Q13), supposés 10 % de ce que lit H2, à 3 × le temps unitaire (§ 7.1). La propriétaire, arbitre de",
          "dernier recours (H4), n'est pas comptée : elle n'intervient que si H3 ne peut pas trancher.", "",
          "Formules (annexe C) : H1 = n × t × 1,2 / 60 ; H2 = n × 0,32 × t × 1,2 / 60 ; H3 = n × 0,32 × 0,10 × 3 t × 1,2 / 60 (A = H1 + H2 + H3). Temps",
          "unitaires bas / central / haut : P1 0,5 / 0,75 / 1,5 min ; c5 2 / 3 / 5 min. Coûts fixes par annotateur : 2 h de prise en main + 1 h par consigne",
          "× 2 consignes = **4 h** (le § 7.1 en compte 9 pour 7 consignes ; avec 9 h, ajouter 5 h par annotateur).", ""]
    tsv = []
    for fr, etiq in (("15", "15 % (fraction décidée, cœur + extension)"), ("10", "10 % (cœur seul, emboîté)")):
        md += ["## Éléments et heures à %s" % etiq, "",
               "| campagne | n | doublons de retest | H1 central (bas–haut) | H2 central | H3 central (arbitrage à 25 % : variante) |", "|---|---|---|---|---|---|"]
        tot = {r: [0.0, 0.0, 0.0] for r in ("H1", "H2", "H3", "H3h")}
        for camp in ("P1", "C5"):
            lo, ce, hi = T_MIN[camp]
            nn, dd = n[fr][camp], dbl[fr][camp]
            md.append("| %s | %d | %d | %s (%s–%s) | %s | %s (%s) |" % (camp, nn, dd, fmt(h1(nn + dd, ce)), fmt(h1(nn + dd, lo)), fmt(h1(nn + dd, hi)),
                                                                          fmt(h2(nn, ce)), fmt(h3(nn, ce)), fmt(h3(nn, ce, PART_ARBITRAGE_HAUTE))))
            for j, t in enumerate((lo, ce, hi)):
                tot["H1"][j] += h1(nn + dd, t)
                tot["H2"][j] += h2(nn, t)
                tot["H3"][j] += h3(nn, t)
                tot["H3h"][j] += h3(nn, t, PART_ARBITRAGE_HAUTE)
            tsv.append([fr, camp, nn, dd, "%.3f" % h1(nn + dd, ce), "%.3f" % h2(nn, ce), "%.3f" % h3(nn, ce), "%.3f" % h3(nn, ce, PART_ARBITRAGE_HAUTE)])
        md += ["", "Totaux P1 + c5 (heures de travail, coûts fixes de 4 h par personne compris) :", "",
               "| rôle | central | bas–haut | séances de 90 min (central) | semaines à %d séances par semaine (hypothèse) |" % SEANCES_PAR_SEMAINE, "|---|---|---|---|---|"]
        for r, nom in (("H1", "H1, premier lecteur (retest compris)"), ("H2", "H2, second lecteur ciblé"), ("H3", "H3, arbitrage indépendant (10 % de H2)")):
            lo_, ce_, hi_ = (x + fixe for x in tot[r])
            md.append("| %s | %s h | %s–%s h | %d | %s |" % (nom, fmt(ce_), fmt(lo_), fmt(hi_), math.ceil(ce_ / SEANCE_H), fmt(math.ceil(ce_ / SEANCE_H) / SEANCES_PAR_SEMAINE)))
            tsv.append([fr, "total", r, "", "%.3f" % ce_, "%.3f" % lo_, "%.3f" % hi_, ""])
        ce_tot = sum(tot[r][1] for r in ("H1", "H2", "H3")) + 3 * fixe
        lo_tot = sum(tot[r][0] for r in ("H1", "H2", "H3")) + 3 * fixe
        hi_tot = sum(tot[r][2] for r in ("H1", "H2", "H3")) + 3 * fixe
        ce_h = sum(tot[r][1] for r in ("H1", "H2", "H3h")) + 3 * fixe
        md += ["", "**Total des trois lecteurs : %s h central (%s–%s h)** ; avec 25 %% de la lecture de H2 à l'arbitrage : %s h ; H3 doit être "
               "distinct de H1 et de H2 (aveugle de l'un et de l'autre)." % (fmt(ce_tot), fmt(lo_tot), fmt(hi_tot), fmt(ce_h)), ""]
        tsv.append([fr, "total", "H1+H2+H3", "", "%.3f" % ce_tot, "%.3f" % lo_tot, "%.3f" % hi_tot, "%.3f" % ce_h])
    md += ["## Contraintes de calendrier imposées par le protocole (plancher, non estimation de disponibilité)", "",
           "- Test-retest : le dernier lot de chaque groupe (cœur, extension) est livré à H1 au moins 7 jours après les lots précédents du groupe (§ 3.2) :",
           "  H1 ne peut donc pas terminer en moins de 8 jours après sa première séance.",
           "- H2 ne reçoit ses feuilles qu'après le retour complet de H1 (la sélection des éléments contestés en dépend) ; H3 après le retour de H2.",
           "  Le dispositif compte donc au moins trois phases successives.",
           "- Séances de 90 minutes au plus (§ 5.0) : un lot de c5 (22 lignes au plus, 3 min × 1,2) tient en une séance ; un lot de P1 (51 lignes au plus) aussi.", "",
           "## Ce que ces chiffres ne disent pas", "",
           "Le temps réel dépendra de l'annotateur, de l'outil et du pilote (§ 7.5). Les fourchettes sont larges à dessein. La remarque obligatoire pour `indecidable`,",
           "un doute et une gêne peut allonger le temps unitaire de P1 (0,75 min) au-delà de l'hypothèse centrale. La part d'arbitrage (10 %) est celle du § 7.1 :",
           "avec la règle de CAH.Q13 (le cas « H1 = agents ≠ H2 » passe aussi à H3), elle peut être plus élevée ; la variante à 25 % le montre.", ""]
    C.ecrire_texte(os.path.join(out, "tirage", "charge_v2.md"), "\n".join(md))
    C.ecrire_tsv(os.path.join(out, "tirage", "charge_v2.tsv"),
                 ["fraction_pct", "campagne_ou_total", "n_ou_role", "doublons", "heures_central", "heures_h2_ou_bas", "heures_h3_ou_haut", "heures_h3_variante_25pct"], tsv)

    # --- pouvoir du critère Q10 (CAH.Q10) : probabilité que la borne basse dépasse 5 % selon le taux vrai d'erreur sur les accords
    # (a) binomiale à n_eff donné (hypothèse de deff), aux deux paliers ; (b) simulation sur le plan réel (poids, grappes, estimateur du protocole)
    lignes, plan_l = [], []
    unites_acc = {}
    for camp, nom in (("P1", "p1"), ("C5", "c5")):
        _, cle = C.lire_tsv(os.path.join(out, "cle", "%s_cle_tirage.tsv" % nom))
        for palier in ("15", "10"):
            u = [{"id": r["id_origine"], "w": float(1 / Fraction(r["pi_%s_exact" % palier])), "e": 0, "grappes": C.decoder_cles(r["grappe"])}
                 for r in cle if r["temoin"] == "0" and r["statut"] == "accord" and r["texte_disponible"] == "1" and r["pi_%s_exact" % palier] != ""]
            unites_acc[(camp, palier)] = u
            na = len(u)
            for deff in (1.0, 1.5, 2.0):
                ne = na / deff
                lignes.append([camp, palier, na, "%.1f" % deff, "%.1f" % ne] + ["%.3f" % A.pouvoir_q10(ne, p) for p in (0.05, 0.10, 0.15, 0.20, 0.30)])
            noms = ["lemme", "synset"] if camp == "P1" else ["texte", "famille"]
            W = sum(x["w"] for x in u)
            kish = na * sum(x["w"] ** 2 for x in u) / (W * W)
            sims = [A.pouvoir_q10_plan(u, p, noms, N_SIM_POUVOIR, croiser=(camp == "C5")) for p in (0.05, 0.10, 0.15, 0.20, 0.30)]
            plan_l.append([camp, palier, na, "%.3f" % kish, "%.3f" % sims[1][1]] + ["%.3f" % x[0] for x in sims] + [N_SIM_POUVOIR])
    C.ecrire_tsv(os.path.join(out, "tirage", "pouvoir_q10.tsv"),
                 ["campagne", "palier", "n_accords", "deff", "n_eff", "p_declenche_si_5pct", "si_10pct", "si_15pct", "si_20pct", "si_30pct"], lignes)
    C.ecrire_tsv(os.path.join(out, "tirage", "pouvoir_q10_plan.tsv"),
                 ["campagne", "palier", "n_accords", "deff_kish_poids", "deff_moyen_simule_a_10pct", "p_declenche_si_5pct", "si_10pct", "si_15pct", "si_20pct", "si_30pct",
                  "n_simulations"], plan_l)
    print("\n".join(md[:24]))


if __name__ == "__main__":
    main(sys.argv[1])
