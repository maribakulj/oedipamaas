"""Étape 1 : populations gelées P1 et c5 (19/12) (§ 2.4 point 1), contenus des feuilles, éléments en attente de texte.

    python3 -I 01_population.py SRC_P1 SRC_C5 OUT

SRC_P1 : copie locale (lecture seule) de la branche donnees/banc-graphes ; SRC_C5 : campagne c5 du 19/12 (lecture seule) ; OUT : cah_v2.
Écrit :
  population/{p1,c5}_population.tsv   id, statut, etiquette_finale, strates, grappe (triée par id, UTF-8 NFC, LF)
  population/{p1,c5}_contenu.jsonl     contenu des feuilles (jamais d'étiquette d'agent) pour les éléments au texte disponible
  population/c5_poids_origine.tsv      poids d'inclusion de la campagne c5 du 19/12 (informatif, hors tirage)
  population/empreintes.json           empreinte de population (SHA-256 du TSV), effectifs, notes
Arrête avec un code non nul si les comptes ne correspondent pas à ceux du contrat (P1 : 915, 823, 92 ; c5 : 334 dont 1 réemploi).
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cah_commun as C
import cah_sources as S


def main(src_p1, src_c5, out):
    emp = {}
    p1 = S.lire_p1(src_p1)
    c5 = S.lire_c5(src_p1, src_c5)
    for camp, (pop, contenus, notes), nom in (("P1", p1, "p1"), ("C5", c5, "c5")):
        chemin = os.path.join(out, "population", "%s_population.tsv" % nom)
        C.ecrire_tsv(chemin, ["id", "statut", "etiquette_finale", "strates", "grappe"],
                     [[e["id"], e["statut"], e["etiquette_finale"], e["strates"], e["grappe"]] for e in sorted(pop, key=lambda e: e["id"])])
        C.ecrire_jsonl(os.path.join(out, "population", "%s_contenu.jsonl" % nom), [dict(contenus[i], id=i) for i in sorted(contenus)])
        emp[camp] = {
            "fichier": "population/%s_population.tsv" % nom,
            "empreinte_population": "sha256:" + C.sha256_fichier(chemin),
            "N": len(pop),
            "accord": sum(1 for e in pop if e["statut"] == "accord"),
            "adjudique": sum(1 for e in pop if e["statut"] == "adjudique"),
            "elements_sans_texte": notes["sans_texte"],
        }
    emp["P1"]["note"] = ("11 éléments en accord complet n'ont pas de texte dans la copie locale (lot_04 de la série A et lot_01 de la série B "
                         "absents) ; ils restent dans la population gelée (N = 915) et dans le tirage ; un élément tiré sans texte est listé "
                         "dans cle/p1_attente_texte.tsv et n'a pas de ligne de feuille (aucun texte inventé).")
    emp["C5"]["note"] = ("campagne du 19/12 : 333 couples nouveaux + 1 réemploi du 14/12 (qui garde sa référence du 14/12 : accord, juste, "
                         "adequate) ; tous les textes sont disponibles. Statut = accord si même réponse ET même spécificité avant adjudication.")
    emp["C5"]["reemploi_1412"] = {"id": c5[2]["reemploi"], "reference": c5[2]["reference_reemploi"]}
    emp["C5"]["adjudiques_reponse_identique_specificite_differente"] = len(c5[2]["adjudiques_specificite_seule"])
    emp["C5"]["ecarts_libelles_feuille_vs_base_iconclass"] = c5[2]["ecarts_libelles_vs_base"]
    C.ecrire_tsv(os.path.join(out, "population", "c5_poids_origine.tsv"), ["id", "poids_c5", "poids_c5_fraction", "phase_c5"],
                 [[i, "%.6f" % p[0], p[1], p[2]] for i, p in sorted(c5[2]["poids_c5"].items())])
    C.ecrire_json(os.path.join(out, "population", "empreintes.json"), emp)
    for camp in emp:
        print(camp, emp[camp]["N"], emp[camp]["accord"], emp[camp]["adjudique"], "sans texte :", len(emp[camp]["elements_sans_texte"]))


if __name__ == "__main__":
    try:
        main(sys.argv[1], sys.argv[2], sys.argv[3])
    except S.EcartAuxComptes as e:
        sys.exit("ARRÊT (comptes différents du contrat, à remonter à l'orchestrateur) : %s" % e)
