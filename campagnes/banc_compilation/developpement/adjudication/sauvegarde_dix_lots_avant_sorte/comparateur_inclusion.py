"""Le comparateur d'inclusion de l'adjudication : traduction des `q_ref` des fiches vers l'entrée de l'interpréteur de référence
indépendant (`semantique_reference/inclusion.py`, langage de référence nr-1), et verdict d'inclusion mutuelle.

JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5) : Python. Mesure externe : l'arbitre ne doit dépendre d'aucune sortie du
moteur (GUIDE_ADJUDICATION.md, § 1), donc ni `oedipamaas/socle/inclusion.pl` ni rien du moteur Prolog ; le comparateur est l'interpréteur de
référence indépendant, écrit en Python. Ce module n'en est que l'adaptateur (analyse d'un terme Prolog, traduction). Bibliothèque standard
seulement. Il ne construit ni ne manipule de connaissances du moteur.

Règles citées :
  GUIDE_ADJUDICATION.md § 2, point 3 : « Le comparateur d'inclusion en décide quand les deux lectures sont dans le fragment des requêtes. Sinon,
          le relevé marque la paire à juger. »
  GUIDE_ANNOTATION.md § 7.1 : la syntaxe des `q_ref` (F ::= et | ou | Atome | Contrainte) et ses conditions de bonne formation ;
          § 7.2 : la classe `representable_equivalente` (Q dit exactement Φ) ; pour les autres classes, l'inclusion des `q_ref` ne dit rien de Φ.
  NOYAU.md § 3 (cité par le schéma des fiches : « syntaxe de NOYAU.md § 3 ») : `nom(X, [Cle, …])` : X porte l'un de ces noms (une disjonction,
          NOYAU § 8 : « deux cas, jamais une conjonction ») ; la sorte de chaque variable est unique (référent ou événement : premier argument de
          `evenement` et de `role`) ; aucune contrainte (`meme`, `distincts`, `nombre`) ne porte sur une variable d'événement ; aucune
          contrainte `distincts(X, X)`.
  docs/NOTATION_REFERENCE.md § 2 et § 3 : un événement est un atome `type` sur une variable de sorte `processus` ; une entité a la sorte `entite`.
  docs/LANGAGE_REFERENCE.md § 3.11 : le comparateur rend `oui` (un homomorphisme par sélection), `non` (un contre-exemple) ou `indetermine` (sa raison).

La traduction est FIDÈLE : un élément sans équivalent exact rend la requête non traduisible, et la paire reste « à juger », avec la raison.
Les choix de traduction (chacun est vérifié par un test, `tests/test_inclusion.py`) :
  type(X, T)           -> type(?X) : T                      T = « lex:<lemme> » (un lemme n'est pas un concept : docs/LANGAGE_REFERENCE.md § 1.4) ou « oc:… »
  propriete(X, P)      -> propriete(?X) : P                 prédicat distinct de `type`
  relation(X, R, Y)    -> relation(?X, ?Y) : R              (« une relation orientée R de X vers Y »)
  evenement(E, P)      -> type(?E) : « evt:<P> », E de sorte `processus`    (le préfixe « evt: » garde distincts le prédicat `evenement` et le prédicat
                          `type` : sans lui, l'homomorphisme enverrait `evenement(e, run)` sur `type(x, run)`, ce que la grammaire de § 7.1 ne dit pas)
  role(E, R, X)        -> role(?E, ?X) = R
  nom(X, [k])          -> nom(?X) = k ;  nom(X, [k1, …, kn]) -> ou(nom(?X) = k1, …, nom(?X) = kn)
  meme / distincts     -> meme / distinct ;  nombre(X, K) -> nombre(?X) = K
  genre(T)             : NON TRADUISIBLE (un prédicat de l'œuvre, sans variable : le langage de référence n'a pas d'atome sans argument, et
                          RF7 : « une requête n'a que des variables pour arguments »).
Le lexique K est vide : deux lemmes (ou deux clés de nom) différents sont incomparables. Un `oui` (inclusion mutuelle) vaut donc pour tout lexique
(l'inclusion ne fait que croître avec K) ; un `non` vaut relativement à ce K vide (un lexique qui lierait deux lemmes pourrait le renverser), ce que
le relevé dit (champ `portee_du_non`).
"""
import sys, re, json, pathlib, importlib.util, hashlib, subprocess, copy

