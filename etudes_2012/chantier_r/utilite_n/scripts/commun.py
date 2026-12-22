"""Éléments partagés par les scripts de l'étude d'utilité de N (outil de mesure hors moteur ; Python : protocole § 3).
Chargé par chemin explicite (python3 -I ne met pas le dossier du script dans sys.path)."""
import csv, json, re, sys

RACINE = '/home/user/donnees/etudes/chantier_r_2012/utilite_n'
ETUDES = '/home/user/donnees/etudes/chantier_r_2012/etudes_s9'
N_DIR = '/home/user/donnees/ressources/n_prototype'
BANC = '/home/user/wt-donnees/etudes_1812/chantier_recits/banc'
ETALON = '/home/user/donnees/etudes/chantier_r_1912/entrees/R3_etalon/etalon_gele_developpement.jsonl'
NOTATIONS = '/home/user/donnees/iconclass-data/notations.txt'
MOTEUR = '/home/user/oedipamaas'
BROUILLON = '/home/user/brouillons/utilite_n'
# protocole § 3 et contrat : les versions Perseus d'Ovide (latin, anglais) sont exclues (licence non tranchée)
VERSIONS = {'lsg1910': 'fr', 'kjv1769': 'en', 'ovide_fr_nisard1850': 'fr'}
GRAINE = 'utilite_n_2212'


def tsv(chemin):
    with open(chemin, encoding='utf-8', newline='') as f:
        return list(csv.DictReader(f, delimiter='\t', quoting=csv.QUOTE_NONE))


def jsonl(chemin):
    with open(chemin, encoding='utf-8') as f:
        return [json.loads(l) for l in f if l.strip()]


def ecrire_jsonl(chemin, lignes):
    with open(chemin, 'w', encoding='utf-8') as f:
        for l in lignes:
            f.write(json.dumps(l, ensure_ascii=False) + '\n')


def ecrire_tsv(chemin, entetes, lignes):
    def c(v):
        return re.sub(r'[\t\r\n]+', ' ', str(v))
    with open(chemin, 'w', encoding='utf-8') as f:
        f.write('\t'.join(entetes) + '\n')
        for l in lignes:
            f.write('\t'.join(c(v) for v in l) + '\n')


def episodes():
    return tsv(ETUDES + '/E3/EPISODES.tsv')


def parents():
    """Hiérarchie Iconclass : enfant -> parent d'après les liens C de notations.txt."""
    par, cur, mode = {}, None, None
    with open(NOTATIONS, encoding='utf-8') as f:
        for l in f:
            l = l.rstrip('\n')
            if l.startswith('N '):
                cur, mode = l[2:].strip(), None
            elif l[:2] in ('C ', 'K ', 'R '):
                mode, v = l[0], l[2:].strip()
                if mode == 'C':
                    par[v] = cur
            elif l.startswith('; '):
                if mode == 'C':
                    par[l[2:].strip()] = cur
            else:
                mode = None
    return par


def ancetres(c, par):
    r = []
    while c in par:
        c = par[c]
        r.append(c)
    return r


def base_de(code):
    """Retire les suffixes entre parenthèses (clé « (+…) », nom « (…) »), parenthèses imbriquées comprises."""
    out, prof = [], 0
    for ch in code:
        if ch == '(':
            prof += 1
        elif ch == ')':
            prof -= 1
        elif prof == 0:
            out.append(ch)
    return ''.join(out)


def sous_notation(code, e, par):
    """REGLE § 4 : t = base du code ; t = E, ou E ancêtre de t par les liens C (le préfixe seul ne suffit pas)."""
    t = base_de(code)
    return t == e or e in ancetres(t, par)
