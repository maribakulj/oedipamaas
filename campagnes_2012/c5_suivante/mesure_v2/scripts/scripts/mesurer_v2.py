#!/usr/bin/env python3
"""Programme de mesure v2 de la précision du codage libre (campagne c5, données du 19/12).

    python3 mesurer_v2.py --campagne /home/user/donnees/campagnes_1912/c5_ablations --sortie DIR
                          [--tirages-beta 100000] [--tirages-bootstrap 10000] [--graine 20261219]
                          [--ablation NOM=REP_ABLATION:REP_REFERENCE ...]

Spécification : docs/mesures/PROTOCOLE_C5_SUIVANTE_RAPPEL.md (projet 0.2), §§ 4 à 9, qui corrige les défauts I-1, I-2 et M-1 de la revue
du v1 (campagnes_1912/c5_ablations/revue/REVUE.md). Le programme v1 (scripts/mesurer.py) n'est pas modifié. Aucun jugement nouveau :
les étiquettes sont celles de reference.json. Une donnée manquante arrête le calcul (SystemExit, code 1) ; un contrôle du § 8 qui échoue
arrête la publication (code de sortie 2, message « CONTRÔLE n ÉCHEC »), et resultats_v2.json porte alors "publiable": false.

GRAINE PUBLIÉE : 20261219 (celle du tirage et du bootstrap v1). Tous les générateurs en dérivent : numpy.random.default_rng([GRAINE, h]) où h
est lu dans le SHA-256 du nom du domaine (pas de hash() de Python : reproductible d'une exécution à l'autre).

NUMPY EST REQUIS (10^5 tirages Beta par domaine) : s'il manque, le programme s'arrête avec un message, sans repli.

Règles de la spécification mises en œuvre (chaque règle est citée à l'endroit où elle s'applique, par « § n ») :
  § 4  ensemble commun C (états E0 à E7) et listes des textes hors de C par état ; les lectures filtrées de E7 se lisent sur C ∩ les textes complets du
       rejeu filtré (E7_pref), et les textes de C perdus par ce rejeu sont listés ;
  § 5  estimation de Horvitz-Thompson, intervalle principal (combinaison de tirages Beta de Jeffreys par strate, 10^5 tirages), Clopper-Pearson par
       strate, bootstrap stratifié par texte (secondaire, marqué dégénéré), l'effet de grappe est lisible en comparant les deux intervalles ;
  § 6  R_f = J_garde / (J_garde + J_ecarte) par filtre et par langue, J_ecarte maximal plausible, taille de l'échantillon des écartés ;
  § 7  transitions Ek -> Ek+1 sur C : retirés / ajoutés / gardés, identité comptable, P_abst, P_ajout, partage de Shapley à deux facteurs,
       remplacements, variation des justes par texte ; la « correction effective de K » n'est PAS calculée (voir cle "correction_effective_de_K") ;
  § 8  les six contrôles de cohérence, bloquants ;
  § 9  ventilations langue x famille x nature d'appui.

ESTIMATEUR (un seul, § 5 et § 8 contrôle 2). Pour un domaine d (ensemble de couples de la population) et la strate h (cellule de tirage, poids
w_h = N_h / n_h) : J_hd, F_hd, I_hd = nombres de couples tirés du domaine jugés juste, fausse, indécidable.
  justes estimés    J^ = somme_h w_h J_hd    (Horvitz-Thompson)         fausses estimées F^ = somme_h w_h F_hd
  couples jugés     N^ = J^ + F^ ; précision P = J^ / N^ ; indécidables I^ = somme_h w_h I_hd, comptés à part (hors de P)
  justes par texte  J^ / (nombre de textes du domaine).  C'est la SEULE définition publiée : la somme des estimations par texte la retrouve (§ 8, 2).
  Le v1 publiait aussi précision x volume exact / textes ; cette seconde définition est supprimée (note « m1_note » de resultats_v2.json).
Intervalles (décision de l'orchestration, délégation « intervalle-kg » : l'intervalle Beta de Jeffreys du § 5, projet 0.1, échoue la validation de couverture) :
  korn_graubard = Clopper-Pearson à taille effective n_eff = p(1-p)/V (V : variance de Horvitz-Thompson stratifiée par linéarisation du rapport, avec correction de population
  finie ; df = n - H ; n_eff plafonné à n ; n_eff = n déclaré si p estimé nul/égal à 1 ou V nulle) ; wilson_n_eff = Wilson à la même n_eff ; beta_jeffreys = l'ancien, gardé, non validé.
  Laquelle est « principale » est décidé par couverture.json (champ methode_retenue ; null si aucune ne satisfait le critère : aucun choix par ce programme).
  R_f : Korn-Graubard de J_garde et de J_ecarte séparément (sur q = J^/volume exact), encadrement monotone (voir intervalle_rapport_filtre).
Ancien intervalle Beta : p_hd ~ Beta(J_hd + 1/2, F_hd + 1/2) indépendamment par strate ; P_tirage = somme_h W_hd p_hd / somme_h W_hd avec
W_hd = w_h (J_hd + F_hd) (poids de la strate dans l'estimation de N^) ; J_tirage = somme_h W_hd p_hd. Si aucun juste n'est observé dans le domaine, la
borne basse est 0 (convention de l'intervalle de Jeffreys) ; si aucune fausse n'est observée, la borne haute est 1. Tous les domaines d'un même
partage (retirés / gardés / ajoutés ; gardés / écartés par un filtre) partagent leurs tirages : les grandeurs dérivées (P_abst, P_ajout, Shapley, R_f)
sont des fonctions de tirages joints.

RÈGLE DE LECTURE DES PREUVES (§ 9, « nature de l'appui », une seule par couple, ordre du § 9). Source : codage_preuves.jsonl de l'état de lecture
(état du domaine ; E7 pour les filtres ; Ek+1 pour les ajoutés et les gardés d'une transition, Ek pour les retirés). Un code porte une liste de
preuves compactes {j: appuis lexicaux, n: natures des hypothèses, sk: faits sens/4 hypothétiques, x: nombre d'appuis non lexicaux}.
  par preuve : 1 nom propre   si la nature « designation » figure dans n (états E1 à E7), ou si la preuve n'a aucun appui lexical (j vide) et au moins un
                              appui non lexical (x > 0) : appui de nom propre, seul cas où E0, qui n'écrit pas la note « designation », le laisse lire.
                              Limite : en E0, un appui de nom accompagné d'un appui lexical dans la même preuve ne se distingue pas d'un appui de rôle
                              (x compte tous les appuis non lexicaux : nom, rôle) ; il est classé sur son appui lexical (62 couples de E0 passent de la
                              catégorie lexicale à la catégorie 1 en E1) ;
               3 traduction   sinon si sk contient un fait sens(...) (sens employé comme hypothèse de connaissance non attestée ; en K ces sens
                              viennent des alignements automatiques DBnary et WOLF/OMW, ce que la forme compacte ne dit pas fait par fait : la ressource
                              et le rang ne sont PAS dans codage_preuves compact, voir "limites" de resultats_v2.json) ;
               4 relation de K sinon si la nature « connaissance_non_attestee » est absente de n (toutes les relations employées sont attestées) ;
               5 postulat     sinon.
  par couple : on prend, parmi ses preuves, la plus petite catégorie ; si elle n'est pas 1 et si le couple est de classe S1 de l'état de lecture
               (champ s1_b2 de couples.jsonl : règle b2, type de la requête = mot du texte, sans inclusion, dans la langue du texte), la catégorie
               est 2 « appui lexical direct » ; la catégorie 2 passe donc devant 3, 4, 5 et derrière 1, comme l'ordre du § 9.
Familles de notations (§ 9) : « cle » si la notation contient « (+ », « nom » si elle contient « ( » ou « [ » (notation à nom), sinon son premier chiffre.
Un couple « jugé » est un couple tiré jugé juste ou fausse (J + F, § 7 et § 9) ; les indécidables sont comptés à part (`couples_indecidables`) et publiés.
Une cellule de moins de 20 couples jugés (J + F tirés) est publiée avec son intervalle, marquée "effectif_insuffisant": true et
"commentaire_comparatif_autorise": false.
"""
import argparse
import collections
import hashlib
import json
import math
import pathlib
import sys

try:
    import numpy as np
except ImportError:  # pas de repli silencieux
    sys.exit("numpy est requis par mesurer_v2.py (10^5 tirages Beta) : installer numpy ou arrêter ici")

GRAINE = 20261219
TIRAGES_BETA = 100000
TIRAGES_BOOT = 10000
NOMS_ETATS = ['E%d' % i for i in range(8)]
TYPES = ('positif', 'negatif', 'indetermine')
LANGUES = ('fr', 'en')
SEUIL_CELLULE = 20            # § 9 : cellule de moins de 20 couples jugés
FAMILLES = [str(i) for i in range(10)] + ['nom', 'cle']
NATURES = {1: 'nom_propre', 2: 'appui_lexical_direct', 3: 'traduction_ressource', 4: 'relation_de_K', 5: 'postulat_ou_hypothese'}
FILTRES = ['A-c', 'A-pref', 'A-lex', 'A-lex_vacuites', 'A-pref_historique', 'A-cert', 'A-renf']   # lectures de E7 (§ 2 du 19/12 ; § 6)
FILTRES_FR_SEUL = ('A-lex', 'A-lex_vacuites')
CIBLE_R = 0.75               # § 6 : objectif R_f >= 0,75 démontrable si aucun juste écarté n'est observé


# ------------------------------------------------------------------ utilitaires
def arret(msg):
    sys.exit('DONNÉE MANQUANTE OU INCOHÉRENTE : ' + msg)


def sha256_fichier(p):
    h = hashlib.sha256()
    try:
        f = open(p, 'rb')
    except FileNotFoundError:
        arret('fichier absent : %s' % p)
    with f:
        for bloc in iter(lambda: f.read(1 << 20), b''):
            h.update(bloc)
    return h.hexdigest()


def lire_json(p):
    try:
        with open(p, encoding='utf-8') as f:
            return json.load(f)
    except FileNotFoundError:
        arret('fichier absent : %s' % p)


def lire_jsonl(p):
    try:
        f = open(p, encoding='utf-8')
    except FileNotFoundError:
        arret('fichier absent : %s' % p)
    with f:
        for l in f:
            if l.strip():
                yield json.loads(l)


def rng_de(nom):
    h = int(hashlib.sha256(nom.encode('utf-8')).hexdigest()[:12], 16)
    return np.random.default_rng([GRAINE, h])


def famille_de(notation):
    if '(+' in notation:
        return 'cle'
    if '(' in notation or '[' in notation:
        return 'nom'
    return notation[0]


def cp_binom_upper_lower(x, n, alpha=0.05):
    """Clopper-Pearson exact (§ 5, par strate). Avec x = 0, borne haute 1 - (alpha/2)^(1/n) (publiée) ; avec x = n, borne basse (alpha/2)^(1/n)."""
    if n == 0:
        return None
    a2 = alpha / 2

    def cdf(k, p):          # P(X <= k)
        if p <= 0:
            return 1.0
        if p >= 1:
            return 1.0 if k >= n else 0.0
        s = 0.0
        for i in range(k + 1):
            s += math.exp(math.lgamma(n + 1) - math.lgamma(i + 1) - math.lgamma(n - i + 1) + i * math.log(p) + (n - i) * math.log1p(-p))
        return min(1.0, s)
    lo = 0.0 if x == 0 else None
    hi = 1.0 if x == n else None
    if x == 0:
        hi = 1 - a2 ** (1.0 / n)
    if x == n:
        lo = a2 ** (1.0 / n)
    if lo is None:      # P(X >= x | lo) = a2  <=>  P(X <= x-1 | lo) = 1 - a2
        l, h = 0.0, 1.0
        for _ in range(200):
            m = (l + h) / 2
            if cdf(x - 1, m) > 1 - a2:
                l = m
            else:
                h = m
        lo = (l + h) / 2
    if hi is None:      # P(X <= x | hi) = a2
        l, h = 0.0, 1.0
        for _ in range(200):
            m = (l + h) / 2
            if cdf(x, m) > a2:
                l = m
            else:
                h = m
        hi = (l + h) / 2
    return [lo, hi]


def quantiles(v, qs=(2.5, 97.5)):
    v = np.asarray(v, dtype=float)
    v = v[~np.isnan(v)]
    if v.size == 0:
        return None
    return [float(x) for x in np.percentile(v, qs)]


def arrondi(x, nd=6):
    if x is None:
        return None
    if isinstance(x, (list, tuple)):
        return [arrondi(y, nd) for y in x]
    return None if (isinstance(x, float) and math.isnan(x)) else round(float(x), nd)


