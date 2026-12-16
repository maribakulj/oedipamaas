"""Forme des atomes manquants (complément c4) des paires omises : défauts de forme d'origine compilation."""
import sys, json; sys.path.insert(0,'.')
from charge import *
from terme import *
from wn import *
from variantes import LEMMES
D = json.load(open("typologie_definitions.json"))
def forme(atome_str, id_def):
    t = lire(atome_str)
    k = t[0]
    if k == "type":
        w = t[2][1]
        if " " in w: return "S1_type_compose_lexicalise (" + w + ")"
        if w == "st": return "S3_type_abreviation_st"
        if id_def in D and "A1_analyse_gerondif_etiquete_nom" in D[id_def]["types"] and (w.endswith("ing") or w == "die"):
            return "S4_type_gerondif_analyse_en_nom (" + w + ")"
        return "ordinaire_type"
    if k == "evenement":
        w = t[2][1]
        return "S2_lemme_evenement_errone (" + w + ")" if w in LEMMES else "ordinaire_evenement"
    if k == "propriete":
        w = t[2][1]
        return "S5_propriete_participe_non_adjectif (" + w + ")" if (w not in ADJ and w not in NOUN) else "ordinaire_propriete"
    if k == "nom": return "ordinaire_nom"
    if k == "role": return "role_" + t[2][1]
    if k == "relation": return "relation_" + t[2][1]
    return "autre_" + k
if __name__ == "__main__":
    res, P = charger('c4')
    om = [p for p in omissions(P) if p['langue'] == 'fr' and p['comp'] != 'compilee']
    C = collections.Counter(); paires = collections.Counter(); seul = collections.Counter()
    for p in om:
        at = [x['atome'] for x in p['cp']['atomes'] if not x.get('satisfait')]
        fs = [forme(a, p['k'][0]) for a in at]
        cats = {re.sub(r" \(.*", "", f) for f in fs}
        for f in fs: C[re.sub(r" \(.*", "", f)] += 1
        for c in cats: paires[c] += 1
        defect = {c for c in cats if c.startswith("S")}
        if defect and all(c.startswith("S") for c in cats): seul["tous_les_manquants_sont_defauts_de_forme"] += 1
        if defect: seul["au_moins_un_defaut_de_forme"] += 1
    print("atomes manquants par forme (fr, 168 paires non compilées):", dict(C.most_common()))
    print("paires ayant au moins un tel atome:", dict(paires.most_common()))
    print(dict(seul))