RACINE_INTERPRETE = pathlib.Path('/home/user/oedipamaas-banc-wt')
ROLES = ('agent', 'patient', 'theme', 'instrument', 'destinataire', 'lieu')            # GUIDE_ANNOTATION § 7.1

MAX_SELECTIONS = 64            # budget déterministe : nombre de sélections (cas d'un `ou`) d'une requête
MAX_ATOMES = 60                # budget déterministe : nombre d'atomes d'une sélection
MAX_VARIABLES = 30             # budget déterministe : nombre de variables d'une requête
SORTES_MIXTES_ADMISES = False     # NOYAU § 3 : la sorte d'une variable est unique (référent ou événement : premier argument de `evenement` et de `role`) ; `propriete(E, P)`,
                                  # `relation(E, R, Y)` et `role(E', R, E)` sur une variable d'événement sont donc refusés. Le guide d'annotation § 7.1 écrit `propriete(X, P)`,
                                  # `relation(X, R, Y)` sans dire la sorte de X : la spécification est ambiguë, l'option est ouverte, non choisie. Défaut : refuser (la paire reste « à juger »).

SORTE_EVENEMENT = 'processus'  # sorte nr-1 d'une variable d'événement (docs/NOTATION_REFERENCE.md § 3) ; le verdict n'en dépend pas (vérifié : tests/test_inclusion.py)

SR = None                      # le paquet semantique_reference (chargé sans le modifier)


def charger_interprete(racine=None):
    """Charge `semantique_reference` depuis le worktree (lecture seule), sans toucher à sys.path ni écrire de bytecode."""
    global SR
    racine = pathlib.Path(racine) if racine else RACINE_INTERPRETE
    sys.dont_write_bytecode = True
    if 'semantique_reference' in sys.modules and getattr(sys.modules['semantique_reference'], '__file__', None) == str(racine / 'semantique_reference' / '__init__.py'):
        pass
    else:
        d = racine / 'semantique_reference'
        spec = importlib.util.spec_from_file_location('semantique_reference', str(d / '__init__.py'), submodule_search_locations=[str(d)])
        mod = importlib.util.module_from_spec(spec)
        sys.modules['semantique_reference'] = mod
        spec.loader.exec_module(mod)
    import semantique_reference.syntaxe as syntaxe
    import semantique_reference.inclusion as inclusion
    import semantique_reference.formation as formation
    import semantique_reference.json_concret as json_concret

    class _SR:
        pass
    SR = _SR()
    SR.syntaxe, SR.inclusion, SR.formation, SR.json_concret = syntaxe, inclusion, formation, json_concret
    SR.racine = racine
    SR.K = syntaxe.Connaissances()                       # K vide
    return SR


def empreintes_interprete(racine=None):
    """Les sha256 des modules de l'interpréteur utilisés, et l'identifiant de commit du worktree (lecture seule)."""
    racine = pathlib.Path(racine) if racine else RACINE_INTERPRETE
    d = racine / 'semantique_reference'
    out = {('semantique_reference/' + p.name): hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted(d.glob('*.py'))}
    try:
        c = subprocess.run(['git', '-C', str(racine), 'rev-parse', 'HEAD'], capture_output=True, text=True, timeout=30)
        commit = c.stdout.strip() if c.returncode == 0 else '(inconnu)'
    except Exception:
        commit = '(inconnu)'
    return out, commit


class NonTraduisible(Exception):
    """La requête n'a pas d'équivalent exact dans le langage de l'interpréteur (ou n'est pas bien formée) : la raison est dite."""

    def __init__(self, code, raison):
        super().__init__(raison)
        self.code, self.raison = code, raison


# ---------------------------------------------------------------------------------------------------------------- l'analyse d'un terme Prolog

