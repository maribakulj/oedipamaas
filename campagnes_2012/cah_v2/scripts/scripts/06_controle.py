"""Étape 6 : script de contrôle mécanique avant remise des feuilles (§ 2.6, points 1 à 8) et à la réception (§ 6, « Réception »).

    python3 -I 06_controle.py OUT                      contrôle du dossier produit (code de sortie 1 si un contrôle échoue)
    python3 -I 06_controle.py OUT --rempli CAMP GABARIT REMPLI
                                                       contrôle de forme d'une feuille remplie : colonnes, valeurs permises,
                                                       présence de tous les éléments (CAMP = P1 ou C5)

Contrôles du dossier (numérotation du § 2.6) :
  1. l'empreinte de population recalculée égale celle du journal ; la graine effective aussi ;
  2. le tirage rejoué donne la même liste ; le préfixe à 10 % est inclus dans celui à 15 % (et c'est un préfixe de la séquence) ;
  3. les colonnes de chaque feuille sont exactement celles de la liste blanche (annexe A) ; aucun nom de colonne interdit (§ 6) ;
  4. aucune cellule de feuille ne contient d'étiquette d'agent, de motif d'agent, de justification d'agent, de code de strate, de
     mot « accord » ou « adjudication », de nom de source (DBnary, WOLF) ni de nom de règle ;
  5. les identifiants de feuille sont opaques (aucun identifiant d'origine ne figure dans les feuilles ni les consignes) ;
  6. l'ordre de présentation est la permutation seedée rejouée, indépendante du statut et de l'étiquette ;
  7. la clé de tirage n'est ni dans le dossier remis, ni référencée par lui ;
  8. les sommes de contrôle des feuilles écrites au journal sont celles des fichiers.
Contrôles complémentaires : tous les éléments tirés (au texte disponible) figurent sur une feuille ; les éléments sans texte sont
listés et n'ont pas de ligne ; le pilote est hors échantillon ; les doublons du retest sont dans un lot postérieur ; les consignes
reproduisent mot pour mot la consigne gelée.
"""
import json
import os
import re
import sys
from fractions import Fraction

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cah_commun as C
import cah_plan as T
import cah_remise as R
import cah_reception as E

RE_ID_FEUILLE = re.compile(r"^H(P1|C5)-(\d{4}|P\d{2})$")
RE_HEX8 = re.compile(r"\b[0-9a-f]{8}\b")
MOTS_FUITE_CONTENU = re.compile(r"DBnary|\bWOLF\b|adjudic|\bstrate\b|\bS[12]\b")
MOTS_FUITE_STRICTS = re.compile(r"accord|adjudic|DBnary|WOLF", re.I)
ETIQUETTES_AGENTS = {"oui", "non", "indecidable", "juste", "fausse", "adequate", "trop_generale", "concordant", "adjudique", "autre_sens",
                     "sens_voisin", "autre_categorie", "autre_casse", "mot_absent", "autre"}


class Rapport:
    def __init__(self):
        self.lignes, self.echecs = [], 0

    def ok(self, nom, cond, detail=""):
        self.lignes.append(("OK  " if cond else "ECHEC", nom, detail))
        if not cond:
            self.echecs += 1


def mots_colonne(nom):
    return set(re.split(r"[^a-z0-9]+", nom.lower()))


def colonnes_interdites(colonnes):
    """§ 6 : colonnes interdites. `motif` est une colonne de RÉPONSE de l'humain (liste blanche), pas un motif d'agent."""
    bad = []
    for c in colonnes:
        if c in C.COLONNES_REPONSE_P1 or c in C.COLONNES_REPONSE_C5:
            continue
        mots = mots_colonne(c)
        for m in C.MOTS_COLONNES_INTERDITES:
            if m in mots or (len(m) > 4 and m in c.lower()):
                bad.append((c, m))
    return bad


