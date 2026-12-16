# Attribution des constructions bloquantes à chaque ligne (notation x langue) non compilee.
# Entrées : tsv/apres.tsv (index), tsv/lib.tsv (libellés lus), textes Iconclass (CC0). Sortie : une structure par ligne.
import sys, re, collections
sys.path.insert(0, '.')
from lib_idx import *

# ---------- constructions (code -> nom) ----------
CONSTR = collections.OrderedDict([
 # structure de la notation
 ('S1','Section à lettres doublées (AA, FF, HH…)'),
 ('S2','Gabarit à remplir « (...) »'),
 ('S3','Notion abstraite (famille 5, type concept)'),
 ('S4','Rubrique d\'en-tête (notation de 1-2 caractères)'),
 ('S5','Attribut (« attributes of X: … »)'),
 ('S6','Subdivision d\'une notation à nom (différence non lue)'),
 ('S7','Nom de gabarit sans traduction (fr)'),
 ('S8','Genre du gabarit sans lien dans K'),
 # aspects
 ('A1a','Aspect « - » : événement ou état de la vie (naissance, mort, pénitence…)'),
 ('A1b','Aspect « - » : rôle ou fonction (fondateur, patron…)'),
 ('A1c','Aspect « - » : portrait, groupe, suite'),
 ('A1d','Aspect « - » : thème ou période (attributs, jeunesse, relations…)'),
 ('A1x','Aspect « - » : non classé'),
 ('A2','Queue « ~ » (contexte ou thème)'),
 ('A3','Personne héritée non liée'),
 # constructions linguistiques
 ('L1','Coordination de termes de classe (union non résolue, paire, ellipse)'),
 ('L1b','Coordination dans une scène (participants, événements)'),
 ('L2','Possession, parenté (possessif)'),
 ('L3','Nombres, quantité, pluralité, groupe'),
 ('L4','Négation propositionnelle'),
 ('L5','Exclusion, classe résiduelle (« other », « not in… »)'),
 ('L6','Métalangage « specific/spécifique »'),
 ('L7','Modalité : antériorité, non affirmé, traditionnel, ancien'),
 ('L8','Modalité : possible (métalinguistique : « may be attached »)'),
 ('L9','Modalité facultative (« sometimes », « usually », « with or without »)'),
 ('P1','Parenthèse : renvoi (livre, source, numéro)'),
 ('P2','Parenthèse : complément prépositionnel ou relation'),
 ('P3','Parenthèse : précision lexicale, domaine, glose'),
 ('P4','Parenthèse : modalité facultative (usually, souvent…)'),
 ('P5','Parenthèse : « ~ » entre parenthèses'),
 ('L10','Contexte avant « : » (contexte coupé)'),
 ('L11','Rôles : événement sans participant lu'),
 ('R1','Lecture : composé nominal ou modification nominale non reliée'),
 ('R2','Lecture : complément prépositionnel non rattaché'),
 ('R3','Lecture : relative, participiale, subordonnée'),
 ('R4','Lecture : apposition, prédicat-arguments non reliés, autre'),
 ('R5','Lecture : récit multi-événements (≥ 2 événements)'),
 ('R6','Lecture : nom propre composé (titre, particule, nom à plusieurs mots)'),
 ('W1h','Mot non couvert : composé à trait d\'union'),
 ('W1a','Mot non couvert : adjectif'),
 ('W1o','Mot non couvert : nom ou verbe (hors composé)'),
 ('W2','Mot non couvert : nom propre, étiquette douteuse (X, INTJ, SYM)'),
 ('W3','Mot non couvert : adverbe'),
 ('W4','Mot non couvert : autre'),
 ('L12','Gérondif ou participe réécrit'),
 ('L13','Sujet du genre (« portraits of X »)'),
 ('L14','Référence textuelle (livre + numéros)'),
 ('X1','Lecture en échec ou requête mal formée'),
 ('V1','Voisinage : divergence des langues'),
 ('V2','Voisinage : collision de sœurs'),
])
VOISINAGE = {'V1','V2'}
IGNORES = {'lemme_corrige','gerondif_non_reecrit'}   # notes qui ne rendent pas partielle

def hors_paren(s):
    out=[];d=0
    for ch in s:
        if ch=='(': d+=1
        elif ch==')': d=max(0,d-1)
        elif d==0: out.append(ch)
    return ''.join(out)