class _Analyseur:
    """Un terme Prolog : atome (nu ou entre apostrophes, avec \\' \\\\ et '' ), entier, liste, terme composé."""

    def __init__(self, texte):
        self.t, self.i = texte, 0

    def err(self, msg):
        raise NonTraduisible('syntaxe', 'q_ref illisible (position %d) : %s' % (self.i, msg))

    def blancs(self):
        while self.i < len(self.t) and self.t[self.i].isspace():
            self.i += 1

    def terme(self):
        self.blancs()
        if self.i >= len(self.t):
            self.err('fin inattendue')
        c = self.t[self.i]
        if c == '[':
            self.i += 1
            items = []
            self.blancs()
            if self.i < len(self.t) and self.t[self.i] == ']':
                self.i += 1
                return ('l', items)
            while True:
                items.append(self.terme())
                self.blancs()
                if self.i < len(self.t) and self.t[self.i] == ',':
                    self.i += 1
                    continue
                if self.i < len(self.t) and self.t[self.i] == ']':
                    self.i += 1
                    return ('l', items)
                self.err('« , » ou « ] » attendu')
        if c == "'":
            return ('a', self.quoted())
        if c.isdigit():
            j = self.i
            while j < len(self.t) and self.t[j].isdigit():
                j += 1
            if j < len(self.t) and (self.t[j].isalpha() or self.t[j] in '._'):
                self.err('nombre non entier ou atome mal formé')
            n = int(self.t[self.i:j])
            self.i = j
            return ('n', n)
        if c.isalpha() and c.islower():
            j = self.i
            while j < len(self.t) and (self.t[j].isalnum() or self.t[j] == '_'):
                j += 1
            nom = self.t[self.i:j]
            self.i = j
            if self.i < len(self.t) and self.t[self.i] == '(':
                self.i += 1
                args = [self.terme()]
                while True:
                    self.blancs()
                    if self.i < len(self.t) and self.t[self.i] == ',':
                        self.i += 1
                        args.append(self.terme())
                        continue
                    if self.i < len(self.t) and self.t[self.i] == ')':
                        self.i += 1
                        return ('f', nom, args)
                    self.err('« , » ou « ) » attendu')
            return ('a', nom)
        self.err('caractère inattendu %r' % c)

    def quoted(self):
        assert self.t[self.i] == "'"
        self.i += 1
        out = []
        while self.i < len(self.t):
            c = self.t[self.i]
            if c == '\\':
                if self.i + 1 >= len(self.t):
                    self.err('échappement final')
                out.append(self.t[self.i + 1])
                self.i += 2
            elif c == "'":
                if self.i + 1 < len(self.t) and self.t[self.i + 1] == "'":
                    out.append("'")
                    self.i += 2
                else:
                    self.i += 1
                    return ''.join(out)
            else:
                out.append(c)
                self.i += 1
        self.err('apostrophe non fermée')


def analyser(texte):
    """Le terme Prolog d'un `q_ref`, ou NonTraduisible('syntaxe')."""
    a = _Analyseur(texte)
    t = a.terme()
    a.blancs()
    if a.i != len(a.t):
        a.err('texte après le terme')
    return t


# ---------------------------------------------------------------------------------------------------------------- la forme de la requête (§ 7.1)

def _nom_var(t):
    if t[0] == 'f' and t[1] == 'v' and len(t[2]) == 1 and t[2][0][0] in ('a', 'n'):
        return str(t[2][0][1])
    raise NonTraduisible('variable', 'terme attendu : une variable v(x) ; trouvé : %s' % _txt(t))


def _txt(t):
    if t[0] == 'a':
        return t[1] if re.fullmatch(r'[a-z][A-Za-z0-9_]*', t[1]) else "'%s'" % t[1].replace('\\', '\\\\').replace("'", "\\'")
    if t[0] == 'n':
        return str(t[1])
    if t[0] == 'l':
        return '[' + ', '.join(_txt(x) for x in t[1]) + ']'
    return '%s(%s)' % (t[1], ', '.join(_txt(x) for x in t[2]))