def controler_dossier(out):
    rap = Rapport()
    journal = [json.loads(l) for l in open(os.path.join(out, "tirage", "journal_tirage.jsonl"), encoding="utf-8")]
    remise = [json.loads(l) for l in open(os.path.join(out, "tirage", "journal_remise.jsonl"), encoding="utf-8")]
    contenu_cfg = {}
    tous_ids_origine = set()
    textes_remis = []          # (chemin, texte) pour les contrôles 5 et 7
    for camp, nom in (("P1", "p1"), ("C5", "c5")):
        cfg = T.CONFIG[camp]
        _, pop = C.lire_tsv(os.path.join(out, "population", "%s_population.tsv" % nom))
        emp = "sha256:" + C.sha256_fichier(os.path.join(out, "population", "%s_population.tsv" % nom))
        tous_ids_origine |= {e["id"] for e in pop}
        evts = [j for j in journal if j["campagne"] == camp and j["evenement"] == "tirage"]
        # 1
        rap.ok("%s 1 empreinte de population = journal" % camp, all(j["empreinte_population"] == emp for j in evts) and len(evts) == 2)
        seed = C.graine_effective(camp, emp)
        rap.ok("%s 1 graine effective recalculée = journal" % camp, all(j["graine_effective"] == "sha256:" + seed for j in evts)
               and all(j["graine_publique"] == C.GRAINE_PUBLIQUE for j in evts))
        # 2 : rejeu
        N = len(pop)
        cellules, _ = T.construire_cellules(camp, pop)
        tailles, tailles_base = T.tailles_paliers(camp, cellules, N)
        res = T.tirer(camp, pop, seed, tailles, cellules)
        _, cle = C.lire_tsv(os.path.join(out, "cle", "%s_cle_tirage.tsv" % nom))
        cle_ech = {r["id_origine"] for r in cle}
        rap.ok("%s 2 tirage rejoué = liste de la clé (15 %%)" % camp, cle_ech == res["15"]["echantillon"])
        rap.ok("%s 2 10 %% inclus dans 15 %%" % camp, res["10"]["echantillon"] <= res["15"]["echantillon"])
        ids10 = {r["id_origine"] for r in cle if r["pi_10"] != ""}
        rap.ok("%s 2 10 %% de la clé = 10 %% rejoué" % camp, ids10 == res["10"]["echantillon"])
        # préfixe : l'échantillon d'une fraction = préfixe de longueur n_h(f) de la séquence (clés SHA-256) de chaque cellule
        prefixe = True
        for p in ("10", "15"):
            alloc = T.allouer(cellules, tailles[p])
            union = set()
            for k, membres in cellules.items():
                union |= set(T.sequence_cellule(seed, membres)[:alloc.get(k, 0)])
            if union != res[p]["echantillon"]:
                prefixe = False
        rap.ok("%s 2 chaque échantillon est le préfixe n_h(f) de la séquence de clés de sa cellule (aucun complément ajouté)" % camp, prefixe)
        # CAH.Q14 : π exacte = n_h / N_h, écrite dans la clé en fraction, sans écart d'arrondi
        alloc15 = T.allouer(cellules, tailles["15"])
        alloc10 = T.allouer(cellules, tailles["10"])
        par_nom = {T.nom_cellule(k): k for k in cellules}
        exact = True
        for r in cle:
            k = par_nom[r["cellule"]]
            f15 = Fraction(alloc15[k], len(cellules[k]))
            ok = r["pi_15_exact"] == "%d/%d" % (f15.numerator, f15.denominator)
            if r["pi_10"] != "":
                f10 = Fraction(alloc10[k], len(cellules[k]))
                ok = ok and r["pi_10_exact"] == "%d/%d" % (f10.numerator, f10.denominator)
            exact = exact and ok
        rap.ok("%s 2 π de la clé (10 %% et 15 %%) = n_h / N_h de sa cellule (exacte par construction)" % camp, exact)
        # CAH.Q3 : plancher
        rap.ok("%s 2 effectifs : plancher (%d) respecté ; 10 %% = %d (avant minima %d), 15 %% = %d (avant minima %d)" % (
                   camp, cfg["plancher"]["15"], tailles["10"], tailles_base["10"], tailles["15"], tailles_base["15"]),
               len(res["10"]["echantillon"]) == tailles["10"] >= max(cfg["plancher"]["10"], tailles_base["10"]) and
               len(res["15"]["echantillon"]) == tailles["15"] >= max(cfg["plancher"]["15"], tailles_base["15"]))
        # JOURNAL.md entrée 7, point 1 : minimum de 6 par cellule d'accord (3 pour les adjudiqués), total majoré du strict nécessaire
        minima_ok, strict_ok = True, True
        for p in ("10", "15"):
            alloc_p = T.allouer(cellules, tailles[p])
            for k, v in cellules.items():
                m = C.MIN_ACCORD_PAR_CELLULE if dict(k)["statut"][0] == "accord" else C.MIN_PAR_CELLULE
                nb = len({e["id"] for e in v} & res[p]["echantillon"])
                minima_ok = minima_ok and nb == alloc_p[k] >= min(m, len(v))
            if tailles[p] > tailles_base[p]:       # le total précédent ne permet pas les minima : l'allocation lève l'erreur
                try:
                    T.allouer(cellules, tailles[p] - 1)
                    strict_ok = False
                except ValueError:
                    pass
        rap.ok("%s 2 minima par cellule respectés dans l'échantillon (accords 6, adjudiqués 3, ou la cellule entière)" % camp, minima_ok)
        rap.ok("%s 2 total majoré du strict nécessaire seulement (aucun total intermédiaire ne convient)" % camp, strict_ok)
        # § 2.4 point 6 : aucune modalité de plus de 30 éléments sans représentant (le complément n'est pas appliqué)
        rap.ok("%s 2 aucune modalité de plus de 30 éléments sans représentant (complément non déclenché)" % camp,
               not any(c["non_representee"] for c in T.controle_couverture(camp, pop, cellules, alloc15, res["15"]["echantillon"])))
        pilote = {r["id_origine"] for r in C.lire_tsv(os.path.join(out, "cle", "%s_cle_pilote.tsv" % nom))[1]}
        rap.ok("%s 2 pilote disjoint de l'échantillon" % camp, not (pilote & cle_ech) and len(pilote) == C.TAILLE_PILOTE)

        # 6 : rejeu du plan de remise
        ids_contenu = {json.loads(l)["id"] for l in open(os.path.join(out, "population", "%s_contenu.jsonl" % nom), encoding="utf-8")}
        dispo = {e["id"]: e["id"] in ids_contenu for e in pop}
        plan = R.planifier_groupe(camp, "coeur", sorted(res["10"]["echantillon"]), dispo, seed, 1)
        plan += R.planifier_groupe(camp, "extension", sorted(res["15"]["echantillon"] - res["10"]["echantillon"]), dispo, seed, len(plan) + 1)
        rejoue = [(p["id_feuille"], p["id_origine"], p["lot"], p["temoin"]) for p in plan]
        lu = [(r["id_feuille"], r["id_origine"], r["lot"], int(r["temoin"])) for r in cle]
        rap.ok("%s 6 ordre de présentation = permutation seedée rejouée" % camp, rejoue == lu)
        # retest : original dans un lot antérieur au doublon
        pos_lot = {}
        for r in cle:
            pos_lot.setdefault((r["id_origine"], r["temoin"]), r["lot"])
        retest_ok = all(pos_lot[(i, 0)] < pos_lot[(i, 1)] for (i, t) in list(pos_lot) if t == 1)
        rap.ok("%s 3.2 doublons du test-retest dans un lot postérieur à l'original" % camp, retest_ok)
        # 5 : opacité des identifiants de feuille
        idsf = [r["id_feuille"] for r in cle]
        rap.ok("%s 5 id_feuille uniques, au format opaque" % camp, len(set(idsf)) == len(idsf) and all(RE_ID_FEUILLE.match(i) for i in idsf))
        rap.ok("%s 5 aucun id_feuille ne vaut un identifiant d'origine" % camp, not (set(idsf) & tous_ids_origine))
        # présence de tous les éléments
        feuilles_rows = {}
        for f in sorted(os.listdir(os.path.join(out, "feuilles", nom))):
            cols, rows = C.lire_tsv(os.path.join(out, "feuilles", nom, f))
            # 3
            rap.ok("%s 3 colonnes de %s = liste blanche" % (camp, f), cols == C.COLONNES_FEUILLE[camp])
            rap.ok("%s 3 aucun nom de colonne interdit dans %s" % (camp, f), not colonnes_interdites(cols), str(colonnes_interdites(cols)))
            for r in rows:
                feuilles_rows[r["id_feuille"]] = (f, r)
        cols_p, rows_p = C.lire_tsv(os.path.join(out, "pilote", "%s_pilote.tsv" % camp))
        rap.ok("%s 3 colonnes du pilote = liste blanche" % camp, cols_p == C.COLONNES_FEUILLE[camp])
        attendus = {r["id_feuille"] for r in cle if r["texte_disponible"] == "1"}
        rap.ok("%s tous les éléments au texte disponible sont sur une feuille, une seule fois" % camp, set(feuilles_rows) == attendus and
               sum(len(C.lire_tsv(os.path.join(out, "feuilles", nom, f))[1]) for f in os.listdir(os.path.join(out, "feuilles", nom))) == len(attendus))
        _, att = C.lire_tsv(os.path.join(out, "cle", "%s_attente_texte.tsv" % nom))
        rap.ok("%s éléments en attente de texte = ceux de la clé sans texte, sans ligne de feuille" % camp,
               {r["id_feuille"] for r in att} == {r["id_feuille"] for r in cle if r["texte_disponible"] == "0"} and
               not ({r["id_feuille"] for r in att} & set(feuilles_rows)))
        tout_contenu = {json.loads(l)["id"]: json.loads(l) for l in open(os.path.join(out, "population", "%s_contenu.jsonl" % nom), encoding="utf-8")}
        par_idf = {r["id_feuille"]: r["id_origine"] for r in cle}
        coherent = all(all(r[c] == tout_contenu[par_idf[idf]][c] for c in C.COLONNES_CONTENU[camp]) for idf, (f, r) in feuilles_rows.items())
        rap.ok("%s contenu de chaque ligne = contenu gelé de l'élément" % camp, coherent)
        # 4 : contenu des cellules
        fuite, fuite_strict, reponses_vides, pattern_ok = [], [], True, True
        contenu_cols = set(C.COLONNES_CONTENU[camp])
        toutes = [(f, r) for (f, r) in feuilles_rows.values()] + [("pilote", r) for r in rows_p]
        for f, r in toutes:
            for c, v in r.items():
                if c in C.COLONNES_REPONSE[camp] and v != "":
                    reponses_vides = False
                if c not in contenu_cols and c not in C.COLONNES_REPONSE[camp] and MOTS_FUITE_STRICTS.search(v):
                    fuite_strict.append((f, c, v))
                if c in contenu_cols and (MOTS_FUITE_CONTENU.search(v) or RE_HEX8.search(v) and set(RE_HEX8.findall(v)) & tous_ids_origine):
                    fuite.append((f, c))
                if v in ETIQUETTES_AGENTS and c not in C.COLONNES_REPONSE[camp]:
                    fuite_strict.append((f, c, v))
            if camp == "P1" and r["categorie"] not in ("nom", "verbe", "adjectif"):
                pattern_ok = False
            if camp == "C5" and r["langue"] not in ("fr", "en"):
                pattern_ok = False
            if not RE_ID_FEUILLE.match(r["id_feuille"]):
                pattern_ok = False
        rap.ok("%s 4 colonnes de réponse vides sur les gabarits" % camp, reponses_vides)
        rap.ok("%s 4 aucune étiquette, motif, source, « accord » ou « adjudication » hors colonnes de contenu" % camp, not fuite_strict, str(fuite_strict[:3]))
        rap.ok("%s 4 aucun nom de source, code de strate ou identifiant d'origine dans les colonnes de contenu" % camp, not fuite, str(fuite[:3]))
        rap.ok("%s 4 valeurs de catégorie/langue/id_feuille conformes" % camp, pattern_ok)
        # 5 : identifiants d'origine dans les feuilles
        ids_trouves = set()
        for f, r in toutes:
            for v in r.values():
                ids_trouves |= set(RE_HEX8.findall(v)) & tous_ids_origine
        rap.ok("%s 5 aucun identifiant d'origine dans les feuilles" % camp, not ids_trouves, str(sorted(ids_trouves)[:3]))
    # 7 : la clé n'est ni dans le dossier remis ni référencée par lui
    remis = []
    for d in ("feuilles", "pilote", "consignes"):
        for racine, _, fichiers in os.walk(os.path.join(out, d)):
            for f in fichiers:
                remis.append(os.path.join(racine, f))
    rap.ok("7 aucun fichier remis ne porte le nom d'une clé", not [f for f in remis if re.search(r"cle|tirage|population", os.path.basename(f), re.I)])
    refs = []
    for f in remis:
        t = open(f, encoding="utf-8").read()
        if re.search(r"cle_tirage|cle_pilote|id_origine|population/|cle/|attente_texte", t):
            refs.append(f)
    rap.ok("7 aucun fichier remis ne référence la clé ou la population", not refs, str(refs[:3]))
    # consignes : texte gelé mot pour mot, aucune fuite
    for camp, nom, f in (("P1", "p1", "CONSIGNE_P1.md"), ("C5", "c5", "CONSIGNE_C5.md")):
        t = open(os.path.join(out, "consignes", f), encoding="utf-8").read()
        emp = json.load(open(os.path.join(out, "tirage", "empreintes_consignes_gelees.json"), encoding="utf-8"))
        bloc = t.split("<!-- DEBUT DE LA CONSIGNE GELEE -->\n")[1].split("<!-- FIN DE LA CONSIGNE GELEE -->")[0]
        cle_emp = "sha256" if camp == "P1" else "sha256_bloc"
        if camp == "C5":
            bloc = bloc.rstrip("\n")
        rap.ok("%s consigne : le bloc gelé reproduit a l'empreinte de la consigne gelée" % camp,
               C.sha256_octets(bloc.encode("utf-8")) == emp[camp][cle_emp])
        cadre = t.split("<!-- DEBUT DE LA CONSIGNE GELEE -->")[0]
        rap.ok("%s consigne : aucune strate, source, résultat ni nom de règle dans le cadre" % camp,
               not re.search(r"DBnary|WOLF|\bS[12]\b|strate|accord complet|adjudiqu|précision de [0-9]|κ|kappa", cadre))
    # 8 : sommes de contrôle de la remise
    bon = True
    for j in remise:
        if j["evenement"] != "feuille":
            continue
        nom = "p1" if j["campagne"] == "P1" else "c5"
        chemin = (os.path.join(out, "pilote", "%s_pilote.tsv" % j["campagne"]) if j["lot"] == "pilote"
                  else os.path.join(out, "feuilles", nom, "%s_%s.tsv" % (j["campagne"], j["lot"])))
        if "sha256:" + C.sha256_fichier(chemin) != j["somme_controle"]:
            bon = False
    rap.ok("8 sommes de contrôle des feuilles = journal de remise", bon and len(remise) > 0)
    return rap