# ------------------------------------------------------------------ chargement
class Donnees:
    """Population d'union, états, textes, échantillon et jugements (lecture seule)."""

    def __init__(self, camp):
        self.camp = camp
        ech = camp / 'echantillon'
        etats = camp / 'etats'
        self.entrees = {}
        # --- population (CAMPAGNE_C5_1912.md § 4.2) et échantillon
        pop = list(lire_jsonl(ech / 'population.jsonl'))
        self.N = len(pop)
        self.cles = [(p['langue'], p['fiche'], p['type_de_texte'], p['notation']) for p in pop]
        self.idx = {k: i for i, k in enumerate(self.cles)}
        if len(self.idx) != self.N:
            arret('couple en double dans population.jsonl')
        self.langue = np.array([0 if p['langue'] == 'fr' else 1 for p in pop], dtype=np.int8)
        self.sig = np.array([[c == '1' for c in p['signature']] for p in pop], dtype=bool)
        self.strate_S1 = np.array([p['strate'] == 'S1' for p in pop], dtype=bool)
        self.comp1412 = np.array([bool(p['comparable']) for p in pop], dtype=bool)
        self.flt = {'A-c': np.array([bool(p['a_c']) for p in pop]), 'A-cert': np.array([bool(p['a_cert']) for p in pop]),
                    'A-renf': np.array([bool(p['a_renf']) for p in pop]),
                    'A-pref': np.array([bool(p['a_pref_rang']) for p in pop]), 'A-pref_historique': np.array([bool(p['a_pref_historique']) for p in pop]),
                    'A-lex': np.array([bool(p['a_lex']) for p in pop])}
        # null d'un filtre (I-2 de la revue) : comptés non retenus (règle du v1), nombre rapporté ; A-lex_vacuites lit la vacuité comme « retenu »
        self.nulls = {nom: np.array([p[ch] is None for p in pop]) for nom, ch in (('A-pref', 'a_pref_rang'), ('A-pref_historique', 'a_pref_historique'), ('A-lex', 'a_lex'))}
        self.classe = [p['classe'] for p in pop]
        self.cellule_recon = []
        for p in pop:
            base = '%s|%s|%s|%s' % (p['langue'], p['classe'], p['strate'], p['signature'])
            if p['classe'] == 'commun':      # 02_tirage.py : motif de filtres (null compte faux)
                pr = 1 if p['a_pref_rang'] else 0
                motif = ('pr%dlx%d' % (pr, 1 if p['a_lex'] else 0)) if p['langue'] == 'fr' else 'pr%d' % pr
                base += '|' + motif
            self.cellule_recon.append(base)
        self.famille = np.array([FAMILLES.index(famille_de(k[3])) for k in self.cles], dtype=np.int8)
        f2 = [(famille_de(k[3]) if famille_de(k[3]) in ('nom', 'cle') else k[3][:2]) for k in self.cles]
        self.familles2 = sorted(set(f2))
        self.famille2 = np.array([self.familles2.index(x) for x in f2], dtype=np.int32)
        # A-lex avec vacuités (§ 6) : champ a_lex_avec_vacuite de E7_lex/filtre_a_lex.jsonl (fr seulement), aucun repli
        vac = {}
        for r in lire_jsonl(etats / 'E7_lex' / 'filtre_a_lex.jsonl'):
            k = ('fr', r['fiche'], r['type_de_texte'], r['notation'])
            if k in vac:
                arret('couple en double dans filtre_a_lex.jsonl')
            vac[k] = r['a_lex_avec_vacuite']
        lexvac = np.zeros(self.N, dtype=bool)
        for k, v in vac.items():
            if k not in self.idx:
                arret('filtre_a_lex.jsonl : couple absent de la population : %s' % (k,))
            if v not in (True, False):
                arret('a_lex_avec_vacuite hors true/false : %s' % (k,))
            lexvac[self.idx[k]] = v
        fr_e7 = (self.langue == 0) & self.sig[:, 7]
        if len(vac) != int(fr_e7.sum()):
            arret('filtre_a_lex.jsonl ne couvre pas exactement les couples fr de E7')
        self.flt['A-lex_vacuites'] = lexvac
        for nom in ('A-lex', 'A-lex_vacuites'):
            self.flt[nom] = self.flt[nom] & (self.langue == 0)
        # --- textes et états (CAMPAGNE_C5_1912.md § 4.4)
        self.textes = []
        for x in lire_json(etats / 'textes' / 'textes.json'):
            for t in TYPES:
                if x.get(t) is not None:
                    self.textes.append((x['langue'], t, x['k']))
        self.tidx = {t: i for i, t in enumerate(self.textes)}
        self.tid = np.array([self.tidx.get((k[0], k[2], k[1]), -1) for k in self.cles], dtype=np.int32)
        if (self.tid < 0).any():
            arret('couples de population sur des textes absents de textes.json')
        self.exclus = {}
        for nom in NOMS_ETATS + ['E7_pref']:
            self.exclus[nom] = {}
            for x in lire_json(etats / nom / 'textes_exclus.json'):
                if x['statut'] == 'interrompu':
                    self.exclus[nom][(x['langue'], x['type_de_texte'], x['fiche'])] = x
        self.exclus_1412 = {(x['langue'], x['type_de_texte'], x['fiche']) for x in lire_json(etats / 'E0' / 'textes_exclus_1412.json')}
        n_t = len(self.textes)
        self.codes = {}     # textes codés par état (bool par texte)
        for nom, ex in self.exclus.items():
            m = np.ones(n_t, dtype=bool)
            for t in ex:
                if t not in self.tidx:
                    arret('texte exclu inconnu : %s' % (t,))
                m[self.tidx[t]] = False
            self.codes[nom] = m
        self.tlangue = np.array([0 if t[0] == 'fr' else 1 for t in self.textes], dtype=np.int8)
        # § 4 : ensemble commun C = textes exécutés jusqu'au bout dans tous les ÉTATS comparés (E0..E7) ; le rejeu E7_pref n'est pas un état : il ne définit pas C
        self.C = np.ones(n_t, dtype=bool)
        for nom in NOMS_ETATS:
            self.C &= self.codes[nom]
        # § 4 : une lecture filtrée de E7 (A-c, A-pref, A-lex, ...) se lit sur C inter les textes complets du rejeu filtré E7_pref ; les textes de C que le rejeu perd sont listés
        self.C_filtre = self.C & self.codes['E7_pref']
        self.comp_t = np.array([t not in self.exclus_1412 for t in self.textes], dtype=bool)
        for l in (0, 1):                                    # § 4 : sans texte dans C pour une langue, aucune comparaison entre états n'est possible
            if not (self.C & (self.tlangue == l)).any():
                arret("ensemble commun C vide pour la langue %s (%d textes de cette langue dans textes.json, aucun exécuté jusqu'au bout dans E0 à E7) : "
                      "aucune comparaison entre états possible" % (LANGUES[l], int((self.tlangue == l).sum())))
        # --- couples par état (statut, nombre d'hypothèses, s1_b2)
        self.pres = np.zeros((self.N, 8), dtype=bool)
        self.statut = np.zeros((self.N, 8), dtype=np.int8)
        self.nhyp = np.zeros((self.N, 8), dtype=np.int32)
        self.s1 = np.zeros((self.N, 8), dtype=bool)
        self.statuts_noms = {}
        self.comptes_textes_etat = []
        self.hors_pop = []
        for i, nom in enumerate(NOMS_ETATS):
            ct = collections.Counter()
            for r in lire_jsonl(etats / nom / 'couples.jsonl'):
                k = (r['langue'], r['fiche'], r['type_de_texte'], r['notation'])
                j = self.idx.get(k)
                if j is None:
                    self.hors_pop.append((nom, k))
                    continue
                if self.pres[j, i]:
                    arret('couple en double dans %s : %s' % (nom, k))
                self.pres[j, i] = True
                self.statut[j, i] = self.statuts_noms.setdefault(r['statut'], len(self.statuts_noms) + 1)
                self.nhyp[j, i] = r['nombre_hypotheses']
                self.s1[j, i] = bool(r['s1_b2'])
                ct[(r['langue'], r['type_de_texte'], r['fiche'])] += 1
            self.comptes_textes_etat.append(ct)
        # --- échantillon et jugements
        cle = lire_json(ech / 'cle.json')
        ref = lire_json(camp / 'reference.json')
        reem = lire_json(ech / 'reemplois.json')
        manq = sorted(i for i in cle if i not in ref)
        if manq:
            arret('références manquantes pour %d éléments : %s' % (len(manq), manq[:5]))
        extra = sorted(i for i in ref if i not in cle)
        self.ref_hors_cle = extra          # contrôle 5 : un jugement doit porter sur un couple tiré
        self.elements = []
        for i, c in sorted(cle.items()):
            if i not in ref:
                continue
            self.elements.append(dict(c, id=i, reponse=ref[i]['reponse'], reemploi=False))
        for r in reem:
            self.elements.append(dict(r, id='reemploi_1412:' + r['id_1412'], reemploi=True))
        for e in self.elements:
            if e['reponse'] not in ('juste', 'fausse', 'indecidable'):
                arret('réponse inconnue %r pour %s' % (e['reponse'], e['id']))
        tirage = lire_json(ech / 'tirage.json')
        if tirage['nombre_tire'] != len(self.elements):
            arret('nombre de couples tirés (%d) différent du manifeste de tirage (%d)' % (len(self.elements), tirage['nombre_tire']))
        self.noms_cellules = sorted({e['cellule'] for e in self.elements})
        cid = {c: i for i, c in enumerate(self.noms_cellules)}
        ne = len(self.elements)
        self.e_cell = np.array([cid[e['cellule']] for e in self.elements], dtype=np.int32)
        self.e_w = np.array([e['poids'] for e in self.elements], dtype=float)
        self.e_y = np.array([{'juste': 0, 'fausse': 1, 'indecidable': 2}[e['reponse']] for e in self.elements], dtype=np.int8)
        self.e_pop = np.array([self.idx.get((e['langue'], e['fiche'], e['type_de_texte'], e['notation']), -1) for e in self.elements], dtype=np.int64)
        self.e_texte = np.array([self.tidx.get((e['langue'], e['type_de_texte'], e['fiche']), -1) for e in self.elements], dtype=np.int32)
        self.e_langue = np.array([0 if e['langue'] == 'fr' else 1 for e in self.elements], dtype=np.int8)
        self.cell_N = np.zeros(len(self.noms_cellules))
        self.cell_n = np.zeros(len(self.noms_cellules), dtype=int)
        for e, c in zip(self.elements, self.e_cell):
            self.cell_N[c] = e['N_cellule']
            self.cell_n[c] += 1
        self.cell_langue = np.array([0 if c.startswith('fr|') else 1 for c in self.noms_cellules], dtype=np.int8)
        # empreintes des entrées
        for nom, p in (('population', ech / 'population.jsonl'), ('cle', ech / 'cle.json'), ('tirage', ech / 'tirage.json'), ('reemplois', ech / 'reemplois.json'),
                       ('reference', camp / 'reference.json'), ('textes', etats / 'textes' / 'textes.json'),
                       ('filtre_a_lex', etats / 'E7_lex' / 'filtre_a_lex.jsonl')):
            self.entrees[nom] = sha256_fichier(p)
        for nom in NOMS_ETATS:
            self.entrees['%s/couples' % nom] = sha256_fichier(etats / nom / 'couples.jsonl')
            self.entrees['%s/codage_preuves' % nom] = sha256_fichier(etats / nom / 'codage_preuves.jsonl')
        self.nat = None

    # ---- nature de l'appui (§ 9), lue dans codage_preuves.jsonl de chaque état
    def lire_natures(self, etats_dir):
        nat = np.zeros((self.N, 8), dtype=np.int8)
        sans_preuve = {}
        for i, nom in enumerate(NOMS_ETATS):
            vus = np.zeros(self.N, dtype=bool)
            for r in lire_jsonl(etats_dir / nom / 'codage_preuves.jsonl'):
                for lst in ('conditionnels', 'autres', 'etablis'):
                    for c in r.get(lst, []):
                        if not isinstance(c, dict) or 'ps' not in c:
                            continue
                        j = self.idx.get((r['langue'], r['k'], r['g'], c['n']))
                        if j is None or not self.pres[j, i]:
                            continue       # code non conclu (candidat, établissable) : hors couples de l'état
                        cats = []
                        for p in c['ps']:
                            if 'designation' in p['n'] or (p['x'] > 0 and not p['j']):
                                cats.append(1)
                            elif p['sk']:
                                cats.append(3)
                            elif 'connaissance_non_attestee' not in p['n']:
                                cats.append(4)
                            else:
                                cats.append(5)
                        if not cats:
                            continue
                        m = min(cats)
                        if m != 1 and self.s1[j, i]:
                            m = 2
                        nat[j, i] = m
                        vus[j] = True
            manque = int((self.pres[:, i] & ~vus).sum())
            sans_preuve[nom] = manque
        self.nat = nat
        self.sans_preuve = sans_preuve


# ------------------------------------------------------------------ estimation sur un domaine
class Domaine:
    def __init__(self, nom, langue, masque_pop, n_textes, etat_lecture=None, perimetre='C'):
        self.nom = nom
        self.langue = langue                  # 0 fr, 1 en
        self.masque = masque_pop              # bool sur la population
        self.n_textes = n_textes
        self.etat_lecture = etat_lecture
        self.perimetre = perimetre
        self.volume = int(masque_pop.sum())


def combinaison_beta(J, F, w, rng, R):
    """§ 5, intervalle principal : p_h ~ Beta(J_h + 1/2, F_h + 1/2) indépendamment par strate (loi a posteriori de Jeffreys), puis combinaison pondérée
    J_tirage = somme_h W_h p_h avec W_h = w_h (J_h + F_h) (estimation de Horvitz-Thompson du nombre de couples jugés de la strate) ; la précision tirée est
    J_tirage / somme_h W_h. Retourne (J_tirages (R,), N^) ; (None, 0) si aucune strate n'a de couple jugé. Les strates sans couple jugé ne contribuent pas."""
    J = np.asarray(J)
    F = np.asarray(F)
    act = (J + F) > 0
    if not act.any():
        return None, 0.0
    W = (np.asarray(w) * (J + F))[act]
    p = rng.beta(J[act] + 0.5, F[act] + 0.5, size=(R, int(act.sum())))
    return p @ W, float(W.sum())


def bornes_precision(Jt, Nh, j_obs, f_obs, qs=(2.5, 97.5)):
    """Quantiles de la précision tirée ; borne basse 0 si aucun juste observé, borne haute 1 si aucune fausse observée (convention de Jeffreys, § 5)."""
    lo, hi = quantiles(Jt / Nh, qs)
    if j_obs == 0:
        lo = 0.0
    if f_obs == 0:
        hi = 1.0
    return lo, hi


# ------------------------------------------------------------------ intervalle de Korn-Graubard (décision de l'orchestration, délégation « intervalle-kg »)
# Contexte : l'intervalle Beta de Jeffreys du § 5 (projet 0.1) échoue la validation de couverture (couverture.json : minimum 42,5 % pour 93 % requis).
# L'orchestration le remplace par l'intervalle de Korn-Graubard (Clopper-Pearson à taille effective) et garde l'ancien comme résultat défavorable.
# Référence : E. L. Korn et B. I. Graubard (1998), « Confidence intervals for proportions with small expected number of positive counts estimated
# from survey data », Survey Methodology 24 (2), 193-201. Rien de ce bloc ne dépend du moteur oedipamaas.
Z975 = 1.959963984540054        # quantile 97,5 % de la loi normale (intervalle de Wilson, comparaison)


def _betacf(a, b, x):
    """Fraction continue de la fonction bêta incomplète (méthode de Lentz modifiée)."""
    tiny = 1e-300
    qab, qap, qam = a + b, a + 1.0, a - 1.0
    c = 1.0
    d = 1.0 - qab * x / qap
    d = 1.0 / (d if abs(d) > tiny else tiny)
    h = d
    for m in range(1, 1000):
        m2 = 2 * m
        aa = m * (b - m) * x / ((qam + m2) * (a + m2))
        d = 1.0 + aa * d
        d = 1.0 / (d if abs(d) > tiny else tiny)
        c = 1.0 + aa / c
        c = c if abs(c) > tiny else tiny
        h *= d * c
        aa = -(a + m) * (qab + m) * x / ((a + m2) * (qap + m2))
        d = 1.0 + aa * d
        d = 1.0 / (d if abs(d) > tiny else tiny)
        c = 1.0 + aa / c
        c = c if abs(c) > tiny else tiny
        dl = d * c
        h *= dl
        if abs(dl - 1.0) < 1e-16:
            return h
    raise ArithmeticError('fraction continue de la bêta incomplète non convergée (a=%g, b=%g, x=%g)' % (a, b, x))


def betainc(a, b, x):
    """Fonction bêta incomplète régularisée I_x(a, b), a, b > 0 réels."""
    if x <= 0.0:
        return 0.0
    if x >= 1.0:
        return 1.0
    lbt = math.lgamma(a + b) - math.lgamma(a) - math.lgamma(b) + a * math.log(x) + b * math.log1p(-x)
    if x < (a + 1.0) / (a + b + 2.0):
        return math.exp(lbt) * _betacf(a, b, x) / a
    return 1.0 - math.exp(lbt) * _betacf(b, a, 1.0 - x) / b


def beta_ppf(q, a, b):
    """Quantile d'ordre q de la loi Beta(a, b) (bissection sur la bêta incomplète régularisée)."""
    lo, hi = 0.0, 1.0
    for _ in range(200):
        m = 0.5 * (lo + hi)
        if betainc(a, b, m) < q:
            lo = m
        else:
            hi = m
        if hi - lo < 1e-16:
            break
    return 0.5 * (lo + hi)


_CACHE_T = {}


def t_ppf_975(df):
    """Quantile 97,5 % de la loi de Student à df degrés de liberté (df >= 1 réel) : P(|T| > t) = I_{df/(df+t^2)}(df/2, 1/2) = 0,05."""
    if df not in _CACHE_T:
        lo, hi = 0.0, 1e6
        for _ in range(300):
            m = 0.5 * (lo + hi)
            if betainc(df / 2.0, 0.5, df / (df + m * m)) > 0.05:
                lo = m
            else:
                hi = m
            if hi - lo < 1e-13 * max(1.0, hi):
                break
        _CACHE_T[df] = 0.5 * (lo + hi)
    return _CACHE_T[df]


def _var_strates(sz, szz, n_c, N_c):
    """Variance HT d'un total sous tirage aléatoire simple sans remise par strate : somme_h N_h^2 (1 - n_h/N_h) / n_h * s_h^2, s_h^2 étant la variance
    empirique (n_h - 1) de la variable linéarisée z sur les n_h couples tirés de la strate (sz = somme de z, szz = somme de z^2, par strate).
    Une strate RECENSÉE (n_h = N_h, y compris N_h = 1) a une variance nulle (facteur 1 - n_h/N_h = 0 : la strate est connue exactement, il n'y a pas d'incertitude
    d'échantillonnage) : elle est acceptée. Seule une strate ÉCHANTILLONNÉE (n_h < N_h) à moins de deux couples tirés n'a pas de variance estimable : arrêt."""
    echantillonnee = n_c < N_c
    if (echantillonnee & (n_c < 2)).any():
        arret("strate de tirage échantillonnée à moins de deux couples : la variance de Horvitz-Thompson n'est pas estimable")
    plusieurs = n_c > 1
    s2 = np.where(plusieurs, np.maximum((szz - sz * sz / n_c) / np.where(plusieurs, n_c - 1.0, 1.0), 0.0), 0.0)
    return float((N_c * N_c * (1.0 - n_c / N_c) / n_c * s2).sum())


def rapport_ht(a, b, n_c, N_c):
    """Estimation de Horvitz-Thompson d'un rapport p = somme w a / somme w (a + b) et variance par linéarisation (stratifiée, avec correction de population finie).
    Par strate h (cellule de tirage) : a = nombre de couples tirés du numérateur (z = 1 - p), b = nombre de couples tirés du dénominateur hors numérateur
    (z = -p), n_c = nombre de couples tirés de la strate (tous : les couples hors du domaine ont z = 0 et comptent dans n_h), N_c = effectif de la strate,
    w = N_c / n_c. Variance : V(p) = (1 / D^2) somme_h N_h^2 (1 - f_h) s_zh^2 / n_h, D = somme w (a + b). Retourne (p, V, D) ; (None, None, 0) si D = 0."""
    a, b, n_c, N_c = (np.asarray(x, dtype=float) for x in (a, b, n_c, N_c))
    w = N_c / n_c
    num, den = float((w * a).sum()), float((w * (a + b)).sum())
    if den <= 0:
        return None, None, 0.0
    p = num / den
    sz = a * (1.0 - p) - b * p
    szz = a * (1.0 - p) ** 2 + b * p * p
    return p, _var_strates(sz, szz, n_c, N_c) / (den * den), den


def total_ht_rapporte(a, n_c, N_c, volume):
    """Estimation q = J^ / volume exact du domaine (J^ = somme w a, total de Horvitz-Thompson) et sa variance : V(q) = V(J^) / volume^2, avec
    V(J^) = somme_h N_h^2 (1 - f_h) s_h^2 / n_h, s_h^2 = variance empirique de l'indicatrice « couple juste du domaine » sur les n_h couples tirés de la strate.
    Sert à « justes par texte » = q x volume / textes (§ 4, une seule définition : J^ / textes). Retourne (q, V)."""
    a, n_c, N_c = (np.asarray(x, dtype=float) for x in (a, n_c, N_c))
    w = N_c / n_c
    q = float((w * a).sum()) / volume
    return q, _var_strates(a, a, n_c, N_c) / (volume * volume)