LIVRES = r"genesis|genèse|exodus|exode|leviticus|lévitique|numbers|nombres|deuteronomy|deutéronome|joshua|josué|judges|juges|ruth|samuel|kings|rois|chronicles|chroniques|ezra|esdras|nehemiah|néhémie|tobit|tobie|judith|esther|job|psalm|ps\.|psaumes|proverbs|proverbes|ecclesiastes|ecclésiaste|isaiah|isaïe|jeremiah|jérémie|ezekiel|ézéchiel|daniel|hosea|osée|joel|joël|amos|jonah|jonas|micah|michée|matthew|matthieu|mark|marc|luke|luc|john|jean|acts|actes|romans|romains|corinthians|corinthiens|revelation|apocalypse|apoc\.|gen\.|ex\.|lev\.|num\.|deut\.|jos\.|jdg|sam\.|kgs|mt|mk|lk|jn|philostrat|philostrate|iliad|iliade|odyssey|odyssée|ovid|ovide|homer|homère|virgil|virgile|aeneid|énéide|metamorphos|métamorphoses|ripa|shakespeare|dante|ariosto|tasso|apuleius|apulée|herodotus|hérodote|plutarch|plutarque|livy|tite-live|pliny|pline|dutch|néerlandais"
PREP = r"in|of|with|on|as|by|at|from|to|into|after|before|against|between|for|without|en|de|d'|du|des|à|au|aux|dans|avec|sur|comme|par|pour|avant|après|contre|entre|sans|sous|vers|chez"
FACULT = r"sometimes|usually|possibly|perhaps|generally|often|occasionally|may|can|probably|normally|typically|mostly|rarely|always|or without|with or without|éventuellement|parfois|généralement|souvent|habituellement|peut|peuvent|normalement|toujours|rarement|ou sans|avec ou sans|il arrive|usual"

def parse_texte_paren(r):
    # extrait le texte d'une raison parenthese_non_lue("...")
    m=re.match(r'parenthese_non_lue\((.*)\)$', r, re.S)
    return m.group(1).strip('"') if m else ''

def classer_paren(txt):
    t=txt.strip().lower()
    if t.startswith('~'): return 'P5'
    if re.match(r'^\s*(\d+|[ivx]+)\s*$', t): return 'P1'
    if re.match(r'^(%s)\b'%LIVRES, t) or re.search(r'\b\d+[:,.]\d+', t) or re.search(r'\b\d+\s*[-–]\s*\d+', t): return 'P1'
    if re.match(r'^(%s)\b'%FACULT, t) or re.search(r'\b(%s)\b'%FACULT, t): return 'P4'
    if re.match(r'^(%s)\b'%PREP, t): return 'P2'
    return 'P3'

def hl(a):  # liste de mots d'une phrase -> index par id
    return {w['id']:w for w in a}

def chemin(ws, a, b):
    """chemin dans l'arbre de dépendances entre les mots a et b : liste des relations (rel du mot enfant) le long du chemin."""
    d=hl(ws)
    def anc(x):
        out=[x]
        seen=set()
        while x in d and d[x]['head']!=0 and x not in seen:
            seen.add(x); x=d[x]['head']; out.append(x)
        return out
    if a not in d or b not in d: return None
    A=anc(a); B=anc(b)
    sb=set(B)
    lca=None
    for x in A:
        if x in sb: lca=x;break
    if lca is None: return None
    rels=[]; pas=[]
    for x in A:
        if x==lca: break
        rels.append(d[x]['rel']); pas.append(x)
    for x in B:
        if x==lca: break
        rels.append(d[x]['rel']); pas.append(x)
    return rels, pas, lca

def _ajuste(part, base):
    """les variables (e_S_M, v_S_M) existent-elles, avec une catégorie plausible, dans les phrases de cette partie ?"""
    sents=part['s']
    for v in base:
        m=re.match(r'^([ev])_(\d+)_(\d+)$', v)
        if not m: return False
        k,si,wi=m.group(1),int(m.group(2)),int(m.group(3))
        if si>len(sents): return False
        w=[x for x in sents[si-1] if x['id']==wi]
        if not w: return False
        pos=w[0]['pos']
        if k=='e' and pos not in ('NOUN','PROPN','PRON','NUM','ADJ','X','SYM','INTJ','DET','ADV'): return False
        if k=='v' and pos not in ('VERB','AUX','NOUN','ADJ','PROPN','X'): return False
    return True