def controler_feuille_remplie(camp, gabarit, rempli):
    """§ 6, « Réception » : forme d'une feuille remplie (colonnes, valeurs permises, éléments tous présents)."""
    rap = Rapport()
    cg, rg = C.lire_tsv(gabarit)
    cr, rr = C.lire_tsv(rempli)
    rap.ok("colonnes identiques au gabarit", cg == cr == C.COLONNES_FEUILLE[camp])
    ig, ir = [r["id_feuille"] for r in rg], [r["id_feuille"] for r in rr]
    rap.ok("tous les éléments présents, une seule fois", sorted(ig) == sorted(ir))
    rap.ok("colonnes fournies non modifiées", all(g[c] == r[c] for g in rg for r in rr if g["id_feuille"] == r["id_feuille"]
                                                  for c in cg if c not in C.COLONNES_REPONSE[camp]))
    mauvais = []
    for r in rr:
        mauvais += [(r["id_feuille"],) + e for e in E.erreurs_ligne(camp, r)]
    rap.ok("valeurs permises", not mauvais, str(mauvais[:5]))
    return rap


def ecrire_rapport(rap, chemin):
    texte = "# Contrôle mécanique des feuilles (§ 2.6)\n\n" + "\n".join("%s  %s%s" % (s, n, (" : " + d) if d else "") for s, n, d in rap.lignes)
    texte += "\n\nÉchecs : %d\n" % rap.echecs
    C.ecrire_texte(chemin, texte)


if __name__ == "__main__":
    if len(sys.argv) >= 6 and sys.argv[2] == "--rempli":
        r = controler_feuille_remplie(sys.argv[3], sys.argv[4], sys.argv[5])
        for s, n, d in r.lignes:
            print(s, n, d)
        sys.exit(1 if r.echecs else 0)
    out = sys.argv[1]
    r = controler_dossier(out)
    ecrire_rapport(r, os.path.join(out, "tirage", "controle.md"))
    for s, n, d in r.lignes:
        print(s, n, d)
    print("échecs :", r.echecs)
    sys.exit(1 if r.echecs else 0)
