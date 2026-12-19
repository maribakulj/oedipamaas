#!/usr/bin/env python3
"""Poids de tirage des 4 000 textes réels (campagne B, priorités réelles, 19/12/2026).

Usage : python3 -I poids_tirage.py CORPUS_DIR RESSOURCES_DIR SORTIE_DIR
Lit (sans rien modifier) : textes_fr.jsonl, textes_en.jsonl, intermediaires/tirage.json, et les ressources brutes
(joconde_pop_20261219/joconde.csv, cleveland_oa_20261219/artworks.jsonl, aic_api_20261219/artworks.jsonl).

Pourquoi : RAPPORT_CORPUS.md, § 5 (limite 1) : les poids de strates (60 % de longs) et le plafond de 60 notices par musée ne sont pas
proportionnels au fonds ; « une fréquence estimée sur l'échantillon doit être repondérée par strate et par musée (comptes dans
tirage.json) ». tirage.json ne donne les comptes de vivier que par strate (FR) : les comptes par musée sont recalculés ici à partir des
ressources brutes, avec les MÊMES filtres que outils_corpus/construire_corpus.py (population, titre non vide, description ou précisions,
exclusion du « tirage3 » par hachage de Reference). Les règles de filtrage sont recopiées (non importées) et CONTRÔLÉES : les totaux
recalculés doivent égaler ceux de tirage.json (candidats, vivier par strate), sinon le script s'arrête.

Estimateur : post-stratification par cellule. FR : cellule = (musée, strate de longueur) ; EN : (institution, strate). Dans une cellule,
le tirage est uniforme (ordre aléatoire, plafond appliqué en sautant) : poids = taille du vivier de la cellule / effectif échantillonné.
Variante « strate seule » (FR : vivier de la strate / effectif de la strate), pour voir ce que change la correction par musée.
Limite : un musée du vivier absent de l'échantillon (cellule non échantillonnée) n'est représenté par personne ; sa part du vivier est
écrite dans poids_resume.json (« vivier_cellules_non_echantillonnees »).
Sorties : poids.tsv (id, langue, cellule, vivier_cellule, n_cellule, poids, poids_strate_seule), poids_resume.json.
"""
import csv, hashlib, json, os, sys, collections

SEUIL_MOTS = 15
DOMAINES_JOCONDE = {"peinture", "dessin", "estampe", "sculpture", "arts graphiques", "arts décoratifs", "céramique",
                    "beaux-arts", "textile", "art contemporain", "vitrail"}
TYPES_CLEVELAND = {"Painting", "Drawing", "Print", "Sculpture", "Portrait Miniature", "Ceramic", "Textile", "Tapestry", "Embroidery",
                   "Metalwork", "Silver", "Glass", "Enamel", "Lacquer", "Ivory", "Furniture and woodwork", "Manuscript",
                   "Mosaic", "Woodblock", "Relief"}
TYPES_AIC = {"Painting", "Drawing and Watercolor", "Print", "Sculpture", "Architectural Drawing", "Textile", "Vessel",
             "Ceramics", "Glass", "Metalwork", "Decorative Arts", "Furniture", "Miniature Painting"}

def strate(desc): return "longue" if len(desc.split()) >= SEUIL_MOTS else "courte"

import re, html
def sb(t):
    """Copie de outils_corpus/commun.py, sans_balises (le texte de description est comparé en nombre de mots pour la strate)."""
    t = t or ""
    t = re.sub(r"(?i)<br\s*/?>|</(p|li|blockquote|ol|ul|pre)\s*>", "\n", t)
    t = re.sub(r"<[^>]+>", "", t)
    t = html.unescape(t).replace("\xa0", " ")
    lignes = [re.sub(r"[ \t]+", " ", l).strip() for l in t.split("\n")]
    return "\n".join(l for l in lignes if l)