def korn_graubard(p, V, n, H, alpha=0.05):
    """Intervalle de Korn-Graubard autour d'une proportion estimée p de variance estimée V (linéarisation) à partir de n couples tirés dans H strates.
    n_eff = p (1 - p) / V ; correction des degrés de liberté df = n - H : n_eff <- n_eff x (t_{n-1} / t_{df})^2 (df plancher 1, déclaré) ; n_eff plafonné à n ;
    x_eff = p n_eff ; intervalle de Clopper-Pearson (x_eff, n_eff) : [Beta^-1(alpha/2; x, n - x + 1), Beta^-1(1 - alpha/2; x + 1, n - x)].
    Cas p = 0, p = 1 ou V = 0 : n_eff = n (effet de plan 1), DÉCLARÉ dans 'taille_effective' (n_eff_par_defaut = true et sa raison), jamais silencieux.
    Retourne None si n = 0 (rien à estimer)."""
    if n <= 0 or p is None:
        return None
    if p > 1.0 + 1e-12 or p < 0.0:
        arret('proportion estimée hors de [0, 1] (%g) : intervalle de Korn-Graubard non défini' % p)
    p = min(p, 1.0)
    raison = None
    plafonne = False
    plancher = False
    df = n - H
    if p <= 0.0:
        raison = 'p_estime_nul'
    elif p >= 1.0:
        raison = 'p_estime_un'
    elif V is None or V <= 0.0:
        raison = 'variance_estimee_nulle'
    if raison is not None:
        n_eff = float(n)
        n_brut = None
    else:
        n_brut = p * (1.0 - p) / V
        if df < 1:
            df, plancher = 1, True
        n_eff = n_brut * (t_ppf_975(float(n - 1)) / t_ppf_975(float(df))) ** 2
        if n_eff > n:
            n_eff, plafonne = float(n), True
    x = p * n_eff
    lo = 0.0 if x <= 0.0 else beta_ppf(alpha / 2.0, x, n_eff - x + 1.0)
    hi = 1.0 if x >= n_eff else beta_ppf(1.0 - alpha / 2.0, x + 1.0, n_eff - x)
    lo, hi = min(lo, p), max(hi, p)       # p est dans [lo, hi] par construction ; seule l'erreur d'arrondi de la bissection est absorbée
    return {'intervalle': [lo, hi], 'n': int(n), 'H': int(H), 'df': float(df), 'n_eff': n_eff, 'x_eff': x, 'effet_de_plan': n / n_eff, 'n_eff_avant_df_et_plafond': n_brut,
            'variance_HT': V, 'n_eff_par_defaut': raison is not None, 'raison_n_eff_par_defaut': raison, 'plafonne_a_n': plafonne, 'df_plancher_applique': plancher}


def wilson_n_eff(p, n_eff, z=Z975):
    """Intervalle de Wilson (score) à taille effective n_eff (la même que celle de Korn-Graubard), niveau 95 %."""
    z2 = z * z
    c = (p + z2 / (2.0 * n_eff)) / (1.0 + z2 / n_eff)
    h = z * math.sqrt(max(p * (1.0 - p) / n_eff + z2 / (4.0 * n_eff * n_eff), 0.0)) / (1.0 + z2 / n_eff)
    return [max(0.0, min(c - h, p)), min(1.0, max(c + h, p))]


def intervalles_precision(a, b, n_c, N_c):
    """Korn-Graubard et Wilson à taille effective pour la précision d'un domaine. a = justes tirés, b = fausses tirées, par strate ; n = couples jugés tirés
    dans le domaine, H = strates où le domaine a au moins un couple jugé. Retourne un dict (korn_graubard, wilson, estimation, variance) ou None."""
    a, b = np.asarray(a), np.asarray(b)
    p, V, den = rapport_ht(a, b, n_c, N_c)
    if p is None:
        return None
    n, H = int(a.sum() + b.sum()), int(((a + b) > 0).sum())
    kg = korn_graubard(p, V, n, H)
    return {'p': p, 'V': V, 'kg': kg, 'wilson': wilson_n_eff(p, kg['n_eff'])}


ALPHA_COMPOSANTE_RF = 0.05       # niveau bilatéral de chaque composante (J_garde, J_ecarte) de l'intervalle de R_f : la variante retenue par la règle de choix de couverture.json (rappel_Rf.methode_retenue)


def intervalle_composante(J_c, n_dom_c, n_c, N_c, volume, alpha):
    """Intervalle de Korn-Graubard du nombre de justes J d'un domaine de volume exact connu : KG sur q = J^ / volume (total de Horvitz-Thompson rapporté au volume,
    total_ht_rapporte), puis multiplié par le volume. J_c, n_dom_c : justes et couples tirés du domaine, par strate. Domaine vide : J = 0 exactement.
    Aucun couple du domaine tiré : J non estimable (intervalle None, jamais remplacé)."""
    if volume == 0:
        return {'J': 0.0, 'intervalle': [0.0, 0.0], 'kg': None, 'note': 'domaine vide : J = 0 exactement'}
    n = int(np.asarray(n_dom_c).sum())
    if n == 0:
        return {'J': None, 'intervalle': None, 'kg': None, 'note': "aucun couple du domaine tiré : J non estimable"}
    q, V = total_ht_rapporte(J_c, n_c, N_c, volume)
    if q > 1.0 + 1e-12:         # estimation HT des justes > volume du domaine : valeur normale de Horvitz-Thompson, mais Korn-Graubard (proportion) n'est pas défini
        return {'J': q * volume, 'intervalle': None, 'kg': None,
                'note': "estimation de Horvitz-Thompson des justes (%.6g) supérieure au volume exact du domaine (%d) : Korn-Graubard non défini (intervalle de J non publié)" % (q * volume, volume)}
    kg = korn_graubard(q, V, n, int((np.asarray(n_dom_c) > 0).sum()), alpha)
    return {'J': q * volume, 'intervalle': [kg['intervalle'][0] * volume, kg['intervalle'][1] * volume], 'kg': kg}


def intervalle_rapport_filtre(Jg_c, ng_c, Je_c, ne_c, n_c, N_c, Vg, Ve, alpha=None):
    """§ 6 (méthode retenue pour R_f, décision de l'orchestration) : R_f = J_garde / (J_garde + J_ecarte). Intervalle par composantes : Korn-Graubard de J_garde et de
    J_ecarte séparément (composante au niveau bilatéral `alpha`), puis encadrement monotone R_lo = J_garde_lo / (J_garde_lo + J_ecarte_hi),
    R_hi = J_garde_hi / (J_garde_hi + J_ecarte_lo). R_f est croissant en J_garde et décroissant en J_ecarte : l'estimation ponctuelle est dans l'intervalle, et si
    chaque composante couvre avec la probabilité 1 - alpha, R_f est couvert avec une probabilité d'au moins 1 - 2 alpha (borne de l'union) ; avec alpha = 0,025
    le niveau serait donc d'au moins 95 % ; la variante employée est celle de ALPHA_COMPOSANTE_RF. Ne suppose pas que la variance estimée de R_f soit non nulle : le cas « aucun juste écarté tiré » est traité par
    la borne de Clopper-Pearson de J_ecarte. Retourne un dict ; 'R_f' est None si une composante n'est pas estimable."""
    alpha = ALPHA_COMPOSANTE_RF if alpha is None else alpha
    g = intervalle_composante(Jg_c, ng_c, n_c, N_c, Vg, alpha)
    e = intervalle_composante(Je_c, ne_c, n_c, N_c, Ve, alpha)
    res = {'garde': g, 'ecarte': e, 'alpha_composante': alpha, 'R_f_point': None, 'R_f': None}
    if g['J'] is not None and e['J'] is not None and g['J'] + e['J'] > 0:
        res['R_f_point'] = g['J'] / (g['J'] + e['J'])
    if g['intervalle'] is not None and e['intervalle'] is not None:
        (gl, gh), (el, eh) = g['intervalle'], e['intervalle']
        lo = gl / (gl + eh) if gl + eh > 0 else None
        hi = gh / (gh + el) if gh + el > 0 else None
        res['R_f'] = [lo, hi]
    return res


# ------------------------------------------------------------------ intervalle simultané de Clopper-Pearson (Bonferroni) : GARANTI par construction
# Décision de l'orchestration (délégation « intervalle-garanti ») : aucune méthode asymptotique ne couvre quand une strate de 72 % du volume n'a que 20 tirés
# (taux vrai de 2 % : aucun juste observé dans 2 tirages sur 3, et aucune variance estimée ne voit ce qui n'est pas tiré). Défaut du plan, pas de l'estimateur.
# Construction : pour chaque strate h du domaine (cellule de pondération), un intervalle de Clopper-Pearson EXACT ; les intervalles sont rendus simultanés par
# la borne de Bonferroni (niveau 1 - alpha/H pour chacun) ; l'intervalle de la grandeur d'ensemble en est la combinaison monotone, avec les poids de volume
# connus de la population. Garantie : couverture >= 1 - alpha pour tout taux vrai, dès que le tirage est simple sans remise dans chaque cellule conditionnellement
# aux effectifs tirés du domaine (le domaine est défini sans jugement) ; le Clopper-Pearson binomial est conservateur pour le tirage sans remise.
ALPHA_GARANTI = 0.05
_CACHE_CP = {}


def cp_queue(x, n, q):
    """Clopper-Pearson exact de x succès sur n, avec la probabilité q dans chaque queue (niveau bilatéral 1 - 2q) :
    [Beta^-1(q; x, n-x+1), Beta^-1(1-q; x+1, n-x)] ; x = 0 : borne haute 1 - q^(1/n) ; x = n : borne basse q^(1/n) ; n = 0 : [0, 1]."""
    if n <= 0:
        return (0.0, 1.0)
    cle = (int(x), int(n), q)
    r = _CACHE_CP.get(cle)
    if r is None:
        x, n = int(x), int(n)
        lo = 0.0 if x == 0 else (q ** (1.0 / n) if x == n else beta_ppf(q, float(x), float(n - x + 1)))
        hi = 1.0 if x == n else ((1.0 - q ** (1.0 / n)) if x == 0 else beta_ppf(1.0 - q, float(x + 1), float(n - x)))
        r = _CACHE_CP[cle] = (lo, hi)
    return r


def _extremum_rapport(p, Mlo, Mhi, maximiser):
    """Extremum de somme(M p) / somme(M) quand M_h varie dans [Mlo_h, Mhi_h] (p fixé) : le rapport linéaire-fractionnaire atteint son extremum en un sommet de la
    boîte, de la forme « M = Mhi pour les k strates de p le plus grand (le plus petit pour un minimum), Mlo pour les autres » : on les essaie tous. None si M est toujours nul."""
    H = len(p)
    ordre = sorted(range(H), key=lambda h: p[h], reverse=maximiser)
    mieux = None
    for k in range(H + 1):
        num = den = 0.0
        for rang, h in enumerate(ordre):
            m = Mhi[h] if rang < k else Mlo[h]
            num += m * p[h]
            den += m
        if den <= 0.0:
            continue
        r = num / den
        if mieux is None or (r > mieux if maximiser else r < mieux):
            mieux = r
    return mieux


def intervalle_garanti_precision(J, F, I, Nd, alpha=ALPHA_GARANTI, p_point=None):
    """Intervalle garanti de la précision P = (justes) / (justes + fausses) d'un domaine (couples jugés ; indécidables à part).
    J, F, I : justes, fausses, indécidables TIRÉS dans le domaine, par strate (cellule de pondération) ; Nd : volume EXACT du domaine par strate (la population est connue).
    H = nombre de strates où le domaine a au moins un couple dans la population (celles où rien n'est tiré comptent dans H : bornes [0 ; 1], déclarées).
    Par strate : p_h = proportion de justes parmi les couples jugés (Clopper-Pearson sur J sur J+F) et c_h = proportion de couples jugés parmi les couples du domaine
    (Clopper-Pearson sur J+F sur n) ; ce sont 2H intervalles de niveau 1 - alpha/(2H) chacun (borne de Bonferroni : couverture simultanée >= 1 - alpha).
    Borne basse = minimum, borne haute = maximum de P = somme_h M_h p_h / somme_h M_h, M_h = c_h Nd_h (couples jugés de la strate), sur la boîte des intervalles.
    Sans indécidable, M_h = Nd_h et la borne est somme_h W_h L_h, somme_h W_h U_h (W_h = poids de volume) : c'est la construction de la décision d'orchestration ; la boîte sur
    M_h étend la garantie à P = J/(J+F) quand des indécidables existent (la spécification d'orchestration est muette sur ce point : voir `precision_litterale`, publiée à côté).
    Une strate entièrement tirée (n = Nd) n'a aucune incertitude. Retourne un dict ou None (domaine vide)."""
    J, F, I, Nd = (np.asarray(x, dtype=np.int64) for x in (J, F, I, Nd))
    strates = [h for h in range(len(Nd)) if Nd[h] > 0]
    H = len(strates)
    if H == 0:
        return None
    q = alpha / (4.0 * H)               # queue de chaque côté de chacun des 2H intervalles
    ql = alpha / (2.0 * H)              # variante littérale : un intervalle de niveau 1 - alpha/H par strate
    L, U, Mlo, Mhi = [], [], [], []
    Ll, Ul, W = [], [], []
    sans, vol_sans, recens = 0, 0, 0
    vol = float(Nd[strates].sum())
    for h in strates:
        N, j, f, i = int(Nd[h]), int(J[h]), int(F[h]), int(I[h])
        n, m = j + f + i, j + f
        if n > N:
            arret("strate %d : %d couples tirés du domaine pour %d dans la population" % (h, n, N))
        W.append(N / vol)
        if n == 0:                      # strate non tirée : rien n'est su
            sans += 1
            vol_sans += N
            L.append(0.0), U.append(1.0), Mlo.append(0.0), Mhi.append(float(N)), Ll.append(0.0), Ul.append(1.0)
        elif n == N:                    # recensement de la strate : exacte
            recens += 1
            pj = j / m if m else 0.0
            L.append(pj), U.append(pj), Mlo.append(float(m)), Mhi.append(float(m)), Ll.append(pj), Ul.append(pj)
        else:
            cl, cu = cp_queue(m, n, q)
            Mlo.append(max(N * cl, float(m))), Mhi.append(min(N * cu, float(N - i)))
            if m == 0:
                L.append(0.0), U.append(1.0), Ll.append(0.0), Ul.append(1.0)
            else:
                lo, hi = cp_queue(j, m, q)
                L.append(lo), U.append(hi)
                lo, hi = cp_queue(j, m, ql)
                Ll.append(lo), Ul.append(hi)
    lo = _extremum_rapport(L, Mlo, Mhi, False)
    hi = _extremum_rapport(U, Mlo, Mhi, True)
    if lo is None or hi is None:
        return None
    lit = [sum(w * x for w, x in zip(W, Ll)), sum(w * x for w, x in zip(W, Ul))]
    etendu = False
    if p_point is not None and not (lo <= p_point <= hi):     # l'extension d'un intervalle garanti reste garantie ; elle est DÉCLARÉE
        lo, hi, etendu = min(lo, p_point), max(hi, p_point), True
    return {'intervalle': [max(0.0, lo), min(1.0, hi)], 'H': H, 'niveau_par_intervalle': 1.0 - alpha / (2.0 * H), 'intervalles_simultanes': 2 * H,
            'strates_sans_couple_tire': sans, 'volume_strates_sans_couple_tire': vol_sans, 'part_du_volume_sans_couple_tire': vol_sans / vol,
            'strates_recensees': recens, 'etendu_pour_inclure_l_estimation_ponctuelle': etendu,
            'precision_litterale': [max(0.0, lit[0]), min(1.0, lit[1])], 'niveau_par_strate_litteral': 1.0 - alpha / H}


def intervalle_garanti_justes(J, F, I, Nd, alpha=ALPHA_GARANTI):
    """Intervalle garanti du NOMBRE de justes d'un domaine (couples), pour « justes par texte » (divisé par le nombre de textes). Par strate : proportion de justes parmi les
    couples du domaine (Clopper-Pearson sur J sur n = J+F+I, les indécidables étant des non-justes), niveau 1 - alpha/H (Bonferroni), puis somme de Nd_h L_h et de Nd_h U_h ;
    bornes déterministes en plus (au moins les justes tirés, au plus Nd - les non-justes tirés) ; strate non tirée : [0 ; Nd_h] ; strate recensée : exacte. None si domaine vide."""
    J, F, I, Nd = (np.asarray(x, dtype=np.int64) for x in (J, F, I, Nd))
    strates = [h for h in range(len(Nd)) if Nd[h] > 0]
    H = len(strates)
    if H == 0:
        return None
    q = alpha / (2.0 * H)
    lo = hi = 0.0
    for h in strates:
        N, j, n = int(Nd[h]), int(J[h]), int(J[h] + F[h] + I[h])
        if n > N:
            arret("strate %d : %d couples tirés du domaine pour %d dans la population" % (h, n, N))
        if n == 0:
            hi += N
        elif n == N:
            lo += j
            hi += j
        else:
            cl, cu = cp_queue(j, n, q)
            lo += max(N * cl, float(j))
            hi += min(N * cu, float(N - (n - j)))
    return {'intervalle': [lo, hi], 'H': H, 'niveau_par_strate': 1.0 - alpha / H}


def combinaison_intervalles_garantis(ivs, coefficients):
    """Borne par arithmétique d'intervalles de sum_k coefficients[k] x_k où chaque x_k est dans ivs[k] = [lo, hi] (simultanés : la borne de l'union donne la couverture
    de la somme). None si un intervalle manque."""
    if any(x is None for x in ivs):
        return None
    lo = sum(c * (x[0] if c >= 0 else x[1]) for c, x in zip(coefficients, ivs))
    hi = sum(c * (x[1] if c >= 0 else x[0]) for c, x in zip(coefficients, ivs))
    return [lo, hi]


