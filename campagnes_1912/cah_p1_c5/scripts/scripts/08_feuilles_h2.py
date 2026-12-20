"""Dispositif A (§ 3.2) : feuilles du second lecteur H2, construites APRÈS le retour de H1.

    python3 -I 08_feuilles_h2.py OUT CAMP DEST H1_REMPLI [H1_REMPLI ...]

H2 annote, en aveugle (de H1 aussi), deux groupes mêlés : (a) les éléments où H1 ≠ étiquette finale des agents (ou `ne_sait_pas` = 1,
§ 3.3), (b) 20 % des autres, tirés par hachage de la graine effective (pour qu'il ne sache pas lesquels sont contestés). Le test-retest
(doublons, temoin = 1) n'est pas relu par H2 ; la première présentation de H1 fait foi. Les feuilles de H2 ont les mêmes colonnes
(liste blanche) et les mêmes id_feuille que celles de H1 ; l'ordre est une permutation seedée indépendante du groupe.
La sélection (groupe de chaque élément) est écrite dans DEST/cle_h2_<camp>.tsv : fichier de clé, jamais remis à H2.
Les feuilles de H1 remplies sont d'abord contrôlées (06_controle.py --rempli) et hachées au journal par l'orchestrateur.
"""
import json
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cah_commun as C
import cah_tirage as T

FRACTION_TEMOINS_H2 = 0.20      # § 3.2, dispositif A : 20 % tirés au hasard parmi les autres


def construire_h2(out, camp, dest, fichiers_h1):
    nom = "p1" if camp == "P1" else "c5"
    _, cle = C.lire_tsv(os.path.join(out, "cle", "%s_cle_tirage.tsv" % nom))
    pop_path = os.path.join(out, "population", "%s_population.tsv" % nom)
    seed = C.graine_effective(camp, "sha256:" + C.sha256_fichier(pop_path))
    contenu = {json.loads(l)["id"]: json.loads(l) for l in open(os.path.join(out, "population", "%s_contenu.jsonl" % nom), encoding="utf-8")}
    reponses = {}
    for f in fichiers_h1:
        _, rows = C.lire_tsv(f)
        for r in rows:
            reponses[r["id_feuille"]] = r
    premiers = [r for r in cle if r["temoin"] == "0" and r["texte_disponible"] == "1"]
    manquants = [r["id_feuille"] for r in premiers if r["id_feuille"] not in reponses]
    if manquants:
        raise SystemExit("ARRÊT : éléments absents des feuilles de H1 : %s" % manquants[:5])
    contestes, autres = [], []
    for r in premiers:
        a = reponses[r["id_feuille"]]
        if a["ne_sait_pas"] == "1" or a["reponse"] != r["etiquette_finale"]:
            contestes.append(r)
        else:
            autres.append(r)
    k = int(math.ceil(FRACTION_TEMOINS_H2 * len(autres) - 1e-9))
    temoins = sorted(autres, key=lambda r: (C.cle_hachee(seed, "h2-temoins", r["id_origine"]), r["id_origine"]))[:k]
    choisis = contestes + temoins
    groupe = {r["id_feuille"]: "conteste" for r in contestes}
    groupe.update({r["id_feuille"]: "temoin" for r in temoins})
    choisis.sort(key=lambda r: (C.cle_hachee(seed, "h2-ordre", r["id_origine"]), r["id_origine"]))
    L = C.TAILLE_LOT[camp]
    lots = [choisis[i:i + L] for i in range(0, len(choisis), L)]
    for n, lot in enumerate(lots, 1):
        lignes = []
        for r in lot:
            d = {"id_feuille": r["id_feuille"]}
            d.update({c: contenu[r["id_origine"]][c] for c in C.COLONNES_CONTENU[camp]})
            lignes.append([d.get(c, "") for c in C.COLONNES_FEUILLE[camp]])
        C.ecrire_tsv(os.path.join(dest, "%s_H2-lot%02d.tsv" % (camp, n)), C.COLONNES_FEUILLE[camp], lignes)
    C.ecrire_tsv(os.path.join(dest, "cle_h2_%s.tsv" % camp), ["id_feuille", "id_origine", "groupe", "reponse_h1", "etiquette_finale"],
                 [[r["id_feuille"], r["id_origine"], groupe[r["id_feuille"]], reponses[r["id_feuille"]]["reponse"], r["etiquette_finale"]]
                  for r in sorted(choisis, key=lambda r: r["id_feuille"])])
    return {"contestes": len(contestes), "temoins": len(temoins), "lots": len(lots)}


if __name__ == "__main__":
    print(construire_h2(sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4:]))