def main():
    corpus, res, sortie = sys.argv[1:4]
    os.makedirs(sortie, exist_ok=True)
    tir = json.load(open(os.path.join(corpus, 'intermediaires', 'tirage.json'), encoding='utf-8'))
    bucket = tir['bucket_tirage3']
    # --- Joconde
    csv.field_size_limit(10 ** 8)
    cel_fr = collections.Counter(); n_cand = 0
    with open(os.path.join(res, 'joconde_pop_20261219', 'joconde.csv'), encoding='utf-8', errors='replace', newline='') as f:
        for d in csv.DictReader(f, delimiter='|'):
            doms = {x.strip() for x in (d.get('Domaine') or '').split(';')}
            if not doms & DOMAINES_JOCONDE: continue
            titre = (d.get('Titre') or '').strip(); desc = (d.get('Description') or '').strip(); prec = (d.get('Precisions_sujets_representes') or '').strip()
            if not titre or not (desc or prec): continue
            ref = (d.get('Reference') or '').strip()
            if int(hashlib.sha256(ref.encode()).hexdigest()[:8], 16) < bucket: continue
            nom = (d.get('Nom_officiel_musee') or '').strip(); ville = (d.get('Ville') or '').strip()
            cle = (d.get('Code_Museofile') or '').strip() or f"{nom}|{ville}"
            cel_fr[(cle, strate(desc))] += 1; n_cand += 1
    assert n_cand == tir['joconde']['candidats'], ('candidats Joconde', n_cand, tir['joconde']['candidats'])
    assert sum(v for (c, s), v in cel_fr.items() if s == 'longue') == tir['tirage_fr']['pool_par_strate']['longue'], 'vivier longue FR'
    assert sum(v for (c, s), v in cel_fr.items() if s == 'courte') == tir['tirage_fr']['pool_par_strate']['courte'], 'vivier courte FR'
    # --- EN : l'identité des candidats vient du corpus lui-même pour la description (balisage retiré) ; ici on recompte avec les mêmes filtres
    cel_en = collections.Counter()
    for dossier, nom_inst, types, champ in (('cleveland_oa_20261219', 'Cleveland Museum of Art', TYPES_CLEVELAND, 'type'),
                                           ('aic_api_20261219', 'Art Institute of Chicago', TYPES_AIC, 'artwork_type_title')):
        for l in open(os.path.join(res, dossier, 'artworks.jsonl'), encoding='utf-8'):
            x = json.loads(l)
            if (x.get(champ) or '') not in types: continue
            desc = sb(x.get('description') or ''); titre = sb(x.get('title') or '')
            if not titre or not desc: continue
            cel_en[(nom_inst, strate(desc))] += 1
    assert sum(v for (i, s), v in cel_en.items()) == tir['cleveland']['candidats'] + tir['aic']['candidats'], 'candidats EN'
    assert sum(v for (i, s), v in cel_en.items() if s == 'longue') == tir['tirage_en']['pool_par_strate']['longue'], 'vivier longue EN'
    # --- échantillon
    ech = []
    for lg in ('fr', 'en'):
        for l in open(os.path.join(corpus, f'textes_{lg}.jsonl'), encoding='utf-8'):
            d = json.loads(l)
            cel = (d['cle_institution'], d['strate']) if lg == 'fr' else (d['institution'], d['strate'])
            ech.append((d['id'], lg, cel))
    n_cel = collections.Counter((lg, c) for _, lg, c in ech)
    n_str = collections.Counter((lg, c[1]) for _, lg, c in ech)
    piscine = {'fr': cel_fr, 'en': cel_en}
    vivier_str = {lg: collections.Counter() for lg in piscine}
    for lg in piscine:
        for (c, s), v in piscine[lg].items(): vivier_str[lg][s] += v
    manque = {}
    for lg in piscine:
        tot = sum(piscine[lg].values())
        non = sum(v for k, v in piscine[lg].items() if (lg, k) not in n_cel)
        manque[lg] = {'vivier_total': tot, 'vivier_cellules_non_echantillonnees': non, 'part_non_echantillonnee': non / tot,
                      'cellules_vivier': len(piscine[lg]), 'cellules_echantillon': sum(1 for (l, k) in n_cel if l == lg)}
    with open(os.path.join(sortie, 'poids.tsv'), 'w', encoding='utf-8') as g:
        g.write("id\tlangue\tcellule\tvivier_cellule\tn_cellule\tpoids\tpoids_strate_seule\n")
        for i, lg, c in ech:
            viv = piscine[lg][c]
            w = viv / n_cel[(lg, c)]
            ws = vivier_str[lg][c[1]] / n_str[(lg, c[1])]
            g.write(f"{i}\t{lg}\t{c[0]}|{c[1]}\t{viv}\t{n_cel[(lg, c)]}\t{w:.10g}\t{ws:.10g}\n")
    resume = {'vivier_par_langue': manque, 'n_echantillon': {lg: sum(1 for x in ech if x[1] == lg) for lg in piscine},
              'cellules_fr_vivier_inferieur_a_echantillon': [list(k) + [v, n_cel[('fr', k)]] for k, v in cel_fr.items() if v < n_cel[('fr', k)]][:20],
              'controles': 'candidats et viviers par strate égaux à tirage.json (assertions du script)'}
    json.dump(resume, open(os.path.join(sortie, 'poids_resume.json'), 'w'), indent=1, ensure_ascii=False)
    print(json.dumps(resume, indent=1, ensure_ascii=False))

if __name__ == '__main__':
    main()