class Moteur:
    def __init__(self, D, tirages_beta, tirages_boot):
        self.D = D
        self.R = tirages_beta
        self.RB = tirages_boot
        self.cache = {}
        self.boot_M = None
        self.methode_principale = None          # nom de la méthode retenue par la validation de couverture, ou None (aucune : pas de choix)
        self.statuts = {m: 'non validé : couverture non fournie' for m in ('clopper_pearson_bonferroni', 'korn_graubard', 'wilson_n_eff', 'beta_jeffreys')}
        self.statut_sans_principal = 'couverture non fournie'
        self.statut_rf = 'non validé : couverture non fournie'
        self.statut_beta_rf = 'non validé'

    def selection(self, dom):
        D = self.D
        return dom.masque[D.e_pop]

    def comptes(self, dom):
        D = self.D
        sel = self.selection(dom)
        H = len(D.noms_cellules)
        J = np.bincount(D.e_cell[sel & (D.e_y == 0)], minlength=H)
        F = np.bincount(D.e_cell[sel & (D.e_y == 1)], minlength=H)
        I = np.bincount(D.e_cell[sel & (D.e_y == 2)], minlength=H)
        return J, F, I

    def ht(self, dom):
        """§ 5 : estimation de Horvitz-Thompson du domaine (une seule définition des justes)."""
        D = self.D
        J, F, I = self.comptes(dom)
        w = D.cell_N / D.cell_n
        Jh, Fh, Ih = float((w * J).sum()), float((w * F).sum()), float((w * I).sum())
        N = Jh + Fh
        p = Jh / N if N > 0 else None
        # volume de la population dans des strates sans aucun couple tiré du domaine : non estimé par l'échantillon
        pop_par_cell = np.bincount(self.cell_idx_pop()[dom.masque], minlength=len(D.noms_cellules))
        sans = int(pop_par_cell[(J + F + I) == 0].sum())
        return {'J': J, 'F': F, 'I': I, 'Nd': pop_par_cell, 'w': w, 'Jhat': Jh, 'Fhat': Fh, 'Ihat': Ih, 'Nhat': N, 'P': p, 'sans_echantillon': sans,
                'volume_estime_HT': float((w * (J + F + I)).sum())}

    def cell_idx_pop(self):
        if 'cip' not in self.cache:
            c = {n: i for i, n in enumerate(self.D.noms_cellules)}
            miss = [x for x in set(self.D.cellule_recon) if x not in c]
            if miss:
                arret('cellules de la population sans couple tiré : %s' % sorted(miss)[:5])
            self.cache['cip'] = np.array([c[x] for x in self.D.cellule_recon], dtype=np.int32)
        return self.cache['cip']

    def tirages_beta(self, dom, h):
        """§ 5 : intervalle principal, tirages de J (voir combinaison_beta)."""
        return combinaison_beta(h['J'], h['F'], h['w'], rng_de('beta|' + dom.nom), self.R)

    def evaluer(self, dom, avec_tirages=True):
        """Résultat complet d'un domaine : comptes, estimation, intervalle principal (méthode retenue : Korn-Graubard, voir self.methode_principale), les deux
        autres méthodes validées en parallèle (Wilson à taille effective ; Beta de Jeffreys du § 5, NON VALIDÉ), Clopper-Pearson brut par S1/S2."""
        D = self.D
        h = self.ht(dom)
        nt = dom.n_textes
        Jt, Nh = self.tirages_beta(dom, h) if avec_tirages else (None, 0.0)
        out = {'volume_couples': dom.volume, 'textes': nt, 'vide': False,
               'echantillon': {'juste': int(h['J'].sum()), 'fausse': int(h['F'].sum()), 'indecidable': int(h['I'].sum()),
                               'textes_tires': int(len(set(D.e_texte[self.selection(dom)].tolist())))},
               'estimation': {'justes': h['Jhat'], 'fausses': h['Fhat'], 'indecidables': h['Ihat'], 'jugees': h['Nhat'], 'precision': h['P'],
                              'justes_par_texte': h['Jhat'] / nt if nt else None, 'couples_par_texte': dom.volume / nt if nt else None,
                              'volume_estime_HT': h['volume_estime_HT'],
                              'ecart_volume_estime_vs_exact': (h['volume_estime_HT'] / dom.volume - 1) if dom.volume else None},
               'volume_dans_strates_sans_echantillon': h['sans_echantillon']}
        if dom.volume == 0:
            out['vide'] = True
        # --- Korn-Graubard et Wilson à taille effective : précision (rapport) et justes par texte (total rapporté au volume exact)
        iv = intervalles_precision(h['J'], h['F'], D.cell_n, D.cell_N)
        kgq = wil_q = None
        note_q = None           # raison pour laquelle Korn-Graubard / Wilson ne sont pas définis pour « justes par texte » (None : définis, ou rien à estimer)
        n_dom = int((h['J'] + h['F'] + h['I']).sum())
        if dom.volume > 0 and n_dom > 0 and nt:
            q, Vq = total_ht_rapporte(h['J'], D.cell_n, D.cell_N, dom.volume)
            if q > 1.0 + 1e-12:
                # Le total de Horvitz-Thompson n'est pas borné par le volume du domaine (un sous-domaine peut avoir peu de couples tirés, de poids élevé) : ce n'est pas une
                # erreur. L'estimation ponctuelle publiée reste le HT non tronqué ; l'intervalle garanti reste calculé ; Korn-Graubard et Wilson (proportions) ne sont pas définis.
                note_q = ("non défini : estimation de Horvitz-Thompson des justes (%.6g) supérieure au volume exact du domaine (%d), donc q = J^/volume = %.6g > 1 : "
                          "Korn-Graubard et Wilson portent sur une proportion ; l'intervalle garanti est calculé" % (h['Jhat'], dom.volume, q))
            else:
                kgq = korn_graubard(q, Vq, n_dom, int(((h['J'] + h['F'] + h['I']) > 0).sum()))
                wil_q = wilson_n_eff(min(q, 1.0), kgq['n_eff'])
        if note_q:              # l'estimation ponctuelle reste le Horvitz-Thompson non tronqué ; la note le dit
            out['estimation']['note'] = ("estimation ponctuelle publiée = Horvitz-Thompson non tronqué (valeur normale : le total estimé d'un sous-domaine n'est pas borné par son volume) ; " + note_q)
        echelle = dom.volume / nt if nt else None          # justes par texte = q x volume / textes
        par_texte = (lambda r: arrondi([r[0] * echelle, r[1] * echelle])) if kgq else (lambda r: None)
        if iv is not None:
            kg, lo, hi = iv['kg'], iv['kg']['intervalle'][0], iv['kg']['intervalle'][1]
            ta = {c: kg[c] for c in ('n', 'H', 'df', 'n_eff', 'x_eff', 'effet_de_plan', 'n_eff_avant_df_et_plafond', 'variance_HT', 'n_eff_par_defaut',
                                     'raison_n_eff_par_defaut', 'plafonne_a_n', 'df_plancher_applique')}
            kg_bloc = {'methode': "Korn-Graubard (1998) : Clopper-Pearson à taille effective n_eff = p(1-p)/V (variance de Horvitz-Thompson stratifiée par linéarisation, "
                                  "df = n - H, plafond n)",
                       'precision': arrondi([lo, hi]), 'justes_par_texte': par_texte(kgq['intervalle']) if kgq else None,
                       'largeur_precision': arrondi(hi - lo),
                       'estimation_ponctuelle_dans_l_intervalle': bool(h['P'] is not None and lo <= h['P'] <= hi),
                       'taille_effective': ta,
                       'taille_effective_justes_par_texte': ({c: kgq[c] for c in ta} if kgq else None),
                       'justes_par_texte_defini': note_q is None, 'justes_par_texte_note': note_q}
            wi = iv['wilson']
            wil_bloc = {'methode': "Wilson (score) à la même taille effective n_eff (comparaison ; n_eff de Korn-Graubard)", 'precision': arrondi(wi),
                        'justes_par_texte': par_texte(wil_q) if wil_q else None, 'largeur_precision': arrondi(wi[1] - wi[0]),
                        'estimation_ponctuelle_dans_l_intervalle': bool(wi[0] <= h['P'] <= wi[1]),
                        'justes_par_texte_defini': note_q is None, 'justes_par_texte_note': note_q}
        else:
            kg_bloc = {'precision': None, 'justes_par_texte': None, 'note': "aucun couple juste ou fausse tiré dans ce domaine : précision non estimable"}
            wil_bloc = dict(kg_bloc)
        if Jt is not None:
            lo, hi = bornes_precision(Jt, Nh, out['echantillon']['juste'], out['echantillon']['fausse'])
            med = float(np.median(Jt / Nh))
            jpt = quantiles(Jt / nt) if nt else None
            if jpt and out['echantillon']['juste'] == 0:
                jpt[0] = 0.0
            beta_bloc = {'methode': "combinaison de tirages Beta(J+1/2, F+1/2) par strate, %d tirages, graine %d" % (self.R, GRAINE),
                         'precision': arrondi([lo, hi]), 'justes_par_texte': arrondi(jpt),
                         'largeur_precision': arrondi(hi - lo), 'mediane_a_posteriori': arrondi(med),
                         'estimation_ponctuelle_dans_l_intervalle': bool(h['P'] is not None and lo <= h['P'] <= hi)}
        else:
            beta_bloc = {'precision': None, 'justes_par_texte': None, 'note': "aucun couple juste ou fausse tiré dans ce domaine : précision non estimable"}
        # --- Clopper-Pearson simultané (Bonferroni) : intervalle GARANTI par construction (précision et justes par texte)
        ig = intervalle_garanti_precision(h['J'], h['F'], h['I'], h['Nd'], p_point=h['P'])
        ij = intervalle_garanti_justes(h['J'], h['F'], h['I'], h['Nd']) if nt else None
        if ig is not None:
            lo, hi = ig['intervalle']
            cp_bloc = {'methode': ("Clopper-Pearson exact par strate, simultané par la borne de Bonferroni (H = %d strates du domaine, %d intervalles simultanés de niveau %.4f) ; "
                                   "borne de la précision = extremum de la combinaison pondérée par le volume (voir intervalle_garanti_precision)" % (ig['H'], ig['intervalles_simultanes'], ig['niveau_par_intervalle'])),
                       'precision': arrondi([lo, hi]), 'largeur_precision': arrondi(hi - lo),
                       'justes_par_texte': arrondi([ij['intervalle'][0] / nt, ij['intervalle'][1] / nt]) if ij else None,
                       'estimation_ponctuelle_dans_l_intervalle': not ig['etendu_pour_inclure_l_estimation_ponctuelle'],
                       'etendu_pour_inclure_l_estimation_ponctuelle': ig['etendu_pour_inclure_l_estimation_ponctuelle'],
                       'H': ig['H'], 'strates_sans_couple_tire': ig['strates_sans_couple_tire'], 'volume_strates_sans_couple_tire': ig['volume_strates_sans_couple_tire'],
                       'part_du_volume_sans_couple_tire': arrondi(ig['part_du_volume_sans_couple_tire']), 'strates_recensees': ig['strates_recensees'],
                       'precision_litterale': arrondi(ig['precision_litterale']), 'niveau_par_strate_litteral': ig['niveau_par_strate_litteral'],
                       'niveau_par_strate_justes': ij['niveau_par_strate'] if ij else None}
        else:
            cp_bloc = {'precision': None, 'justes_par_texte': None, 'note': "domaine vide : précision non définie"}
        blocs = {'clopper_pearson_bonferroni': cp_bloc, 'korn_graubard': kg_bloc, 'wilson_n_eff': wil_bloc, 'beta_jeffreys': beta_bloc}
        for m, b in blocs.items():
            b['statut'] = self.statuts[m]
        if self.methode_principale is None:      # aucune méthode ne satisfait le critère : pas de choix, les trois candidates sont publiées côte à côte
            out['intervalle_principal'] = {'methode_retenue': None, 'precision': None, 'justes_par_texte': None, 'statut': self.statut_sans_principal,
                                           'estimation_ponctuelle_dans_l_intervalle': None}
        else:
            out['intervalle_principal'] = dict(blocs[self.methode_principale], methode_retenue=self.methode_principale)
        out['intervalle_clopper_pearson_bonferroni'] = cp_bloc
        out['intervalle_korn_graubard'] = kg_bloc
        out['intervalle_wilson_n_eff'] = wil_bloc
        out['intervalle_beta_non_valide'] = beta_bloc
        return out, h, Jt

    # ---- bootstrap stratifié par texte (§ 5, secondaire), matrice de multiplicités commune
    def preparer_bootstrap(self):
        D = self.D
        rng = rng_de('bootstrap')
        n = len(D.elements)
        M = np.zeros((self.RB, n))
        cell_clusters = collections.defaultdict(dict)
        for e in range(n):
            cell_clusters[int(D.e_cell[e])].setdefault(int(D.e_texte[e]), []).append(e)
        for c in sorted(cell_clusters):
            cl = [v for _, v in sorted(cell_clusters[c].items())]
            m = len(cl)
            cnt = rng.multinomial(m, np.full(m, 1.0 / m), size=self.RB)     # tirage avec remise de m textes
            for k, elems in enumerate(cl):
                for e in elems:
                    M[:, e] = cnt[:, k]
        self.boot_M = M

    def bootstrap(self, dom):
        D = self.D
        sel = self.selection(dom)
        wj = np.where(sel & (D.e_y == 0), D.e_w, 0.0)
        wf = np.where(sel & (D.e_y == 1), D.e_w, 0.0)
        return self.boot_M @ wj, self.boot_M @ wf

    def resume_bootstrap(self, dom, Jr, Fr, point):
        nt = dom.n_textes
        N = Jr + Fr
        with np.errstate(invalid='ignore', divide='ignore'):
            P = np.where(N > 0, Jr / N, np.nan)
        valide = ~np.isnan(P)
        q = quantiles(P)
        jq = quantiles(Jr / nt) if nt else None
        deg = (q is None) or (q[1] - q[0] < 1e-12)
        moy = float(np.nanmean(P)) if valide.any() else None
        return {'precision': arrondi(q), 'largeur_precision': arrondi(q[1] - q[0]) if q else None, 'justes_par_texte': arrondi(jq), 'tirages_valides': int(valide.sum()), 'degenere': bool(deg),
                'moyenne_replicats_precision': moy, 'precision_ponctuelle': point,
                'note': ("intervalle dégénéré : le rééchantillonnage par texte ne peut produire aucun juste dans une strate qui n'en a pas (I-1)" if deg else None)}


def diviser(a, b):
    """a / b, nan là où b <= 0 (ensemble vide) ; scalaires et vecteurs."""
    a = np.asarray(a, dtype=float)
    b = np.asarray(b, dtype=float)
    with np.errstate(invalid='ignore', divide='ignore'):
        return np.where(b > 0, a / np.where(b > 0, b, 1.0), np.nan)


def derives(Jr, Nr, Jg, Ng, Ja, Na):
    """§ 7 : P(S), P(S'), P_abst, P_ajout, partage de Shapley à deux facteurs (valeur de Shapley de deux joueurs, retraits et ajouts : moyenne des deux
    ordres ; la somme des deux parts est exactement delta P). S = retirés + gardés ; S' = gardés + ajoutés ; J, N : justes et couples jugés (J + F).
    Fonctionne sur des scalaires et sur des vecteurs de tirages."""
    J, N = Jr + Jg, Nr + Ng
    J2, N2 = Jg + Ja, Ng + Na
    P = diviser(J, N)
    P2 = diviser(J2, N2)
    Pabs = diviser(J - Jr, N - Nr)           # P_abst = (J - J_retirés) / (N - N_retirés)
    Paj = diviser(J + Ja, N + Na)            # P_ajout = (J + J_ajoutés) / (N + N_ajoutés)
    dP = P2 - P
    phi_abs = 0.5 * ((Pabs - P) + (P2 - Paj))     # part des retraits
    phi_aj = 0.5 * ((Paj - P) + (P2 - Pabs))      # part des ajouts
    return {'P_S': P, 'P_Sprime': P2, 'P_abst': Pabs, 'P_ajout': Paj, 'delta_P': dP, 'part_abstention': phi_abs, 'part_ajout': phi_aj}


def est_fini(x):
    x = float(x)
    return not math.isnan(x)


# ------------------------------------------------------------------ taille d'échantillon des écartés (§ 6)
def lg_p0(N, K, n):
    """log P(aucun juste dans n tirés sans remise parmi N, dont K justes)."""
    if n > N - K:
        return -math.inf
    return (math.lgamma(N - K + 1) - math.lgamma(N - K - n + 1)) - (math.lgamma(N + 1) - math.lgamma(N - n + 1))


def k_max_zero(N, n, alpha1=0.025):
    """Plus grand nombre K de justes compatible avec 0 juste observé sur n tirés sans remise parmi N : P(0 | K) >= alpha1 (borne exacte hypergéométrique)."""
    if n >= N:
        return 0
    lo, hi = 0, N                  # P(0|K) décroît avec K
    while lo < hi:
        m = (lo + hi + 1) // 2
        if lg_p0(N, m, n) >= math.log(alpha1):
            lo = m
        else:
            hi = m - 1
    return lo


def taille_necessaire(N_ecartes, Jg, cible=CIBLE_R, alpha1=0.025):
    """§ 6 : plus petit n (entier, aucun arrondi optimiste) tel que, avec 0 juste observé sur n écartés tirés sans remise parmi N_ecartes, la borne basse de R_f
    soit >= cible : J_ecarte_max(n) <= Jg (1 - cible) / cible, soit J_ecarte_max(n) <= floor(Jg / 3) pour cible = 0,75."""
    if N_ecartes <= 0:
        return {'n': 0, 'part_des_ecartes': None, 'j_ecarte_max_a_n': 0, 'verifie_minimal': True, 'note': "aucun couple écarté : R_f = 1 par construction"}
    km = math.floor(Jg * (1 - cible) / cible + 1e-12)
    lo, hi = 0, N_ecartes
    while lo < hi:                 # k_max_zero décroît avec n : plus petit n tel que k_max_zero(n) <= km
        m = (lo + hi) // 2
        if k_max_zero(N_ecartes, m, alpha1) <= km:
            hi = m
        else:
            lo = m + 1
    n = lo
    ok = k_max_zero(N_ecartes, n, alpha1) <= km
    pas_avant = (n == 0) or k_max_zero(N_ecartes, n - 1, alpha1) > km
    return {'n': n, 'j_ecarte_max_a_n': k_max_zero(N_ecartes, n, alpha1), 'j_ecarte_max_a_n_moins_1': (k_max_zero(N_ecartes, n - 1, alpha1) if n > 0 else None),
            'j_ecarte_toleré': km, 'part_des_ecartes': n / N_ecartes, 'verifie_minimal': bool(ok and pas_avant)}


