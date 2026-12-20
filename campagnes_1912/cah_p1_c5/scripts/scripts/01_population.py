"""Étape 1 : populations gelées P1 et c5 (§ 2.4 point 1), contenus des feuilles, éléments en attente de texte.

    python3 -I 01_population.py SRC OUT

SRC : copie locale (lecture seule) de la branche donnees/banc-graphes ; OUT : dossier de sortie (cah_p1_c5).
Écrit :
  population/{p1,c5}_population.tsv   id, statut, etiquette_finale, strates, grappe (triée par id, UTF-8 NFC, LF)
  population/{p1,c5}_contenu.jsonl    contenu des feuilles (jamais d'étiquette d'agent) pour les éléments au texte disponible
  population/empreintes.json          empreinte de population (SHA-256 du TSV), effectifs, sources
Arrête avec un code non nul si les comptes ne correspondent pas à ceux du § 1.1 (P1 : 915, 823, 92 ; c5 : 200, 194, 6).
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cah_commun as C
import cah_sources as S


def main(src, out):
    emp = {}
    for camp, lire, nom in (("P1", S.lire_p1, "p1"), ("C5", S.lire_c5, "c5")):
        pop, contenus, notes = lire(src)
        chemin = os.path.join(out, "population", "%s_population.tsv" % nom)
        C.ecrire_tsv(chemin, ["id", "statut", "etiquette_finale", "strates", "grappe"],
                     [[e["id"], e["statut"], e["etiquette_finale"], e["strates"], e["grappe"]] for e in sorted(pop, key=lambda e: e["id"])])
        C.ecrire_jsonl(os.path.join(out, "population", "%s_contenu.jsonl" % nom),
                       [dict(contenus[i], id=i) for i in sorted(contenus)])
        emp[camp] = {
            "fichier": "population/%s_population.tsv" % nom,
            "empreinte_population": "sha256:" + C.sha256_fichier(chemin),
            "N": len(pop),
            "accord": sum(1 for e in pop if e["statut"] == "accord"),
            "adjudique": sum(1 for e in pop if e["statut"] == "adjudique"),
            "elements_sans_texte": notes["sans_texte"],
        }
        if camp == "P1":
            emp[camp]["note"] = ("11 éléments en accord complet n'ont pas de texte dans la copie locale (lot_04 de la série A et lot_01 "
                                 "de la série B absents) ; ils restent dans la population gelée (N = 915) et dans le tirage.")
        else:
            emp[camp]["note"] = ("textes en positifs et négatifs absents (feuilles/en.json, retenue hors branche) ; textes en disponibles : "
                                 "entrées « indetermine » de la commande de production et 3 textes des désaccords.")
            emp[camp]["poids_origine_c5"] = {i: round(w, 6) for i, w in sorted(notes["poids_origine"].items())}
    C.ecrire_json(os.path.join(out, "population", "empreintes.json"), emp)
    for camp in emp:
        print(camp, emp[camp]["N"], emp[camp]["accord"], emp[camp]["adjudique"], "sans texte :", len(emp[camp]["elements_sans_texte"]))


if __name__ == "__main__":
    try:
        main(sys.argv[1], sys.argv[2])
    except S.EcartAuxComptes as e:
        sys.exit("ARRÊT (comptes différents du document, à remonter à l'orchestrateur) : %s" % e)