def _id_concept(t, role_terme):
    """Le lemme (nu ou entre apostrophes) ou le concept déclaré « oc:… » d'un terme T, P ou R. GUIDE_ANNOTATION § 7.1 : « le lemme sans le préfixe lex: ;
    un concept déclaré, entre apostrophes ». Retourne l'identifiant de concept de l'interpréteur : « lex:<lemme> » ou « oc:… »."""
    if t[0] != 'a':
        raise NonTraduisible('terme', '%s : un atome (lemme ou concept déclaré) est attendu ; trouvé : %s' % (role_terme, _txt(t)))
    s = t[1]
    if s.startswith('lex:'):
        s = s[4:]
    if s.startswith('oc:'):
        if len(s) == 3:
            raise NonTraduisible('terme', '%s : concept « oc: » vide' % role_terme)
        return s
    if ':' in s:
        raise NonTraduisible('terme', '%s : préfixe de concept non reconnu (%s) : seuls « lex: » (implicite) et « oc: » le sont (§ 7.1)' % (role_terme, s))
    if not s:
        raise NonTraduisible('terme', '%s : lemme vide' % role_terme)
    return 'lex:' + s


def _arite(t, n, nom):
    if len(t[2]) != n:
        raise NonTraduisible('arite', '%s attend %d argument(s) ; trouvé : %s' % (nom, n, _txt(t)))


def normaliser_arbre(t):
    """Le terme analysé -> un arbre de requête de formes simples :
    ('et', [..]) | ('ou', [..]) | ('atome', pred, args...)  ; vérifie la forme de § 7.1. Lève NonTraduisible sinon."""
    if t[0] != 'f':
        raise NonTraduisible('forme', 'formule attendue (et, ou, atome, contrainte) ; trouvé : %s' % _txt(t))
    f, args = t[1], t[2]
    if f in ('et', 'ou'):
        _arite(t, 1, f)
        if args[0][0] != 'l':
            raise NonTraduisible('forme', '%s attend une liste de formules' % f)
        enfants = [normaliser_arbre(x) for x in args[0][1]]
        if f == 'et' and len(enfants) < 1:
            raise NonTraduisible('forme', 'et([]) : un `et` a au moins un conjoint (§ 7.1, NOYAU § 3)')
        if f == 'ou' and len(enfants) < 2:
            raise NonTraduisible('forme', 'un `ou` a au moins deux branches (§ 7.1)')
        return (f, enfants)
    if f == 'type':
        _arite(t, 2, f)
        return ('type', _nom_var(args[0]), _id_concept(args[1], 'type'))
    if f == 'propriete':
        _arite(t, 2, f)
        return ('propriete', _nom_var(args[0]), _id_concept(args[1], 'propriete'))
    if f == 'evenement':
        _arite(t, 2, f)
        return ('evenement', _nom_var(args[0]), _id_concept(args[1], 'evenement'))
    if f == 'role':
        _arite(t, 3, f)
        if args[1][0] != 'a' or args[1][1] not in ROLES:
            raise NonTraduisible('role', 'rôle hors de la liste fermée {%s} : %s' % (', '.join(ROLES), _txt(args[1])))
        return ('role', _nom_var(args[0]), args[1][1], _nom_var(args[2]))
    if f == 'relation':
        _arite(t, 3, f)
        return ('relation', _nom_var(args[0]), _id_concept(args[1], 'relation'), _nom_var(args[2]))
    if f == 'nom':
        _arite(t, 2, f)
        if args[1][0] != 'l' or not args[1][1] or any(k[0] != 'a' or not k[1] for k in args[1][1]):
            raise NonTraduisible('nom', 'nom(X, [Cle, …]) attend une liste non vide de clés : %s' % _txt(t))
        cles = []
        for k in args[1][1]:
            if k[1] not in cles:
                cles.append(k[1])
        return ('nom', _nom_var(args[0]), tuple(cles))
    if f == 'genre':
        raise NonTraduisible('genre', 'genre(T) : un prédicat de l\'œuvre, sans variable ; le langage de référence n\'a pas d\'équivalent exact (RF7 : une requête n\'a que des variables pour arguments)')
    if f in ('meme', 'distincts'):
        _arite(t, 2, f)
        return (f, _nom_var(args[0]), _nom_var(args[1]))
    if f == 'nombre':
        _arite(t, 2, f)
        if args[1][0] != 'n':
            raise NonTraduisible('nombre', 'nombre(X, K) attend un entier K : %s' % _txt(t))
        return ('nombre', _nom_var(args[0]), args[1][1])
    raise NonTraduisible('forme', 'prédicat inconnu du langage des requêtes (§ 7.1) : %s' % f)