def _classes_chemin(part, base, nevt_total=None):
    sents=part['s']
    mots=[]
    for v in base:
        m=re.match(r'^[ev]_(\d+)_(\d+)$', v)
        mots.append((int(m.group(1)), int(m.group(2))) if m else None)
    nverb=sum(1 for s in sents for w in s if w['pos']=='VERB')
    naux=sum(1 for s in sents for w in s if w['pos'] in('VERB','AUX'))
    recit=(nverb>=2 or naux>=3)
    nevt=sum(1 for v in base if v.startswith('v_'))
    cls=set(); mm=[x for x in mots if x]
    for i in range(len(mm)-1):
        (s1,w1),(s2,w2)=mm[i],mm[i+1]
        if s1!=s2 or s1>len(sents): cls.add('R4'); continue
        ws=sents[s1-1]; c=chemin(ws,w1,w2)
        if c is None: cls.add('R4'); continue
        rels,pas,lca=c
        rs=set(r.split(':')[0] for r in rels); dd=hl(ws)
        if 'conj' in rs or 'cc' in rs: cls.add('L1b')
        elif 'acl' in rs or 'advcl' in rs or 'ccomp' in rs or 'csubj' in rs or 'xcomp' in rs or 'parataxis' in rs: cls.add('R3')
        elif 'appos' in rs: cls.add('R4')
        elif 'nmod' in rs and any(r=='nmod:poss' for r in rels): cls.add('L2')
        elif all(dd[x]['pos']=='PROPN' for x in pas+[lca] if x in dd) and ('compound' in rs or 'flat' in rs): cls.add('R6')
        elif 'amod' in rs and any(dd[x]['pos']=='VERB' for x in pas if x in dd): cls.add('R3')
        elif 'compound' in rs or 'flat' in rs or 'amod' in rs or 'fixed' in rs or 'nummod' in rs: cls.add('R1')
        elif 'nmod' in rs or 'obl' in rs or 'case' in rs: cls.add('R2')
        else: cls.add('R4')
    if not mm or len(mm)<2: cls.add('R4')
    if recit and (cls & {'R3','R4','R2'} or nevt>=2): cls.add('R5')
    return cls

def classer_non_lie(raison, parts, lang, ty):
    """raison = 'non_lie([v(e_1_3),v(e_1_1)])' ; retourne (classes, origine) ; origine : principal | aspect | ambigu"""
    vs=re.findall(r'v\(([a-z0-9_]+)\)', raison)
    if not vs: return {'R4'}, 'principal'
    main=[p for p in parts if p['i']==1]
    asp=[p for p in parts if p['i']>=2 and p['g']=='gabarit']
    if ty in ('individu','recit') and asp:
        return {'ASPECT'}, 'aspect'
    if not asp:
        if not main: return {'R4'}, 'principal'
        return _classes_chemin(main[0], vs), 'principal'
    fm=main and _ajuste(main[0], vs)
    fa=any(_ajuste(p, vs) for p in asp)
    if fm and not fa: return _classes_chemin(main[0], vs), 'principal'
    if fa and not fm: return {'ASPECT'}, 'aspect'
    if fm and fa: return _classes_chemin(main[0], vs)|{'ASPECT'}, 'ambigu'
    return {'ASPECT'}, 'aspect'

def pos_du_mot(mot, parts):
    m=mot.lower()
    pos=collections.Counter()
    for p in parts:
        for s in p['s']:
            for w in s:
                if w['lem'].lower()==m or w['f'].lower()==m or w['f'].lower().replace('’',"'")==m: pos[w['pos']]+=1
    if not pos: return None
    return pos.most_common(1)[0][0]

def raisons_propres(r):
    out=[]
    for t,f in zip(r['rs'],r['fs']):
        if f in IGNORES: continue
        out.append((t,f))
    return out