# ------------------------------------------------------------------ construction des domaines
class Plan:
    """Domaines de la mesure, par périmètre : 'C' (§ 4) et 'comparable_1412' (comparabilité avec le v1)."""

    def __init__(self, D):
        self.D = D

    def textes_perimetre(self, perim, etat, filtre=False):
        """§ 4 : C (E0 à E7) pour les états et les transitions ; pour une lecture filtrée de E7 (`filtre` vrai), C ∩ textes complets du rejeu filtré E7_pref."""
        D = self.D
        if perim == 'C':
            return D.C_filtre if filtre else D.C
        return D.codes[etat] & D.comp_t

    def n_textes(self, perim, etat, langue, filtre=False):
        D = self.D
        t = self.textes_perimetre(perim, etat, filtre) & (D.tlangue == langue)
        return int(t.sum())

    def masque_perim(self, perim, etat, langue, filtre=False):
        D = self.D
        t = self.textes_perimetre(perim, etat, filtre)
        return t[D.tid] & (D.langue == langue)

    def etat(self, perim, k, langue):
        D = self.D
        m = D.sig[:, k] & self.masque_perim(perim, NOMS_ETATS[k], langue)
        return Domaine('%s|%s|%s' % (perim, LANGUES[langue], NOMS_ETATS[k]), langue, m, self.n_textes(perim, NOMS_ETATS[k], langue), k, perim)

    def etat_S(self, perim, langue, S):
        D = self.D
        m = D.sig[:, 7] & self.masque_perim(perim, 'E7', langue) & (D.strate_S1 if S == 'S1' else ~D.strate_S1)
        return Domaine('%s|%s|E7|S:%s' % (perim, LANGUES[langue], S), langue, m, self.n_textes(perim, 'E7', langue), 7, perim)

    def filtre(self, perim, f, langue, S=None, complement=False):
        D = self.D
        base = D.sig[:, 7] & self.masque_perim(perim, 'E7', langue, filtre=True)         # § 4 : lecture filtrée = C ∩ textes complets du rejeu filtré
        if S:
            base = base & (D.strate_S1 if S == 'S1' else ~D.strate_S1)
        fm = D.flt[f]
        m = base & (~fm if complement else fm)
        nom = '%s|%s|E7|%s%s%s' % (perim, LANGUES[langue], f, '|écartés' if complement else '', ('|S:' + S) if S else '')
        return Domaine(nom, langue, m, self.n_textes(perim, 'E7', langue, filtre=True), 7, perim)

    def transition(self, k, langue):
        """§ 7 : retirés (Ek seul), gardés (les deux), ajoutés (Ek+1 seul), sur C."""
        D = self.D
        base = self.masque_perim('C', None, langue)
        a, b = D.sig[:, k], D.sig[:, k + 1]
        nt = self.n_textes('C', None, langue)
        pre = 'C|%s|%s->%s' % (LANGUES[langue], NOMS_ETATS[k], NOMS_ETATS[k + 1])
        return {'retires': Domaine(pre + '|retirés', langue, base & a & ~b, nt, k, 'C'),
                'gardes': Domaine(pre + '|gardés', langue, base & a & b, nt, k + 1, 'C'),
                'ajoutes': Domaine(pre + '|ajoutés', langue, base & ~a & b, nt, k + 1, 'C')}

    def globale(self, langue):
        """E0 -> E7 : perdus (E0 seul), communs, gagnés (E7 seul), sur C."""
        D = self.D
        base = self.masque_perim('C', None, langue)
        a, b = D.sig[:, 0], D.sig[:, 7]
        nt = self.n_textes('C', None, langue)
        pre = 'C|%s|E0->E7' % LANGUES[langue]
        return {'retires': Domaine(pre + '|retirés', langue, base & a & ~b, nt, 0, 'C'),
                'gardes': Domaine(pre + '|gardés', langue, base & a & b, nt, 7, 'C'),
                'ajoutes': Domaine(pre + '|ajoutés', langue, base & ~a & b, nt, 7, 'C')}


# ------------------------------------------------------------------ validation de couverture
METHODES_PRECISION = ('clopper_pearson_bonferroni', 'korn_graubard', 'wilson_n_eff', 'beta_jeffreys')


def appliquer_couverture(mot, cpath, demandee):
    """Lit la validation de couverture (couverture.json de simuler_couverture.py) AVANT tout calcul d'intervalle, fixe la méthode principale et les statuts, et
    retourne le bloc `validation_estimateur`. Règle de la délégation « intervalle-kg » : la méthode principale est celle que la simulation retient (satisfait le
    critère dans tous les scénarios, la plus étroite en moyenne) ; si aucune ne le satisfait, il n'y a PAS de méthode principale (`intervalle_principal` porte
    methode_retenue = null) et les trois candidates sont publiées côte à côte, chacune avec son statut. `demandee` ('auto' ou un nom de méthode) permet de forcer
    une méthode ; elle garde alors le statut que la simulation lui donne."""
    if not cpath.exists():
        mot.statut_sans_principal = "couverture.json absent : lancer simuler_couverture.py (validation avant usage)"
        mot.methode_principale = None if demandee in ('auto', 'aucune') else demandee
        return {'statut': 'non_fournie', 'note': "couverture.json absent : lancer simuler_couverture.py (validation avant usage)"}
    cv = lire_json(cpath)
    for cle in ('methodes', 'methode_retenue', 'critere', 'repetitions', 'rappel_Rf'):
        if cle not in cv:
            arret("couverture.json n'a pas la clé « %s » : produit par une version antérieure de simuler_couverture.py ? relancer la simulation" % cle)
    def pct(x):
        return ('%.1f' % (100 * x)).replace('.', ',')

    def pct2(x):
        return ('%.2f' % (100 * x)).replace('.', ',')

    def scen(s):
        return '%s, %s, taux vrai de S2 %s %%' % ({'fr': 'français', 'en': 'anglais'}[s['langue']], {'homogene': 'homogène', 'realiste': 'réaliste'}[s['dispositif']],
                                                  ('%g' % (100 * s['taux_vrai_S2'])).replace('.', ','))
    for m in METHODES_PRECISION:
        v = cv['methodes'][m]
        crit = v.get('critere_de_couverture', cv['critere'])
        if m == 'clopper_pearson_bonferroni':
            mot.statuts[m] = (("VALIDÉ, GARANTI PAR CONSTRUCTION (Clopper-Pearson exact par strate, borne de Bonferroni) : couverture simulée minimale %s %% sur %d scénarios, %d répétitions par scénario ; "
                               "critère %s %% ; estimation ponctuelle toujours dans l'intervalle ; conservateur (intervalle large)" % (pct2(v['couverture_minimale']), len(cv['scenarios']), cv['repetitions'], pct(crit)))
                              if v['critere_atteint_partout'] else
                              "NON VALIDÉ par la simulation (couverture minimale %s %% pour %s %% requis, scénario : %s) : anomalie, la construction est censée être garantie" % (
                                  pct(v['couverture_minimale']), pct(crit), scen(v['scenario_du_minimum'])))
        elif v['critere_atteint_partout']:
            mot.statuts[m] = "validé par simulation (couverture minimale %s %%, %d répétitions par scénario)" % (pct(v['couverture_minimale']), cv['repetitions'])
        else:
            mot.statuts[m] = ("non validé" + ("" if m == 'beta_jeffreys' else " ; intervalle approché, sans garantie") +
                              " (couverture minimale %s %% pour %s %% requis, scénario : %s ; %d scénarios sur %d en échec (couverture ou estimation ponctuelle dans l'intervalle) ; estimation ponctuelle hors de l'intervalle "
                              "jusqu'à %s %% des répétitions)" % (pct(v['couverture_minimale']), pct(crit).replace(',0', ''), scen(v['scenario_du_minimum']),
                                                                  len(v['scenarios_en_echec']), len(cv['scenarios']), pct(v['ponctuelle_hors_intervalle_max'])))
    ancien = cpath.parent / 'couverture_v1_beta_4000rep.json'
    if ancien.exists():       # première validation (4 000 répétitions, Beta seul) : mesure défavorable ancienne, gardée
        mot.statuts['beta_jeffreys'] += " ; première validation, 4 000 répétitions : couverture minimale %s %% (%s)" % (pct(lire_json(ancien)['couverture_minimale']), ancien.name)
    retenue = cv['methode_retenue']
    if demandee == 'auto':
        mot.methode_principale = retenue
    elif demandee == 'aucune':
        mot.methode_principale = None
    else:
        mot.methode_principale = demandee
    mot.statut_sans_principal = ("AUCUNE MÉTHODE VALIDÉE : aucune des quatre méthodes ne satisfait le critère de couverture (%.0f %%) et d'estimation ponctuelle dans l'intervalle dans tous "
                                 "les scénarios ; pas de méthode principale choisie (décision de l'orchestration) ; voir intervalle_korn_graubard, intervalle_wilson_n_eff, "
                                 "intervalle_beta_non_valide et couverture.json" % (100 * cv['critere']))
    nom_rf = 'composantes_alpha_%s' % ALPHA_COMPOSANTE_RF
    vrf = cv['rappel_Rf']['methodes'].get(nom_rf)
    if vrf is None:
        arret("couverture.json ne simule pas la méthode %s de R_f" % nom_rf)
    mot.statut_rf = ("validé par simulation (couverture minimale %s %% sur %d scénarios de R_f, %d répétitions par scénario)" % (
        pct(vrf['couverture_minimale']), len(cv['rappel_Rf']['scenarios']), cv['rappel_Rf']['repetitions']) if vrf['critere_atteint_partout'] else
        "non validé (couverture minimale %s %%, scénario %s)" % (pct(vrf['couverture_minimale']), vrf['scenario_du_minimum']))
    if cv['rappel_Rf']['methode_retenue'] != nom_rf:
        sys.stderr.write("AVERTISSEMENT § 6 : R_f calculé avec %s, mais couverture.json retient %s\n" % (nom_rf, cv['rappel_Rf']['methode_retenue']))
    validation = {'fichier': cpath.name, 'sha256': sha256_fichier(cpath), 'critere': cv['critere'], 'repetitions': cv['repetitions'],
                  'methode_retenue': retenue, 'methode_principale_employee': mot.methode_principale,
                  'methodes': {m: {c: cv['methodes'][m][c] for c in ('couverture_minimale', 'scenario_du_minimum', 'ponctuelle_hors_intervalle_max',
                                                                       'largeur_moyenne_sur_les_scenarios', 'critere_atteint_partout')} for m in METHODES_PRECISION},
                  'statuts': dict(mot.statuts),
                  'rappel_Rf': {'methode_employee': nom_rf, 'statut': mot.statut_rf, 'methode_retenue': cv['rappel_Rf']['methode_retenue']},
                  'critere_atteint_partout': retenue is not None,
                  'statut': ('validé : %s' % retenue) if retenue else 'NON VALIDÉ : aucune méthode ne satisfait le critère ; le § 5 bloque la campagne et remonte'}
    if retenue is None:
        sys.stderr.write("AVERTISSEMENT § 5 : aucune méthode d'intervalle ne satisfait le critère de couverture (%s) : pas de méthode principale ; les trois candidates sont publiées\n" % (
            ' ; '.join('%s %.3f' % (m, cv['methodes'][m]['couverture_minimale']) for m in METHODES_PRECISION)))
    return validation