def _atomes(a):
    if a[0] in ('et', 'ou'):
        for x in a[1]:
            yield from _atomes(x)
    else:
        yield a


def _selections(a):
    """Les sélections d'un arbre (listes d'atomes), comme `interprete.selections` : un `et` est un produit, un `ou` une union."""
    if a[0] == 'et':
        out = [[]]
        for x in a[1]:
            out = [s + t for s in out for t in _selections(x)]
        return out
    if a[0] == 'ou':
        return [s for x in a[1] for s in _selections(x)]
    return [[a]]


def _n_selections(a):
    """Le nombre de sélections de la formule traduite : un `nom` à n clés est une disjonction de n atomes (un cas par clé : NOYAU § 8)."""
    if a[0] == 'nom':
        return len(a[2])
    if a[0] == 'et':
        n = 1
        for x in a[1]:
            n *= _n_selections(x)
        return n
    if a[0] == 'ou':
        return sum(_n_selections(x) for x in a[1])
    return 1


CONTRAINTES = ('meme', 'distincts', 'nombre')


def variables_et_sortes(arbre):
    """Les sortes des variables (NOYAU § 3 : sorte unique, événement ou référent). Retourne {variable: 'evenement'|'entite'}."""
    sortes, ou = {}, {}

    def poser(v, s, ou_):
        if v in sortes and sortes[v] != s:
            ev, en = (ou[v], ou_) if s == 'entite' else (ou_, ou[v])
            raise NonTraduisible('sorte', 'la variable %s est employée comme événement (%s) et comme référent (%s) : la sorte d\'une variable est unique (NOYAU § 3)' % (v, ev, en))
        sortes[v] = s
        ou.setdefault(v, ou_)
    for a in _atomes(arbre):
        k = a[0]
        if k == 'type':
            poser(a[1], 'entite', 'type')
        elif k == 'propriete':
            if not SORTES_MIXTES_ADMISES:
                poser(a[1], 'entite', 'propriete')
        elif k == 'nom':
            poser(a[1], 'entite', 'nom')
        elif k == 'evenement':
            poser(a[1], 'evenement', 'evenement')
        elif k == 'role':
            poser(a[1], 'evenement', 'role (premier argument)')
            if not SORTES_MIXTES_ADMISES:
                poser(a[3], 'entite', 'role (troisième argument)')
        elif k == 'relation':
            if not SORTES_MIXTES_ADMISES:
                poser(a[1], 'entite', 'relation')
                poser(a[3], 'entite', 'relation')
        elif k in CONTRAINTES:
            for v in a[1:3] if k != 'nombre' else a[1:2]:
                poser(v, 'entite', k)
    for a in _atomes(arbre):                                   # (option) une variable qu'aucun `evenement`/`role` n'emploie en premier argument est un référent
        for v in (a[1:2] if a[0] == 'propriete' else a[3:4] if a[0] == 'role' else (a[1], a[3]) if a[0] == 'relation' else ()):
            sortes.setdefault(v, 'entite')
    return sortes


def verifier_forme(arbre):
    """Les conditions de bonne formation de § 7.1 et de NOYAU § 3, vérifiées avant toute traduction."""
    if _n_selections(arbre) > MAX_SELECTIONS:
        raise NonTraduisible('budget', 'budget : %d sélections (plus de %d)' % (_n_selections(arbre), MAX_SELECTIONS))
    sortes = variables_et_sortes(arbre)
    if len(sortes) > MAX_VARIABLES:
        raise NonTraduisible('budget', 'budget : %d variables (plus de %d)' % (len(sortes), MAX_VARIABLES))
    for a in _atomes(arbre):
        if a[0] in CONTRAINTES:
            for v in (a[1:3] if a[0] != 'nombre' else a[1:2]):
                if sortes[v] == 'evenement':
                    raise NonTraduisible('contrainte_evenement', '%s porte sur la variable d\'événement %s : un événement n\'a ni coréférence, ni distinction, ni nombre (NOYAU § 3)' % (a[0], v))
        if a[0] == 'distincts' and a[1] == a[2]:
            raise NonTraduisible('distincts_x_x', 'distincts(%s, %s) : aucune substitution ne le satisfait (NOYAU § 3)' % (a[1], a[2]))
    sels = _selections(arbre)
    for s in sels:
        if len(s) > MAX_ATOMES:
            raise NonTraduisible('budget', 'budget : une sélection de %d atomes (plus de %d)' % (len(s), MAX_ATOMES))
        liees = set()
        for a in s:
            if a[0] not in CONTRAINTES:
                liees |= {x for x in (a[1], a[3] if a[0] in ('role', 'relation') else None) if x}
        for a in s:
            if a[0] in CONTRAINTES:
                for v in (a[1:3] if a[0] != 'nombre' else a[1:2]):
                    if v not in liees:
                        raise NonTraduisible('contrainte_non_liee', '%s : la variable %s n\'est dans aucun atome de la même branche (§ 7.1 : « une contrainte ne lie aucune variable »)' % (a[0], v))
    return sortes


