"""Étape 3 : feuilles TSV vides à remettre (CAH.Q5 : TSV pour le pilote ; § 6, annexe A.1 et A.5) : un fichier par campagne et par lot.

    python3 -I 03_feuilles.py OUT

Lit OUT/cle/*_cle_tirage.tsv (seul lieu où l'identifiant d'origine et la strate existent) et OUT/population/*_contenu.jsonl.
Écrit : feuilles/{p1,c5}/{P1,C5}_<groupe>-lotNN.tsv, pilote/{P1,C5}_pilote.tsv, tirage/journal_remise.jsonl.
Les colonnes sont celles de la liste blanche de cah_commun (aucune colonne interdite) ; les colonnes de réponse sont vides.
Un élément sans texte disponible n'a pas de ligne (aucun texte n'est inventé) : il est listé dans cle/*_attente_texte.tsv.
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cah_commun as C


def charger_contenu(out, nom):
    return {r["id"]: r for r in (json.loads(l) for l in open(os.path.join(out, "population", "%s_contenu.jsonl" % nom), encoding="utf-8"))}


def ligne(camp, id_feuille, contenu):
    d = {"id_feuille": id_feuille}
    for c in C.COLONNES_CONTENU[camp]:
        d[c] = contenu[c]
    for c in C.COLONNES_REPONSE[camp]:
        d[c] = ""
    return [d[c] for c in C.COLONNES_FEUILLE[camp]]


def main(out):
    journal = []
    for camp, nom in (("P1", "p1"), ("C5", "c5")):
        contenu = charger_contenu(out, nom)
        _, cle = C.lire_tsv(os.path.join(out, "cle", "%s_cle_tirage.tsv" % nom))
        lots = {}
        for r in cle:
            lots.setdefault(r["lot"], []).append(r)
        for lot, rows in sorted(lots.items()):
            lignes = [ligne(camp, r["id_feuille"], contenu[r["id_origine"]]) for r in rows if r["texte_disponible"] == "1"]
            chemin = os.path.join(out, "feuilles", nom, "%s_%s.tsv" % (camp, lot))
            C.ecrire_tsv(chemin, C.COLONNES_FEUILLE[camp], lignes)
            journal.append({"campagne": camp, "evenement": "feuille", "lot": lot, "n_elements": len(lignes),
                            "n_ids_reserves_sans_texte": len(rows) - len(lignes), "somme_controle": "sha256:" + C.sha256_fichier(chemin)})
        _, pil = C.lire_tsv(os.path.join(out, "cle", "%s_cle_pilote.tsv" % nom))
        chemin = os.path.join(out, "pilote", "%s_pilote.tsv" % camp)
        C.ecrire_tsv(chemin, C.COLONNES_FEUILLE[camp], [ligne(camp, r["id_feuille"], contenu[r["id_origine"]]) for r in pil])
        journal.append({"campagne": camp, "evenement": "feuille", "lot": "pilote", "n_elements": len(pil),
                        "somme_controle": "sha256:" + C.sha256_fichier(chemin)})
    C.ecrire_jsonl(os.path.join(out, "tirage", "journal_remise.jsonl"), journal)
    for j in journal:
        print(j["campagne"], j["lot"], j["n_elements"])


if __name__ == "__main__":
    main(sys.argv[1])