ORIG=collections.Counter()
def attribuer(r, parts, label):
    """retourne (ensemble de constructions, détail) pour une ligne non compilee"""
    B=set(); det=collections.defaultdict(list)
    lang=r['l']
    L0=hors_paren(label)
    has_tilde=' ~ ' in L0
    has_dash=' - ' in L0
    for t,f in raisons_propres(r):
        if f=='lettres_doublees': B.add('S1')
        elif f=='gabarit_a_remplir': B.add('S2')
        elif f=='type':
            if 'concept' in t: B.add('S3')
            elif 'rubrique' in t: B.add('S4')
            elif 'attribut' in t: B.add('S5')
            else: B.add('S4')
        elif f=='cle': B.add('S2')
        elif f=='difference_non_lue': B.add('S6')
        elif f=='nom_sans_traduction': B.add('S7')
        elif f=='genre_du_gabarit_incompatible': B.add('S8')
        elif f in ('aspect_non_lie_a_la_personne','aspect_non_lu'):
            if has_dash and not has_tilde: B.add('A1')
            elif has_tilde and not has_dash: B.add('A2')
            elif has_tilde and has_dash: B.update(['A1','A2'])
            else: B.add('A1')
        elif f=='personne_heritee_non_liee': B.add('A3')
        elif f=='coordination_non_resolue': B.add('L1')
        elif f=='possessif_non_lie': B.add('L2')
        elif f in ('pluralite','groupe_lu_comme_union'): B.add('L3')
        elif f=='construction_negative': B.add('L4')
        elif f in ('exclusion_non_representee','residuel_non_represente'): B.add('L5')
        elif f=='metalangage':
            if re.search(r'other|autre',t): B.add('L5')
            elif re.search(r'specific|spécifique',t): B.add('L6')
            else: B.add('L3')   # various/divers
        elif f=='construction_modale':
            if 'possible' in t:
                # facultatif (sometimes…) ou métalinguistique (may be attached)
                if re.search(r'\b(%s)\b'%FACULT, label.lower()) and not re.search(r'attached|apposer|identified|identifiées', label.lower()): B.add('L9')
                else: B.add('L8')
            else: B.add('L7')
        elif f=='parenthese_non_lue': B.add(classer_paren(parse_texte_paren(t)))
        elif f=='contexte_coupe': B.add('L10')
        elif f=='evenement_sans_participant': B.add('L11')
        elif f=='non_lie':
            cs,orig=classer_non_lie(t, parts, lang, r['ty'])
            ORIG[orig]+=1
            for c in cs:
                if c=='ASPECT':
                    if has_dash and not has_tilde: B.add('A1')
                    elif has_tilde and not has_dash: B.add('A2')
                    elif has_tilde and has_dash: B.update(['A1','A2'])
                    else: B.add('A1')
                else: B.add(c)
        elif f=='non_couvert':
            m=re.match(r'non_couvert\((.*)\)$',t,re.S)
            mot=unq(m.group(1)) if m else ''
            p=pos_du_mot(mot,parts)
            if p in ('NOUN','VERB','ADJ'): B.add('W1h' if '-' in mot else ('W1a' if p=='ADJ' else 'W1o'))
            elif p in ('PROPN','X','INTJ','SYM'): B.add('W2')
            elif p=='ADV': B.add('W3')
            elif p=='NUM': B.add('L3')
            else: B.add('W4')
        elif f=='gerondif_reecrit': B.add('L12')
        elif f=='sujet_du_genre_non_representable': B.add('L13')
        elif f=='reference_textuelle': B.add('L14')
        elif f in ('echec','mal_formee','exception'): B.add('X1')
        elif f=='divergence_des_langues': B.add('V1')
        elif f=='collision_de_soeurs': B.add('V2')
        else: B.add('X1')
    return B


def classe_aspect_en(label_en):
    """sous-classe de l'aspect « - » d'après le dernier segment du libellé anglais"""
    L0=hors_paren(label_en)
    parts=L0.split(' - ')
    a=parts[-1].strip().lower() if len(parts)>1 else ''
    if not a: return 'A1x'
    if re.search(r'portrait|represented in a group|offspring|companion|train', a): return 'A1c'
    if re.search(r'as founder|as patron|patron, protector|^founder|^foundress|^patron|patroness', a): return 'A1b'
    if re.search(r'^attributes|most important deeds|legendary|historical addition|post-mortem|posthumous|early life|infancy|upbringing|prime youth|aggressive|non-aggressive|friendly|relationships|activities', a): return 'A1d'
    if re.search(r'birth|death|deathbed|martyrdom|suffering|misfortune|triumph|apotheosis|deification|beatification|canonization|veneration|honour|penitence|vocation|conversion|renouncing|ascetic|baptism|consecration|vows|temptation|vision|mystic marriage|devotion|stigmatization|maltreatment|finding|transportation|miracles|love-affairs|protecting|writing|studying|meditating|ecstasy|journey|exile|confirmation|approval', a): return 'A1a'
    return 'A1x'