# ---------------------------------------------------------------------------------------------------------------- la traduction vers nr-1

def traduire_arbre(a, sortes):
    S = SR.syntaxe
    Var, Atome, Concept = S.Var, S.Atome, S.Concept
    k = a[0]
    if k == 'et':
        return S.Et(tuple(traduire_arbre(x, sortes) for x in a[1]))
    if k == 'ou':
        return S.Ou(tuple(traduire_arbre(x, sortes) for x in a[1]))
    if k == 'type':
        return Atome('type', (Var(a[1]),), type=Concept(a[2]))
    if k == 'propriete':
        return Atome('propriete', (Var(a[1]),), type=Concept(a[2]))
    if k == 'evenement':
        return Atome('type', (Var(a[1]),), type=Concept('evt:' + a[2]))
    if k == 'role':
        return Atome('role', (Var(a[1]), Var(a[3])), valeur=a[2])
    if k == 'relation':
        return Atome('relation', (Var(a[1]), Var(a[3])), type=Concept(a[2]))
    if k == 'nom':
        atomes = tuple(Atome('nom', (Var(a[1]),), valeur=c) for c in a[2])
        return atomes[0] if len(atomes) == 1 else S.Ou(atomes)
    if k == 'meme':
        return Atome('meme', (Var(a[1]), Var(a[2])))
    if k == 'distincts':
        return Atome('distinct', (Var(a[1]), Var(a[2])))
    if k == 'nombre':
        return Atome('nombre', (Var(a[1]),), valeur=a[2])
    raise AssertionError(a)


def effondrer_lexique(a):
    """Le même arbre où tous les lemmes (types, propriétés, événements, relations) sont un seul et mêmes mots, et toutes les clés de nom une seule clé : le lexique le plus
    généreux (toute inclusion entre deux mots). Une non-inclusion qui subsiste ici subsiste pour tout lexique ; une qui disparaît ne tient qu'aux mots."""
    if a[0] in ('et', 'ou'):
        return (a[0], [effondrer_lexique(x) for x in a[1]])
    if a[0] in ('type', 'propriete', 'evenement'):
        return (a[0], a[1], 'lex:*')
    if a[0] == 'relation':
        return (a[0], a[1], 'lex:*', a[3])
    if a[0] == 'nom':
        return ('nom', a[1], ('*',))
    return a


def traduire(q_ref, lexique_effondre=False):
    """Traduction d'un `q_ref` : (formule nr-1, sortes {variable: sorte nr-1}). Lève NonTraduisible, avec sa raison."""
    arbre = normaliser_arbre(analyser(q_ref))
    if lexique_effondre:
        arbre = effondrer_lexique(arbre)
    sortes = verifier_forme(arbre)
    F = traduire_arbre(arbre, sortes)
    sortes_nr1 = {v: (SORTE_EVENEMENT if s == 'evenement' else 'entite') for v, s in sortes.items()}
    # contrôle de bonne formation par l'interpréteur lui-même (RF21, RF22, RF23 : variables liées, identités liées) : un défaut = non traduisible
    defauts = SR.formation.verifier_formule(F, dict(sortes_nr1), {}, 'q_ref')
    if defauts:
        raise NonTraduisible('formation', 'refusée par les règles de formation de l\'interpréteur : ' + ' ; '.join(str(d) for d in defauts))
    return F, sortes_nr1