# ------------------------------------------------------------------ programme principal
def principal(a):
    camp = pathlib.Path(a.campagne)
    sortie = pathlib.Path(a.sortie)
    sortie.mkdir(parents=True, exist_ok=True)
    global GRAINE
    GRAINE = a.graine
    D = Donnees(camp)
    D.lire_natures(camp / 'etats')
    mot = Moteur(D, a.tirages_beta, a.tirages_bootstrap)
    validation = appliquer_couverture(mot, pathlib.Path(a.couverture) if a.couverture else sortie / 'couverture.json', a.methode_principale)
    plan = Plan(D)
    mot.preparer_bootstrap()
    controles = {}
    registre = {}          # nom de domaine -> (Jr bootstrap, Fr bootstrap, estimation ponctuelle ...)

    def evaluer(dom, boot=True):
        res, h, Jt = mot.evaluer(dom)
        if boot:
            Jr, Fr = mot.bootstrap(dom)
            res['intervalle_secondaire_bootstrap'] = mot.resume_bootstrap(dom, Jr, Fr, h['P'])
            registre[dom.nom] = {'Jr': Jr, 'Fr': Fr, 'h': h, 'dom': dom}
        return res, h, Jt

    # ---------------- § 4 : ensemble commun C
    n_c = {LANGUES[l]: int((D.C & (D.tlangue == l)).sum()) for l in (0, 1)}
    n_tot = {LANGUES[l]: int((D.tlangue == l).sum()) for l in (0, 1)}
    hors_c = {}
    for nom in NOMS_ETATS + ['E7_pref']:
        hors_c[nom] = sorted([{'langue': t[0], 'type_de_texte': t[1], 'fiche': t[2], 'interruption': x.get('interruption'), 'phase': x.get('phase'),
                               'temps_s': x.get('temps'), 'hors_de_C': bool(not D.C[D.tidx[t]])} for t, x in D.exclus[nom].items()],
                            key=lambda z: (z['langue'], z['type_de_texte'], z['fiche']))
    for z in hors_c['E7_pref']:           # § 4 : le rejeu filtré ne définit pas C ; ses textes interrompus sortent des seules lectures filtrées
        z['hors_des_lectures_filtrees'] = True
    union_hors_c = sorted([D.textes[i] for i in range(len(D.textes)) if not D.C[i]])
    e_hors_c = int((~D.C[D.e_texte]).sum())
    n_cf = {LANGUES[l]: int((D.C_filtre & (D.tlangue == l)).sum()) for l in (0, 1)}
    perdus_rejeu = sorted([D.textes[i] for i in range(len(D.textes)) if D.C[i] and not D.C_filtre[i]])      # dans C, perdus par le rejeu filtré
    e_hors_cf = int((~D.C_filtre[D.e_texte]).sum())
    ensemble_commun = {'definition': "§ 4 : C = textes exécutés jusqu'au bout (non interrompus) dans les états E0 à E7, au délai de 300 s ; "
                                     "les comparaisons entre états se font sur C, les textes hors de C sont comptés et listés par état",
                       'lectures_filtrees': "les lectures filtrées de E7 (filtres A-c, A-pref, A-pref_historique, A-lex, A-lex_vacuites, A-cert, A-renf et R_f) se lisent sur C ∩ textes complets du rejeu "
                                            "filtré E7_pref (`textes_dans_C_et_rejeu_filtre`) ; les textes de C perdus par ce rejeu sont listés (`textes_de_C_perdus_par_le_rejeu_filtre`) ; "
                                            "un texte interrompu seulement dans le rejeu filtré reste dans C pour les états et les transitions",
                       'textes_total': n_tot, 'textes_dans_C': n_c, 'textes_hors_C': [{'langue': t[0], 'type_de_texte': t[1], 'fiche': t[2]} for t in union_hors_c],
                       'textes_dans_C_et_rejeu_filtre': n_cf,
                       'textes_de_C_perdus_par_le_rejeu_filtre': [{'langue': t[0], 'type_de_texte': t[1], 'fiche': t[2]} for t in perdus_rejeu],
                       'hors_C_par_etat': hors_c,
                       'couples_tires_hors_de_C': e_hors_c, 'couples_tires_hors_de_C_et_du_rejeu_filtre': e_hors_cf, 'couples_tires_total': len(D.elements),
                       'traitement_des_tires_hors_de_C': "contribuent 0 (domaine d'estimation de Horvitz-Thompson : l'estimation reste sans biais ; poids N_h/n_h inchangés)",
                       'remarque_E7_lex': "E7_lex n'a pas d'exécution propre (filtre calculé sur la sortie de E7) : pas de liste d'exclusion",
                       'second_passage_3600s': "non applicable aux données du 19/12 (aucun rejeu à 3 600 s) : l'effet du délai n'est pas mesuré ici (§ 4)"}

    # ---------------- § 5 : états, par S, filtres, par périmètre
    par_perim = {}
    for perim in ('C', 'comparable_1412'):
        blocs = {}
        for l in (0, 1):
            lg = LANGUES[l]
            b = {'etats': {}, 'E7_par_S': {}, 'filtres_de_E7': {}}
            for k in range(8):
                b['etats'][NOMS_ETATS[k]] = evaluer(plan.etat(perim, k, l))[0]
            for S in ('S1', 'S2'):
                b['E7_par_S'][S] = evaluer(plan.etat_S(perim, l, S))[0]
            for f in FILTRES:
                if lg == 'en' and f in FILTRES_FR_SEUL:
                    continue
                fb = evaluer(plan.filtre(perim, f, l))[0]
                fb['par_S'] = {S: evaluer(plan.filtre(perim, f, l, S))[0] for S in ('S1', 'S2')}
                if f in D.nulls:
                    dom = plan.filtre(perim, f, l)
                    nl = D.nulls[f] & D.sig[:, 7] & dom_perim_mask(plan, perim, l)
                    fb['nulls_comptes_non_retenus'] = int(nl.sum())
                    fb['nulls_note'] = "I-2 : un null du filtre est compté non retenu (règle du v1) ; A-lex_vacuites lit les couples sans appui lexical comme retenus" if f.startswith('A-lex') or f == 'A-pref' else None
                b['filtres_de_E7'][f] = fb
            blocs[lg] = b
        par_perim[perim] = blocs

    # ---------------- § 5 : Clopper-Pearson par strate (cellule de tirage) et bruts par S
    strates = {}
    for c, nom in enumerate(D.noms_cellules):
        sel = D.e_cell == c
        J = int((sel & (D.e_y == 0)).sum())
        F = int((sel & (D.e_y == 1)).sum())
        I = int((sel & (D.e_y == 2)).sum())
        cp = cp_binom_upper_lower(J, J + F) if J + F else None
        strates[nom] = {'N': int(D.cell_N[c]), 'n_tires': int(D.cell_n[c]), 'poids': float(D.cell_N[c] / D.cell_n[c]), 'juste': J, 'fausse': F, 'indecidable': I,
                        'precision_observee': (J / (J + F)) if J + F else None,
                        'clopper_pearson_95': arrondi(cp), 'borne_haute_zero_juste': ((1 - 0.025 ** (1.0 / (J + F))) if (J == 0 and J + F) else None)}
    cp_S = {}
    for perim in ('C',):
        for l in (0, 1):
            for S in ('S1', 'S2'):
                dom = plan.etat_S(perim, l, S)
                h = mot.ht(dom)
                J, F = int(h['J'].sum()), int(h['F'].sum())
                cp_S['%s|E7|S:%s' % (LANGUES[l], S)] = {'juste': J, 'fausse': F, 'clopper_pearson_95_brut': arrondi(cp_binom_upper_lower(J, J + F)) if J + F else None,
                                                        'borne_haute_zero_juste': (1 - 0.025 ** (1.0 / (J + F))) if (J == 0 and J + F) else None,
                                                        'note': "effectifs bruts non pondérés des couples tirés dans E7 (périmètre C) ; la combinaison pondérée est l'intervalle principal"}

    # ---------------- § 6 : R_f
    rf = {}
    for l in (0, 1):
        lg = LANGUES[l]
        rf[lg] = {}
        for f in FILTRES:
            if lg == 'en' and f in FILTRES_FR_SEUL:
                continue
            kept = plan.filtre('C', f, l)
            ecart = plan.filtre('C', f, l, complement=True)
            hk, he = mot.ht(kept), mot.ht(ecart)
            Jk, Nk = mot.tirages_beta(Domaine('rf|' + kept.nom, l, kept.masque, kept.n_textes), hk)
            Je, Ne = mot.tirages_beta(Domaine('rf|' + ecart.nom, l, ecart.masque, ecart.n_textes), he)
            blo = {'filtre': f, 'volume_gardes': kept.volume, 'volume_ecartes': ecart.volume,
                   'echantillon_gardes': {'juste': int(hk['J'].sum()), 'fausse': int(hk['F'].sum()), 'indecidable': int(hk['I'].sum())},
                   'echantillon_ecartes': {'juste': int(he['J'].sum()), 'fausse': int(he['F'].sum()), 'indecidable': int(he['I'].sum())},
                   'J_garde': hk['Jhat'], 'J_ecarte': he['Jhat'],
                   'R_f': (hk['Jhat'] / (hk['Jhat'] + he['Jhat'])) if hk['Jhat'] + he['Jhat'] > 0 else None,
                   'volume_ecartes_dans_strates_sans_echantillon': he['sans_echantillon']}
            # intervalle principal : Korn-Graubard par composante, encadrement monotone (intervalle_rapport_filtre)
            ir = intervalle_rapport_filtre(hk['J'], hk['J'] + hk['F'] + hk['I'], he['J'], he['J'] + he['F'] + he['I'], D.cell_n, D.cell_N, kept.volume, ecart.volume)
            if ir['R_f'] is not None and ir['R_f_point'] is not None and ir['R_f'][0] is not None and ir['R_f'][1] is not None:
                dans = bool(ir['R_f'][0] <= ir['R_f_point'] <= ir['R_f'][1])
            else:
                dans = None
            Jg_iv, Je_iv = ir['garde']['intervalle'], ir['ecarte']['intervalle']
            blo['intervalle_principal'] = {'methode': ("Korn-Graubard de J_garde et de J_ecarte séparément (chacun au niveau bilatéral %.1f %%), encadrement monotone "
                                                       "R_lo = Jg_lo/(Jg_lo+Je_hi), R_hi = Jg_hi/(Jg_hi+Je_lo) : niveau d'au moins %.0f %% par la borne de l'union ; "
                                                       "voir statut" % (100 * (1 - ir['alpha_composante']), 100 * (1 - 2 * ir['alpha_composante']))),
                                           'statut': mot.statut_rf,
                                           'J_garde': arrondi(Jg_iv), 'J_ecarte': arrondi(Je_iv), 'R_f': arrondi(ir['R_f']),
                                           'borne_basse_R_f_publiee': arrondi(ir['R_f'][0]) if ir['R_f'] else None,
                                           'J_ecarte_maximal_plausible': arrondi(Je_iv[1]) if Je_iv else None,
                                           'estimation_ponctuelle_dans_l_intervalle': dans,
                                           'taille_effective_garde': ir['garde']['kg'], 'taille_effective_ecarte': ir['ecarte']['kg'],
                                           'notes': [x['note'] for x in (ir['garde'], ir['ecarte']) if x.get('note')]}
            # ancien intervalle (tirages Beta joints, § 5 du projet 0.1) : gardé, NON VALIDÉ
            if Jk is None:
                Jk = np.zeros(mot.R)
            if Je is None:
                Je = np.zeros(mot.R)
            with np.errstate(invalid='ignore', divide='ignore'):
                R = np.where(Jk + Je > 0, Jk / (Jk + Je), np.nan)
            jk_lo = quantiles(Jk)
            je_q = quantiles(Je)
            if blo['echantillon_gardes']['juste'] == 0 and jk_lo:
                jk_lo[0] = 0.0
            if blo['echantillon_ecartes']['juste'] == 0 and je_q:
                je_q[0] = 0.0
            rq = quantiles(R)
            blo['intervalle_beta_non_valide'] = {'statut': mot.statut_beta_rf,
                                                 'J_garde': arrondi(jk_lo), 'J_ecarte': arrondi(je_q), 'R_f': arrondi(rq),
                                                 'borne_basse_R_f_publiee': arrondi(rq[0]) if rq else None,
                                                 'J_ecarte_maximal_plausible': arrondi(je_q[1]) if je_q else None,
                                                 'estimation_ponctuelle_dans_l_intervalle': bool(rq is not None and blo['R_f'] is not None and rq[0] <= blo['R_f'] <= rq[1]),
                                                 'methode': "tirages Beta de Jeffreys joints pour J_garde et J_ecarte (§ 5), %d tirages ; quantiles 2,5 et 97,5 %%" % mot.R}
            nul = int((D.nulls[f] & D.sig[:, 7] & dom_perim_mask(plan, 'C', l)).sum()) if f in D.nulls else 0
            blo['nulls_du_filtre_comptes_ecartes'] = nul
            # taille d'échantillon des écartés (hypothèse : 0 juste écarté observé), effectifs du 19/12
            Jg_point = hk['Jhat']
            Jg_bas = Jg_iv[0] if Jg_iv else 0.0       # borne basse de J_garde : Korn-Graubard (l'ancienne, Beta, est non validée)
            blo['taille_echantillon_ecartes_pour_R_ge_0_75'] = {
                'hypothese': "0 juste observé parmi n couples écartés tirés sans remise (tirage simple, sans stratification : celle du § 6 ne peut que réduire n)",
                'N_ecartes': ecart.volume, 'J_garde_point': Jg_point, 'J_garde_borne_basse_korn_graubard': Jg_bas,
                'critere_conservateur_J_garde_borne_basse': dict(taille_necessaire(ecart.volume, Jg_bas), J_garde_utilise=Jg_bas),
                'critere_conservateur_J_garde_borne_basse_beta_non_valide': dict(taille_necessaire(ecart.volume, jk_lo[0] if jk_lo else 0.0), J_garde_utilise=jk_lo[0] if jk_lo else 0.0,
                                                                                note="ancien calcul (borne basse de J_garde par tirages Beta, non validée), gardé pour comparaison"),
                'critere_J_garde_au_point': dict(taille_necessaire(ecart.volume, Jg_point), J_garde_utilise=Jg_point),
                'regle': "n minimal (entier, aucun arrondi optimiste) tel que J_ecarte_max(n) <= J_garde x (1 - 0,75) / 0,75, J_ecarte_max(n) étant la borne exacte "
                         "hypergéométrique à 97,5 % unilatéral pour 0 juste observé"}
            rf[lg][f] = blo

    # ---------------- § 7 : transitions (sur C)
    trans = {}
    for l in (0, 1):
        lg = LANGUES[l]
        trans[lg] = {}
        paires = [(k, plan.transition(k, l)) for k in range(7)] + [('E0->E7', plan.globale(l))]
        for k, tr in paires:
            nom = ('%s->%s' % (NOMS_ETATS[k], NOMS_ETATS[k + 1])) if isinstance(k, int) else k
            res = {}
            drs = {}
            hh = {}
            for g, dom in tr.items():
                r, h, Jt = evaluer(dom)
                res[g] = r
                hh[g] = h
                if Jt is None:
                    Jt = np.zeros(mot.R)
                drs[g] = Jt
            hr, hg, ha = hh['retires'], hh['gardes'], hh['ajoutes']
            pt = derives(hr['Jhat'], hr['Nhat'], hg['Jhat'], hg['Nhat'], ha['Jhat'], ha['Nhat'])
            dr = derives(drs['retires'], hr['Nhat'], drs['gardes'], hg['Nhat'], drs['ajoutes'], ha['Nhat'])
            jr, jb = registre[tr['retires'].nom], registre[tr['gardes'].nom]
            ja_ = registre[tr['ajoutes'].nom]
            db = derives(jr['Jr'], jr['Jr'] + jr['Fr'], jb['Jr'], jb['Jr'] + jb['Fr'], ja_['Jr'], ja_['Jr'] + ja_['Fr'])
            nt = tr['retires'].n_textes
            exact = {g: dom.volume for g, dom in tr.items()}
            statut_change = hyp_change = None
            if isinstance(k, int):
                gm = tr['gardes'].masque
                statut_change = int((gm & (D.statut[:, k] != D.statut[:, k + 1])).sum())
                hyp_change = int((gm & (D.nhyp[:, k] != D.nhyp[:, k + 1])).sum())
            # intervalles GARANTIS des grandeurs de transition : les quatre précisions P_S, P_S', P_abst (= gardés), P_ajout (= retirés + gardés + ajoutés) sont des précisions de
            # domaines ; chacune reçoit son intervalle garanti à alpha/k (k = domaines distincts, 4 au plus ; borne de Bonferroni), et ΔP, P_abst, P_ajout, les deux parts de Shapley sont des combinaisons linéaires de ces
            # quatre précisions : leur borne est l'arithmétique d'intervalles, garantie simultanément (une seule erreur alpha) ; conservatrice (elle ignore la corrélation entre domaines)
            mr, mg, ma = (tr[g].masque for g in ('retires', 'gardes', 'ajoutes'))
            masques = {'P_S': mr | mg, 'P_Sprime': mg | ma, 'P_abst': mg, 'P_ajout': mr | mg | ma}
            # les variables dont le domaine est le même sont UNE seule variable (E2 -> E3 : aucun couple retiré ni ajouté, S = S' = gardés : ΔP = 0 exactement) ;
            # alpha est partagé entre les domaines distincts
            groupes = {}
            for nom_, m_ in masques.items():
                groupes.setdefault(m_.tobytes(), []).append(nom_)
            a_g = ALPHA_GARANTI / len(groupes)

            def ig_masque(m_):
                h_ = mot.ht(Domaine('garanti', l, m_, nt))
                r_ = intervalle_garanti_precision(h_['J'], h_['F'], h_['I'], h_['Nd'], a_g)
                return r_['intervalle'] if r_ else None
            iv_groupe = {cle_g: ig_masque(masques[noms_g[0]]) for cle_g, noms_g in groupes.items()}
            cle_de = {nom_: cle_g for cle_g, noms_g in groupes.items() for nom_ in noms_g}
            ivg = {nom_: iv_groupe[cle_de[nom_]] for nom_ in masques}

            def cmb(coefs):
                par_g = {}
                for nom_, c_ in coefs.items():
                    par_g[cle_de[nom_]] = par_g.get(cle_de[nom_], 0.0) + c_
                utiles = [(c_, iv_groupe[g_]) for g_, c_ in par_g.items() if c_ != 0.0]
                return combinaison_intervalles_garantis([x for _, x in utiles], [c_ for c_, _ in utiles]) if utiles else [0.0, 0.0]
            ivg['delta_P'] = cmb({'P_S': -1.0, 'P_Sprime': 1.0})
            ivg['part_abstention'] = cmb({'P_S': -0.5, 'P_Sprime': 0.5, 'P_abst': 0.5, 'P_ajout': -0.5})
            ivg['part_ajout'] = cmb({'P_S': -0.5, 'P_Sprime': 0.5, 'P_ajout': 0.5, 'P_abst': -0.5})
            indic = {}
            for cle_, lib in (('P_S', 'P_S'), ('P_Sprime', 'P_Sprime'), ('P_abst', 'P_abst'), ('P_ajout', 'P_ajout'), ('delta_P', 'delta_P'),
                              ('part_abstention', 'part_abstention'), ('part_ajout', 'part_ajout')):
                v = float(pt[cle_]) if est_fini(pt[cle_]) else None
                iv = quantiles(dr[cle_])
                ib = quantiles(db[cle_])
                indic[lib] = {'valeur': v, 'intervalle_principal': arrondi(iv), 'intervalle_bootstrap': arrondi(ib),
                              'intervalle_garanti': arrondi(ivg[cle_]) if ivg[cle_] is not None else None}
            ijr = intervalle_garanti_justes(hr['J'], hr['F'], hr['I'], hr['Nd'], ALPHA_GARANTI / 2.0)
            ija = intervalle_garanti_justes(ha['J'], ha['F'], ha['I'], ha['Nd'], ALPHA_GARANTI / 2.0)
            # un domaine vide a exactement 0 juste (intervalle [0 ; 0]), il ne coûte pas de alpha
            dJ_garanti = combinaison_intervalles_garantis([ija['intervalle'] if ija else [0.0, 0.0], ijr['intervalle'] if ijr else [0.0, 0.0]], [1.0, -1.0])
            dJ = (ha['Jhat'] - hr['Jhat']) / nt
            dJd = (drs['ajoutes'] - drs['retires']) / nt
            dJb = (ja_['Jr'] - jr['Jr']) / nt
            conc = {}
            for g in ('retires', 'ajoutes'):
                cnt = collections.Counter(D.tid[tr[g].masque].tolist())
                conc[g] = [{'texte': list(D.textes[t]), 'couples': n} for t, n in cnt.most_common(3)]
            res_t = {'statut_intervalles_principaux': "les intervalles `intervalle_principal` de precision.* et de variation_justes_par_texte sont des combinaisons de tirages Beta de Jeffreys JOINTS "
                                                      "(P_S, P_abst, P_ajout, partage de Shapley) : NON VALIDÉS (méthode du § 5 dont la couverture est insuffisante). "
                                                      "`intervalle_garanti` : borne CONSERVATRICE par la construction de Clopper-Pearson simultané (Bonferroni) : P_S, P_S', P_abst, P_ajout sont les "
                                                      "précisions de quatre domaines (retirés + gardés ; gardés + ajoutés ; gardés ; tous), chacune à alpha/k (k = nombre de domaines distincts, 4 au plus ; deux domaines identiques sont une seule variable : ΔP vaut alors 0 exactement) ; ΔP, les deux parts de Shapley et les quatre "
                                                      "précisions sont donc simultanés (couverture >= 95 % pour l'ensemble) ; la borne de ΔP ignore la corrélation entre domaines : très large, elle n'a de valeur que garantie. "
                                                      "Variation des justes par texte : intervalles garantis des justes des ajoutés et des retirés, chacun à alpha/2. "
                                                      "Les intervalles des ensembles retirés / gardés / ajoutés (clé ensembles) portent les quatre méthodes",
                     'concentration_par_texte': conc, 'effectifs_exacts': {'retires': exact['retires'], 'ajoutes': exact['ajoutes'], 'gardes': exact['gardes'],
                                          'S': exact['retires'] + exact['gardes'], 'Sprime': exact['gardes'] + exact['ajoutes'],
                                          'gardes_avec_statut_change': statut_change, 'gardes_avec_nombre_d_hypotheses_change': hyp_change},
                     'ensembles': res,
                     'identite_comptable': {
                         'J_S': hr['Jhat'] + hg['Jhat'], 'J_retires': hr['Jhat'], 'J_ajoutes': ha['Jhat'], 'J_Sprime': hg['Jhat'] + ha['Jhat'],
                         'N_S': hr['Nhat'] + hg['Nhat'], 'N_retires': hr['Nhat'], 'N_ajoutes': ha['Nhat'], 'N_Sprime': hg['Nhat'] + ha['Nhat'],
                         'ecart_J': (hg['Jhat'] + ha['Jhat']) - ((hr['Jhat'] + hg['Jhat']) - hr['Jhat'] + ha['Jhat']),
                         'ecart_N': (hg['Nhat'] + ha['Nhat']) - ((hr['Nhat'] + hg['Nhat']) - hr['Nhat'] + ha['Nhat']),
                         'ecart_volume_exact': (exact['gardes'] + exact['ajoutes']) - ((exact['retires'] + exact['gardes']) - exact['retires'] + exact['ajoutes'])},
                     'precision': indic,
                     'somme_des_parts_moins_delta_P': (float(pt['part_abstention'] + pt['part_ajout'] - pt['delta_P']) if est_fini(pt['delta_P']) else None),
                     'variation_justes_par_texte': {'valeur': dJ, 'intervalle_principal': arrondi(quantiles(dJd)), 'intervalle_bootstrap': arrondi(quantiles(dJb)),
                                                    'intervalle_garanti': arrondi([x / nt for x in dJ_garanti]) if dJ_garanti is not None else None,
                                                    'textes': nt, 'justes_par_texte_S': (hr['Jhat'] + hg['Jhat']) / nt, 'justes_par_texte_Sprime': (hg['Jhat'] + ha['Jhat']) / nt}}
            res_t['_brut'] = {'pt': {c: (float(v) if est_fini(v) else None) for c, v in pt.items()},
                              'hr': hr['Jhat'], 'hg': hg['Jhat']}
            trans[lg][nom] = res_t

    # ---------------- § 7 : remplacements (même texte, même famille à 2 caractères)
    remplacements = remplacements_calcul(D, plan)

    # ---------------- § 9 : ventilations
    ventil = ventilations(D, mot, plan)

    # ---------------- comparaison v1
    comparaison = comparaison_v1(camp, par_perim)

    # ---------------- note M-1
    m1 = note_m1(par_perim)

    # ---------------- contrôles du § 8
    controles['1'] = controle_1(D, plan)
    controles['2'] = controle_2(D, mot, registre)
    controles['3'] = controle_3(trans)
    controles['4'] = controle_4(registre)
    controles['5'] = controle_5(D)
    controles['6'] = controle_6(camp / 'etats', a.ablation)
    publiable = all(c['ok'] for c in controles.values())

    for lg in trans:
        for nom in trans[lg]:
            trans[lg][nom].pop('_brut', None)

    out = {'version': 'mesure_v2', 'specification': "docs/mesures/PROTOCOLE_C5_SUIVANTE_RAPPEL.md §§ 4 à 9 (projet 0.2)",
           'campagne': str(camp), 'graine': GRAINE, 'tirages_beta': mot.R, 'tirages_bootstrap': mot.RB,
           'publiable': publiable,
           'entrees_sha256': D.entrees,
           'ensemble_commun': ensemble_commun,
           'estimateur': {'point': "Horvitz-Thompson par strate (poids N_h/n_h) ; précision = J^/(J^+F^) ; justes par texte = J^/textes ; indécidables à part",
                          'intervalle_principal': ("méthode retenue par la validation de couverture (couverture.json, champ methode_retenue) ; null si aucune ne satisfait le critère. "
                                                   "Candidates, toujours publiées : clopper_pearson_bonferroni (Clopper-Pearson exact par strate, simultané par la borne de Bonferroni : GARANTI par construction, "
                                                   "conservateur ; critère de 95 %), korn_graubard (Clopper-Pearson à taille effective n_eff = p(1-p)/V, variance de Horvitz-Thompson stratifiée "
                                                   "par linéarisation, df = n - H, n_eff plafonné à n ; n_eff = n déclaré si p estimé nul ou variance nulle : APPROCHÉ), wilson_n_eff (Wilson à la même n_eff : APPROCHÉ), "
                                                   "beta_jeffreys (combinaison de tirages Beta(J_h+1/2,F_h+1/2) par strate pondérée par w_h (J_h+F_h) : ancien intervalle du § 5, NON VALIDÉ)"),
                          'intervalle_R_f': "Korn-Graubard de J_garde et J_ecarte séparément, encadrement monotone (intervalle_rapport_filtre) ; ancien intervalle Beta gardé, non validé",
                          'justes_par_texte': "intervalle = intervalle de q = J^/volume exact (total de Horvitz-Thompson rapporté au volume) multiplié par volume / textes (Korn-Graubard) ; garanti : Clopper-Pearson simultané des justes du domaine (intervalle_garanti_justes) divisé par le nombre de textes",
                          'intervalle_secondaire': "bootstrap stratifié par texte (strate = cellule de tirage), marqué dégénéré quand la largeur est nulle",
                          'strates': "cellules de tirage (langue|classe|S1/S2|signature[|motif de filtres])"},
           'par_perimetre': par_perim,
           'strates_clopper_pearson': strates, 'clopper_pearson_par_S_bruts': cp_S,
           'rappel_filtres_R_f': rf,
           'transitions': trans,
           'remplacements': remplacements,
           'correction_effective_de_K': correction_k_note(),
           'ventilations': ventil,
           'comparaison_v1': comparaison, 'm1_note': m1,
           'controles': controles,
           'limites': limites(D)}
    out['validation_estimateur'] = validation
    chemin = sortie / 'resultats_v2.json'
    with open(chemin, 'w', encoding='utf-8') as f:
        json.dump(out, f, ensure_ascii=False, indent=1, sort_keys=True, default=float)
        f.write('\n')
    if not publiable:
        for n, c in controles.items():
            if not c['ok']:
                sys.stderr.write('CONTRÔLE %s ÉCHEC : %s\n' % (n, c.get('message')))
        sys.stderr.write("PUBLICATION ARRÊTÉE : resultats_v2.json écrit avec \"publiable\": false\n")
        return 2
    print('mesurer_v2 : ok, %d domaines, contrôles 1 à 6 passés (6 : %s)' % (len(registre), controles['6'].get('statut')))
    return 0