# ---------------------------------------------------------------------------------------------------------------- l'écriture lisible d'une traduction

def _t_type(t):
    S = SR.syntaxe
    return t.id if isinstance(t, S.Concept) else str(t)


def lisible(F):
    """Une écriture lisible de la formule nr-1 réellement passée à l'interpréteur (produite d'après les objets, non d'après le q_ref)."""
    S = SR.syntaxe
    if isinstance(F, S.Et):
        return 'et(' + ', '.join(lisible(x) for x in F.enfants) + ')'
    if isinstance(F, S.Ou):
        return 'ou(' + ', '.join(lisible(x) for x in F.enfants) + ')'
    if isinstance(F, S.Atome):
        args = ','.join('?' + t.nom for t in F.args)
        s = '%s(%s)' % (F.pred, args)
        if F.type is not None:
            s += ':' + _t_type(F.type)
        if F.valeur is not None:
            s += '=' + str(F.valeur)
        return s
    return str(F)


def json_nr1(F):
    return SR.json_concret.ecrire_formule(F)


# ---------------------------------------------------------------------------------------------------------------- le verdict d'une paire

def _comparer_un_sens(F1, s1, F2, s2):
    """Q1 ⊆ Q2 par l'interpréteur : (verdict, raison). Toute exception est un échec dit, non un repli silencieux."""
    try:
        v = SR.inclusion.comparer(F1, F2, SR.K, s1, s2)
        return v.verdict, v.raison
    except RecursionError:
        return 'echec', 'échec : récursion trop profonde dans l\'interpréteur'
    except Exception as e:                                              # noqa: BLE001 : l'échec est rapporté avec son type, jamais ignoré
        return 'echec', 'échec : %s : %s' % (type(e).__name__, e)


_CACHE = {}


def traduire_memo(q_ref, lexique_effondre=False):
    """La traduction d'un q_ref, mémorisée : (F, sortes, None) ou (None, None, (code, raison))."""
    cle = (q_ref, lexique_effondre, SORTES_MIXTES_ADMISES)
    if cle not in _CACHE:
        try:
            F, s = traduire(q_ref, lexique_effondre)
            _CACHE[cle] = (F, s, None)
        except NonTraduisible as e:
            _CACHE[cle] = (None, None, (e.code, e.raison))
    return _CACHE[cle]


PORTEE_DU_NON = 'K vide : deux lemmes ou deux clés de nom différents sont incomparables (un lexique qui les lierait pourrait renverser le non ; un oui vaut pour tout lexique)'


def vocabulaire_q_ref(q_ref):
    """Information : les mots d'un `q_ref` (types, propriétés, événements, relations, clés de nom), par catégorie, sans le préfixe « lex: ». None si le `q_ref` est illisible."""
    try:
        arbre = normaliser_arbre(analyser(q_ref))
    except NonTraduisible:
        return None
    v = set()
    for a in _atomes(arbre):
        if a[0] in ('type', 'propriete', 'evenement'):
            v.add('%s:%s' % ({'type': 'type', 'propriete': 'prop', 'evenement': 'evt'}[a[0]], a[2][4:] if a[2].startswith('lex:') else a[2]))
        elif a[0] == 'relation':
            v.add('rel:' + (a[2][4:] if a[2].startswith('lex:') else a[2]))
        elif a[0] == 'nom':
            v.update('nom:' + k for k in a[2])
    return v