def dom_perim_mask(plan, perim, langue):
    """Couples des textes d'une lecture filtrée de E7 (§ 4 : C ∩ textes complets du rejeu filtré ; périmètre du 14/12 : textes de E7 comparables)."""
    return plan.masque_perim(perim, 'E7', langue, filtre=True)


# ------------------------------------------------------------------ § 7 remplacements
def remplacements_calcul(D, plan):
    """§ 7 : un remplacement est un couple faux retiré et un couple juste ajouté, sur le même texte et dans la même famille à deux caractères.
    La population ne connaît pas les jugements des couples non tirés : on publie (a) les candidats mécaniques (textes x familles à deux caractères qui
    ont à la fois un retiré et un ajouté, sans jugement), (b) les remplacements observés dans l'échantillon (au moins un retiré tiré jugé fausse et
    au moins un ajouté tiré jugé juste, même texte, même famille), sans extrapolation (les paires ne sont pas tirées conjointement)."""
    out = {}
    jug = {}
    for e, (p, y) in enumerate(zip(D.e_pop.tolist(), D.e_y.tolist())):
        jug[p] = y
    for l in (0, 1):
        lg = LANGUES[l]
        out[lg] = {}
        for k in range(7):
            tr = plan.transition(k, l)
            nom = '%s->%s' % (NOMS_ETATS[k], NOMS_ETATS[k + 1])
            ret = np.nonzero(tr['retires'].masque)[0]
            ajo = np.nonzero(tr['ajoutes'].masque)[0]
            if len(ret) == 0 or len(ajo) == 0:
                out[lg][nom] = {'retires': int(len(ret)), 'ajoutes': int(len(ajo)), 'candidats_textes_familles': 0, 'observes_dans_l_echantillon': 0,
                                'note': "aucun retiré ou aucun ajouté : pas de remplacement possible"}
                continue
            fam = lambda i: (int(D.tid[i]), D.cles[i][3][:2])
            sr = collections.defaultdict(list)
            sa = collections.defaultdict(list)
            for i in ret:
                sr[fam(i)].append(int(i))
            for i in ajo:
                sa[fam(i)].append(int(i))
            cand = sorted(set(sr) & set(sa))
            obs = []
            for c in cand:
                if any(jug.get(i) == 1 for i in sr[c]) and any(jug.get(i) == 0 for i in sa[c]):
                    obs.append({'texte': list(D.textes[c[0]][:2]) + [D.textes[c[0]][2]], 'famille_2c': c[1],
                                'retires_faux_tires': sum(1 for i in sr[c] if jug.get(i) == 1), 'ajoutes_justes_tires': sum(1 for i in sa[c] if jug.get(i) == 0)})
            out[lg][nom] = {'retires': int(len(ret)), 'ajoutes': int(len(ajo)), 'candidats_textes_familles': len(cand),
                            'observes_dans_l_echantillon': len(obs), 'observes': obs,
                            'note': "comptés à part ; observés = limite basse sur l'échantillon, sans extrapolation à la population"}
    return out


def correction_k_note():
    return {'statut': "non_calculee",
            'definition_du_protocole': "§ 7 : un couple ajouté et juste dont la preuve, dans S', emploie un élément de K modifié entre S et S'",
            'ce_qui_manque': [
                "codage_preuves.jsonl (forme compacte) identifie les appuis lexicaux (clé de la table alternatives, sens témoin s0 et sn) et les faits sens/4 "
                "hypothétiques (sk), mais ne porte, pour les appuis non lexicaux (noms propres, individus, tranche 2), qu'un nombre (x) sans identifiant d'élément de K ;",
                "la différence de K entre deux états demande de comparer les k.pl (387 Mo par état ; leurs empreintes diffèrent à chaque état) élément par élément, "
                "et de rattacher chaque fait sens/4 ou inclusion employé par une preuve aux termes de k.pl (lexicalisation_k, alignement, inclusion_k) : cette "
                "correspondance est celle du chargeur de K du moteur, qui n'est pas refaite ici (règle : aucun noyau refait dans l'outil de mesure) ;",
                "sur les données du 19/12, seules E0 -> E1 (+155 fr, +72 en : noms propres et individus) et E5 -> E6 (+379 fr sur trois textes) ajoutent des couples ; "
                "aucun ajouté juste n'est tiré en E5 -> E6."],
            'lecture_provisoire': "à défaut, la nature de l'appui des ajoutés (ventilations, 'T:...:ajoutés') indique si leurs preuves emploient un nom propre (catégorie 1)"}


def limites(D):
    return ["La ressource nommée (DBnary, WOLF, OMW) et son rang ne figurent pas dans codage_preuves.jsonl compact : la catégorie 3 se lit sur la présence d'un fait sens/4 "
            "hypothétique (sk) ; le rang n'est pas lu (il existe pour E7 seulement, dans E7_pref/filtre_a_pref.jsonl, et n'est pas employé ici).",
            "Nature de l'appui, catégorie 1 : x compte tous les appuis non lexicaux (noms propres, rôles) ; la note « designation » n'existe qu'à partir de E1 : en E0 la "
            "catégorie 1 ne lit que les preuves sans appui lexical (62 couples de E0 sont lus en catégorie lexicale).",
            "Le second passage à 3 600 s n'existe pas pour les données du 19/12 : l'effet du délai n'est pas isolé ; C exclut les textes interrompus.",
            "La correction effective de K n'est pas calculée (voir correction_effective_de_K).",
            "Le tirage du 19/12 n'est pas stratifié par nature d'appui (§ 6) : la taille de l'échantillon des écartés est calculée pour un tirage simple.",
            "Genre : P-comp n'a qu'un genre (description) ; aucune ventilation par genre n'est produite.",
            "Les couples de A-pref à null (sans appui lexical ou texte non conclu dans le rejeu) sont comptés non retenus (I-2) ; seule A-lex a une lecture avec vacuités.",
            "Les intervalles de la transition (retirés, gardés, ajoutés) utilisent des atomes séparés ; ils peuvent différer légèrement de ceux du tableau des états.",
            "Les intervalles `intervalle_principal` des grandeurs dérivées des transitions (P_S, P_S', P_abst, P_ajout, ΔP, parts de Shapley, variation des justes par texte) restent des quantiles de "
            "tirages Beta joints : non validés. Leur `intervalle_garanti` est une borne conservatrice par arithmétique d'intervalles sur les intervalles garantis de quatre domaines au plus (alpha/k chacun, k = domaines distincts), "
            "valide par construction mais très large (elle ignore la corrélation entre domaines) ; la simulation de couverture ne porte que sur la précision des états, pas sur ces combinaisons.",
            "Intervalle garanti (Clopper-Pearson simultané, Bonferroni) : la garantie suppose que, dans chaque cellule de pondération, les couples tirés du domaine forment un tirage simple sans remise "
            "des couples du domaine (le tirage du 19/12 est en deux phases et comporte un réemploi ; il est approché par ses cellules de pondération, comme pour Korn-Graubard) ; elle est de nature "
            "plan de sondage : l'effet de grappe par texte n'y intervient pas (la population est finie et fixée). H compte les strates où le domaine a un couple dans la population ; celles où rien "
            "n'est tiré ont les bornes [0 ; 1] (champs strates_sans_couple_tire et part_du_volume_sans_couple_tire). La spécification d'orchestration (somme W_h L_h, somme W_h U_h) est muette sur les "
            "indécidables : l'intervalle publié ajoute un intervalle de Clopper-Pearson sur la part de couples jugés par strate (2H intervalles simultanés au lieu de H) et prend l'extremum sur la boîte des "
            "poids, pour que la garantie porte sur J/(J+F) ; la forme littérale est publiée à côté (`precision_litterale`). Il est très large : c'est le résultat.",
            "Korn-Graubard : la variance de Horvitz-Thompson traite chaque cellule de pondération comme une strate à tirage aléatoire simple sans remise de couples (le tirage en deux "
            "phases du 19/12 est approché par ses cellules de pondération) ; l'effet de grappe par texte n'y figure pas (le bootstrap par texte le mesure, mais il est dégénéré là où "
            "une strate n'a aucun juste). La validation par simulation porte sur des populations sans texte.",
            "Korn-Graubard : n = nombre de couples jugés tirés du domaine, H = nombre de strates où le domaine a au moins un couple jugé, df = n - H ; un df inférieur à 1 est ramené à 1 "
            "(champ df_plancher_applique) ; n_eff = n (effet de plan 1) quand p estimé est nul, égal à 1 ou de variance estimée nulle (champs n_eff_par_defaut et "
            "raison_n_eff_par_defaut) : dans ce cas l'intervalle ignore le poids des strates non observées. Pour « justes par texte », n compte tous les couples tirés du domaine (les indécidables sont des non-justes de l'indicatrice).",
            "Estimation de Horvitz-Thompson des justes d'un sous-domaine supérieure à son volume exact : valeur normale (non tronquée, avec une note dans `estimation`) ; Korn-Graubard et Wilson de "
            "« justes par texte » sont alors déclarés non définis (`justes_par_texte_defini` faux) ; l'intervalle garanti reste calculé.",
            "Strate de tirage recensée (n_h = N_h, y compris N_h = 1) : variance nulle, intervalle exact ; seule une strate échantillonnée (n_h < N_h) à moins de deux couples tirés arrête le calcul.",
            "Couples jugés (seuil de 20 du § 9) = justes + fausses tirés ; les indécidables sont comptés à part (`couples_indecidables`). "
            "Ensemble commun C : états E0 à E7 seulement ; les lectures filtrées de E7 se lisent sur C ∩ textes complets du rejeu E7_pref (voir `ensemble_commun`)."]


# ------------------------------------------------------------------ § 9
def ventilations(D, mot, plan):
    out = {}
    for l in (0, 1):
        lg = LANGUES[l]
        bases = []
        for k in (0, 7):
            bases.append((NOMS_ETATS[k], plan.etat('C', k, l), k))
        for f in ('A-c', 'A-pref', 'A-lex', 'A-lex_vacuites'):
            if lg == 'en' and f in FILTRES_FR_SEUL:
                continue
            bases.append((f, plan.filtre('C', f, l), 7))
        for k in range(7):
            tr = plan.transition(k, l)
            for g in ('ajoutes', 'retires'):
                if tr[g].volume:
                    bases.append(('T:%s->%s:%s' % (NOMS_ETATS[k], NOMS_ETATS[k + 1], 'ajoutés' if g == 'ajoutes' else 'retirés'), tr[g], tr[g].etat_lecture))
        out[lg] = {}
        for nom, dom, k in bases:
            nat = D.nat[:, k]
            fam = D.famille
            cellules = {}

            def cell(cle, masque):
                m = dom.masque & masque
                v = int(m.sum())
                if v == 0:
                    return
                sous = Domaine('vent|%s|%s|%s' % (lg, nom, cle), l, m, dom.n_textes, k)
                r, h, _ = mot.evaluer(sous)
                nj = r['echantillon']['juste'] + r['echantillon']['fausse']          # § 9 : couples jugés = J + F ; les indécidables sont comptés à part
                r['couples_juges'] = nj
                r['couples_indecidables'] = r['echantillon']['indecidable']
                r['effectif_insuffisant'] = nj < SEUIL_CELLULE
                r['commentaire_comparatif_autorise'] = nj >= SEUIL_CELLULE
                cellules[cle] = {c: r[c] for c in ('volume_couples', 'echantillon', 'estimation', 'intervalle_principal', 'intervalle_clopper_pearson_bonferroni', 'intervalle_korn_graubard', 'intervalle_wilson_n_eff', 'intervalle_beta_non_valide', 'couples_juges', 'couples_indecidables', 'effectif_insuffisant',
                                                   'commentaire_comparatif_autorise')}
            for fi, fn in enumerate(FAMILLES):
                cell('famille=%s' % fn, fam == fi)
            for ni, nn in NATURES.items():
                cell('nature=%s_%s' % (ni, nn), nat == ni)
            cell('nature=0_sans_preuve_lue', (nat == 0))
            # § 9 : « et les deux premiers caractères quand l'effectif le permet » : une famille à deux caractères est publiée si au moins 20 couples y sont jugés (J + F)
            sel_dom = dom.masque[D.e_pop] & (D.e_y != 2)
            for fi2, fn2 in enumerate(D.familles2):
                if int((sel_dom & (D.famille2[D.e_pop] == fi2)).sum()) >= SEUIL_CELLULE:
                    cell('famille2=%s' % fn2, D.famille2 == fi2)
            for fi, fn in enumerate(FAMILLES):
                for ni, nn in NATURES.items():
                    cell('famille=%s|nature=%s_%s' % (fn, ni, nn), (fam == fi) & (nat == ni))
            out[lg][nom] = {'etat_de_lecture_des_preuves': NOMS_ETATS[k], 'volume': dom.volume, 'cellules': cellules}
    return {'ordre_des_natures': {str(k): v for k, v in NATURES.items()},
            'regle_de_lecture': "voir l'en-tête de scripts/mesurer_v2.py : plus petite catégorie des preuves, la catégorie 2 (s1_b2 de l'état de lecture) passant derrière 1 et devant 3 à 5",
            'genre': "sans objet : P-comp n'a qu'un genre (description)", 'seuil_cellule_couples_juges': SEUIL_CELLULE, 'domaines': out}