def juger_paire(classe_x, q_x, classe_y, q_y):
    """GUIDE_ADJUDICATION § 2, point 3, et GUIDE_ANNOTATION § 7.2. Le verdict d'une paire de lectures X, Y de Φ non identiques.

    statut : 'equivalente_par_inclusion' | 'differente' | 'a_juger'. Le dictionnaire donne aussi :
      raison (pour `a_juger`), inclusion_X_dans_Y / inclusion_Y_dans_X (oui, non, indetermine, echec ; absentes si la paire n'est pas éligible),
      sens (pour `differente` : X_strictement_dans_Y, Y_strictement_dans_X, incomparables, X_non_inclus_dans_Y, Y_non_inclus_dans_X ; sinon None),
      difference (pour `differente`) : `structurelle` (la non-inclusion subsiste même si deux mots quelconques sont liés par une inclusion : elle vaut pour tout lexique),
      `lexicale_seule` (elle disparaît avec le lexique le plus généreux : elle ne tient qu'aux mots) ou `non_decidee` ; q_ref et traductions (preuve)."""
    r = {'q_ref_X': q_x, 'q_ref_Y': q_y, 'classe_X': classe_x, 'classe_Y': classe_y}
    if classe_x != 'representable_equivalente' or classe_y != 'representable_equivalente':
        return {**r, 'statut': 'a_juger', 'code': 'classe', 'raison': 'non éligible : les deux lectures doivent être `representable_equivalente` (GUIDE_ANNOTATION § 7.2) ; classes : X %s, Y %s' % (classe_x, classe_y),
                'sens': None}
    if not q_x or not q_y:
        return {**r, 'statut': 'a_juger', 'code': 'q_ref_absent', 'raison': 'non éligible : q_ref absent', 'sens': None}
    FX, sX, eX = traduire_memo(q_x)
    FY, sY, eY = traduire_memo(q_y)
    if eX or eY:
        raisons = [('X : ' + eX[1]) if eX else None, ('Y : ' + eY[1]) if eY else None]
        codes = [c for c in ((eX or [None])[0], (eY or [None])[0]) if c]
        return {**r, 'statut': 'a_juger', 'code': 'traduction:' + '+'.join(codes), 'raison': 'traduction impossible. ' + ' ; '.join(x for x in raisons if x), 'sens': None}
    r['traduction_X'], r['traduction_Y'] = lisible(FX), lisible(FY)
    r['traduction_X_json'], r['traduction_Y_json'] = json_nr1(FX), json_nr1(FY)
    r['sortes_X'], r['sortes_Y'] = dict(sorted(sX.items())), dict(sorted(sY.items()))
    vxy, rxy = _comparer_un_sens(FX, sX, FY, sY)
    vyx, ryx = _comparer_un_sens(FY, sY, FX, sX)
    r['inclusion_X_dans_Y'], r['raison_X_dans_Y'] = vxy, rxy
    r['inclusion_Y_dans_X'], r['raison_Y_dans_X'] = vyx, ryx
    if vxy == 'oui' and vyx == 'oui':
        return {**r, 'statut': 'equivalente_par_inclusion', 'code': 'inclusion_mutuelle', 'raison': 'inclusion mutuelle démontrée', 'sens': None}
    if 'non' in (vxy, vyx):
        # la différence tient-elle seulement aux mots ? (même paire, lexique le plus généreux : une inclusion entre tout couple de mots)
        EX, sEX, _ = traduire_memo(q_x, True)
        EY, sEY, _ = traduire_memo(q_y, True)
        if EX is not None and EY is not None:
            exy, _r = _comparer_un_sens(EX, sEX, EY, sEY)
            eyx, _r = _comparer_un_sens(EY, sEY, EX, sEX)
            difference = 'lexicale_seule' if (exy, eyx) == ('oui', 'oui') else 'structurelle' if 'non' in (exy, eyx) else 'non_decidee'
        else:
            difference = 'non_decidee'
        sens = {('oui', 'non'): 'X_strictement_dans_Y', ('non', 'oui'): 'Y_strictement_dans_X', ('non', 'non'): 'incomparables'}.get(
            (vxy, vyx), 'X_non_inclus_dans_Y' if vxy == 'non' else 'Y_non_inclus_dans_X')      # l'autre sens n'est pas décidé
        return {**r, 'statut': 'differente', 'code': 'non_inclusion', 'raison': 'non-inclusion démontrée', 'sens': sens, 'difference': difference, 'portee_du_non': PORTEE_DU_NON}
    code = 'echec' if 'echec' in (vxy, vyx) else 'indetermine'
    return {**r, 'statut': 'a_juger', 'code': code, 'raison': 'comparateur : X ⊆ Y : %s (%s) ; Y ⊆ X : %s (%s)' % (vxy, rxy or '—', vyx, ryx or '—'), 'sens': None}