# ------------------------------------------------------------------ comparaison au v1 et note M-1
def comparaison_v1(camp, par_perim):
    chemin = camp / 'mesures' / 'mesures.json'
    v1 = lire_json(chemin)
    out = {'source_v1': str(chemin), 'perimetre_v2_compare': 'comparable_1412', 'lignes': {}}

    def v1get(lg, per, sect, nom):
        b = v1['par_langue'][lg][per]
        if sect == 'etat':
            return b['etats'][nom]['tous']
        return b['filtres_de_E7'][nom]
    paires = []
    for lg, per in (('fr', 'comparable'), ('en', 'complet')):
        for e in ('E0', 'E7'):
            paires.append((lg, per, 'etat', e, e, 'etats'))
        for f1, f2 in (('A-c', 'A-c'), ('A-pref-rang', 'A-pref'), ('A-pref-historique', 'A-pref_historique'), ('A-lex', 'A-lex'), ('A-cert', 'A-cert'), ('A-renf', 'A-renf')):
            if lg == 'en' and f1 == 'A-lex':
                continue
            paires.append((lg, per, 'filtre', f1, f2, 'filtres_de_E7'))
    for lg, per, sect, n1, n2, bloc in paires:
        try:
            a = v1get(lg, per, sect, n1)
        except KeyError:
            continue
        b = par_perim['comparable_1412'][lg][bloc][n2]
        out['lignes']['%s|%s' % (lg, n1)] = {
            'v1': {'precision': a['precision'], 'ic_bootstrap': a['precision_bootstrap']['ic95'], 'justes_par_texte_v1_precision_x_volume': a['justes_par_texte'],
                   'justes_estimes_HT': a['justes_estimes'], 'volume_couples': a['volume_couples'], 'textes': a['textes_codes']},
            'v2': {'precision': b['estimation']['precision'], 'ic_korn_graubard': b['intervalle_korn_graubard']['precision'], 'ic_beta_non_valide': b['intervalle_beta_non_valide']['precision'], 'ic_bootstrap': b['intervalle_secondaire_bootstrap']['precision'],
                   'bootstrap_degenere': b['intervalle_secondaire_bootstrap']['degenere'], 'justes_par_texte': b['estimation']['justes_par_texte'],
                   'justes_estimes_HT': b['estimation']['justes'], 'volume_couples': b['volume_couples'], 'textes': b['textes']}}
    return out


def note_m1(par_perim):
    b = par_perim['comparable_1412']['fr']['etats']['E0']
    return {'constat_v1': "M-1 : le v1 publiait justes_estimes (somme de Horvitz-Thompson) et justes_par_texte = précision x volume exact / textes ; les deux différaient d'environ 3 %",
            'cause': "la somme des poids d'inclusion du domaine (volume estimé N^_HT) n'est pas le volume exact V (tirage d'un échantillon, couples tirés hors périmètre rejetés, M-2) : "
                     "précision x V = J^ x (V / N^_HT) et non J^ ; l'écart est le rapport V / N^_HT",
            'illustration_fr_E0_comparable': {'volume_exact_V': b['volume_couples'], 'volume_estime_HT': b['estimation']['volume_estime_HT'],
                                                'ecart_relatif_volume': b['estimation']['ecart_volume_estime_vs_exact'],
                                                'justes_par_texte_v2': b['estimation']['justes_par_texte'],
                                                'justes_par_texte_si_precision_x_volume': (b['estimation']['precision'] * b['volume_couples'] / b['textes']) if b['estimation']['precision'] is not None else None},
            'decision': "une seule définition est gardée : J^ (Horvitz-Thompson) / textes ; précision x volume est supprimée du rapport (§ 8, contrôle 2). "
                        "Conséquence : un sous-ensemble a toujours moins de justes estimés que son ensemble (le v1 pouvait dire le contraire : A-c fr 3,6 contre 3,4 par texte)."}


# ------------------------------------------------------------------ § 8 : contrôles
def controle_1(D, plan):
    """§ 8, 1 : somme des N_h = taille de la population union ; pour chaque état, le nombre de couples de la population = celui de couples.jsonl, texte par texte."""
    msgs = []
    cells = collections.Counter(D.cellule_recon)
    somme = sum(cells.values())
    union = int(D.pres.any(axis=1).sum())
    sN = int(D.cell_N.sum())
    if len(cells) != len(D.noms_cellules) or set(cells) != set(D.noms_cellules):
        msgs.append('cellules de la population %d != cellules tirées %d' % (len(cells), len(D.noms_cellules)))
    if somme != D.N or union != D.N or sN != D.N:
        msgs.append('somme des N_h reconstruits %d, union des couples.jsonl %d, somme des N_cellule de la clé %d, population %d' % (somme, union, sN, D.N))
    if D.hors_pop:
        msgs.append('%d couples de couples.jsonl absents de la population (ex. %s)' % (len(D.hors_pop), D.hors_pop[0]))
    for i, nom in enumerate(NOMS_ETATS):
        pop_ct = collections.Counter()
        for j in np.nonzero(D.sig[:, i])[0]:
            k = D.cles[j]
            pop_ct[(k[0], k[2], k[1])] += 1
        if pop_ct != D.comptes_textes_etat[i]:
            diff = [(t, pop_ct.get(t, 0), D.comptes_textes_etat[i].get(t, 0)) for t in set(pop_ct) | set(D.comptes_textes_etat[i])
                    if pop_ct.get(t, 0) != D.comptes_textes_etat[i].get(t, 0)]
            msgs.append('%s : %d textes aux comptes différents entre population et couples.jsonl (ex. %s)' % (nom, len(diff), diff[:2]))
        if not np.array_equal(D.sig[:, i], D.pres[:, i]):
            msgs.append('%s : signature de la population != présences de couples.jsonl' % nom)
    return {'ok': not msgs, 'message': ' ; '.join(msgs) if msgs else None, 'union': union, 'somme_N_h': sN, 'cellules': len(cells),
            'couples_par_etat': {nom: int(D.pres[:, i].sum()) for i, nom in enumerate(NOMS_ETATS)}}


def controle_2(D, mot, registre):
    """§ 8, 2 : un seul estimateur des justes : somme des estimations par texte = estimation d'ensemble (arrondi flottant), pour tous les domaines mesurés."""
    pire = 0.0
    nom_pire = None
    msgs = []
    for nom, r in registre.items():
        dom = r['dom']
        sel = dom.masque[D.e_pop]
        par_texte = collections.defaultdict(float)
        for e in np.nonzero(sel & (D.e_y == 0))[0]:
            par_texte[int(D.e_texte[e])] += D.e_w[e]
        total_textes = float(sum(par_texte.values()))
        ens = r['h']['Jhat']
        ecart = abs(total_textes - ens)
        if ecart > pire:
            pire, nom_pire = ecart, nom
        if ecart > 1e-9 * max(1.0, abs(ens)):
            msgs.append('%s : somme par texte %.12g != estimation %.12g' % (nom, total_textes, ens))
        # justes par texte publié = ensemble / textes : même définition
        if dom.n_textes and r['h']['Jhat'] / dom.n_textes != ens / dom.n_textes:
            msgs.append('%s : justes par texte incohérent' % nom)
    return {'ok': not msgs, 'message': ' ; '.join(msgs[:5]) if msgs else None, 'domaines_controles': len(registre), 'ecart_max_absolu': pire, 'domaine_ecart_max': nom_pire}


def controle_3(trans):
    """§ 8, 3 : identité comptable du § 7 sur chaque transition (J, N sur les estimations, volumes exacts) et somme exacte des parts de Shapley = delta P."""
    msgs = []
    n = 0
    pire = 0.0
    for lg in trans:
        for nom, t in trans[lg].items():
            n += 1
            ic = t['identite_comptable']
            for c in ('ecart_J', 'ecart_N'):
                pire = max(pire, abs(ic[c]))
                if abs(ic[c]) > 1e-9 * max(1.0, abs(ic['N_S'])):
                    msgs.append('%s %s : %s = %g' % (lg, nom, c, ic[c]))
            if ic['ecart_volume_exact'] != 0:
                msgs.append('%s %s : volumes exacts' % (lg, nom))
            if abs(ic['J_Sprime'] - (ic['J_S'] - ic['J_retires'] + ic['J_ajoutes'])) > 1e-9 * max(1.0, abs(ic['J_S'])):
                msgs.append('%s %s : J(S\') != J(S) - J_ret + J_ajo' % (lg, nom))
            if abs(ic['N_Sprime'] - (ic['N_S'] - ic['N_retires'] + ic['N_ajoutes'])) > 1e-9 * max(1.0, abs(ic['N_S'])):
                msgs.append('%s %s : N(S\') != N(S) - N_ret + N_ajo' % (lg, nom))
            s = t['somme_des_parts_moins_delta_P']
            if s is not None:
                pire = max(pire, abs(s))
                if abs(s) > 1e-12:
                    msgs.append('%s %s : somme des parts de Shapley - delta P = %g' % (lg, nom, s))
    return {'ok': not msgs, 'message': ' ; '.join(msgs[:5]) if msgs else None, 'transitions_controlees': n, 'ecart_max_absolu': pire}


def controle_4(registre):
    """§ 8, 4 : moyenne des répliques bootstrap à moins d'une demi-largeur d'intervalle de l'estimation ponctuelle (domaines à précision définie)."""
    msgs = []
    n = 0
    pire = 0.0
    nom_pire = None
    for nom, r in registre.items():
        P = r['h']['P']
        if P is None:
            continue
        Jr, Fr = r['Jr'], r['Fr']
        N = Jr + Fr
        ok = N > 0
        if not ok.any():
            continue
        Pb = Jr[ok] / N[ok]
        q = np.percentile(Pb, [2.5, 97.5])
        demi = (q[1] - q[0]) / 2
        ecart = abs(float(Pb.mean()) - P)
        n += 1
        if demi > 0 and ecart / demi > pire:
            pire, nom_pire = ecart / demi, nom
        if ecart > demi + 1e-12:
            msgs.append('%s : |moyenne répliques - estimation| = %.3g > demi-largeur %.3g' % (nom, ecart, demi))
    return {'ok': not msgs, 'message': ' ; '.join(msgs[:6]) if msgs else None, 'domaines_controles': n, 'pire_rapport_ecart_sur_demi_largeur': pire, 'domaine': nom_pire,
            'nb_echecs': len(msgs)}


def controle_5(D):
    """§ 8, 5 : chaque couple tiré appartient à sa strate dans la population reconstruite ; chaque jugement porte sur un couple tiré."""
    msgs = []
    if D.ref_hors_cle:
        msgs.append("%d jugements portent sur un identifiant absent de la clé de tirage (ex. %s)" % (len(D.ref_hors_cle), D.ref_hors_cle[:3]))
    cells = collections.Counter(D.cellule_recon)
    manq = 0
    for e, el in enumerate(D.elements):
        j = D.e_pop[e]
        if j < 0:
            msgs.append('couple tiré hors de la population : %s' % el['id'])
            continue
        if D.cellule_recon[j] != el['cellule']:
            manq += 1
            if manq <= 3:
                msgs.append('couple %s : cellule tirée %s != cellule reconstruite %s' % (el['id'], el['cellule'], D.cellule_recon[j]))
        if int(el['N_cellule']) != cells[el['cellule']]:
            msgs.append('couple %s : N_cellule %s != effectif reconstruit %s' % (el['id'], el['N_cellule'], cells[el['cellule']]))
        if abs(el['poids'] - el['N_cellule'] / el['n_cellule']) > 1e-9:
            msgs.append('couple %s : poids != N/n' % el['id'])
    ids = [el['id'] for el in D.elements]
    if len(set(ids)) != len(ids):
        msgs.append('identifiants de couples tirés en double')
    keys = [(el['langue'], el['fiche'], el['type_de_texte'], el['notation']) for el in D.elements]
    if len(set(keys)) != len(keys):
        msgs.append('couple tiré deux fois')
    for c, nom in enumerate(D.noms_cellules):
        if int((D.e_cell == c).sum()) != next(el['n_cellule'] for el in D.elements if el['cellule'] == nom):
            msgs.append('cellule %s : n_cellule != nombre de couples tirés' % nom)
    return {'ok': not msgs, 'message': ' ; '.join(msgs[:6]) if msgs else None, 'couples_controles': len(D.elements), 'cellules': len(D.noms_cellules),
            'couples_hors_de_leur_strate': manq}


def normaliser_couples(chemin):
    """§ 11 : couples normalisés (notation, statut, nombre d'hypothèses), triés par texte puis notation ; octets d'une sérialisation canonique."""
    lignes = []
    for r in lire_jsonl(chemin):
        lignes.append((r['langue'], r['type_de_texte'], r['fiche'], r['notation'], r['statut'], r['nombre_hypotheses']))
    lignes.sort()
    return ('\n'.join(json.dumps(l, ensure_ascii=False, separators=(',', ':')) for l in lignes) + '\n').encode('utf-8')


def controle_6(etats_dir, ablations):
    """§ 8, 6 : les comptes d'une ablation qui ne touche pas l'entrée (E8, E9 sur P-comp) sont égaux à ceux de l'état de référence, et les couples aussi, octet
    pour octet après normalisation. Les ablations sont fournies par --ablation NOM=REP_ABLATION:REP_REFERENCE (répertoires d'états contenant couples.jsonl)."""
    if not ablations:
        return {'ok': True, 'statut': 'non_applicable',
                'message': "aucune ablation fournie : les données du 19/12 n'ont ni E8 ni E9 (le contrôle s'applique aux états de la campagne suivante)"}
    msgs = []
    det = {}
    for spec in ablations:
        try:
            nom, rest = spec.split('=', 1)
            abl, ref = rest.split(':', 1)
        except ValueError:
            return {'ok': False, 'statut': 'erreur_de_syntaxe', 'message': "--ablation attend NOM=REP_ABLATION:REP_REFERENCE, reçu %r" % spec}
        pa, pr = pathlib.Path(abl), pathlib.Path(ref)
        for p in (pa / 'couples.jsonl', pr / 'couples.jsonl'):
            if not p.exists():
                return {'ok': False, 'statut': 'donnee_manquante', 'message': 'fichier absent : %s' % p}
        ba, br = normaliser_couples(pa / 'couples.jsonl'), normaliser_couples(pr / 'couples.jsonl')
        egal = ba == br
        det[nom] = {'couples_ablation': ba.count(b'\n'), 'couples_reference': br.count(b'\n'), 'octets_egaux': egal,
                    'sha256_normalise': hashlib.sha256(ba).hexdigest()}
        if not egal:
            msgs.append('%s : couples normalisés différents de la référence (%d contre %d couples)' % (nom, ba.count(b'\n'), br.count(b'\n')))
    return {'ok': not msgs, 'statut': 'verifie', 'message': ' ; '.join(msgs) if msgs else None, 'ablations': det}


def main(argv=None):
    ap = argparse.ArgumentParser(description="Mesure v2 du codage libre (PROTOCOLE_C5_SUIVANTE_RAPPEL.md §§ 4 à 9)")
    ap.add_argument('--campagne', default='/home/user/donnees/campagnes_1912/c5_ablations', help="dossier de la campagne du 19/12 (lecture seule)")
    ap.add_argument('--sortie', required=True, help="dossier de sortie : resultats_v2.json")
    ap.add_argument('--tirages-beta', type=int, default=TIRAGES_BETA)
    ap.add_argument('--tirages-bootstrap', type=int, default=TIRAGES_BOOT)
    ap.add_argument('--graine', type=int, default=GRAINE)
    ap.add_argument('--couverture', default=None, help="couverture.json de simuler_couverture.py (défaut : SORTIE/couverture.json) ; sa validation est recopiée dans la sortie")
    ap.add_argument('--methode-principale', default='auto', choices=('auto', 'aucune') + METHODES_PRECISION,
                    help="méthode de l'intervalle principal : auto = celle que retient couverture.json (aucune si la validation n'en retient pas) ; ou forcer un nom")
    ap.add_argument('--ablation', action='append', default=[], help="contrôle 6 : NOM=REP_ABLATION:REP_REFERENCE (répétable)")
    a = ap.parse_args(argv)
    return principal(a)


if __name__ == '__main__':
    sys.exit(main())
