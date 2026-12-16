"""Classification déterministe de la configuration syntaxique d'une occurrence de marqueur (étude de portée).
Aucun étiquetage morpho-syntaxique : seulement les délimiteurs de la grammaire des libellés (parenthèses, « ; », « : », « ~ »,
« - », « , »), le mot précédent et le mot suivant. Les classes de mots sont des listes fermées, écrites ici."""
import re
import occ
COORD = {"en": {"and", "or", "but", "and/or", "nor"}, "fr": {"et", "ou", "mais", "et/ou"}}
REL = {"en": {"who", "which", "that", "whose", "where", "when", "whom"}, "fr": {"qui", "dont", "que", "où", "lequel", "laquelle", "lesquels", "lesquelles", "qu'"}}
COP = {"en": {"is", "are", "was", "were", "be", "been", "being", "become", "becomes"}, "fr": {"est", "sont", "était", "étaient", "être", "sera", "seront", "soit", "sont"}}
PREP = {"en": {"with", "in", "on", "of", "by", "to", "from", "at", "for", "into", "as", "while", "without", "during", "after", "before", "under", "over", "between"},
        "fr": {"avec", "en", "sur", "de", "du", "des", "par", "à", "au", "aux", "pour", "dans", "sans", "sous", "pendant", "après", "avant", "d'", "entre", "comme", "où"}}
DET = {"en": {"a", "an", "the", "his", "her", "its", "their", "some", "two", "three", "four", "many", "other", "others", "one"},
       "fr": {"un", "une", "le", "la", "les", "l'", "son", "sa", "ses", "leur", "leurs", "des", "deux", "trois", "quatre", "plusieurs", "d'autres", "l’"}}
def mots_gauche(t, i, n=3):
    g = t[:i]
    return re.findall(r"[\w'’/-]+|[;:,()~]|(?<= )-(?= )", g)[-n:]
def mots_droite(t, j, n=3):
    return re.findall(r"[\w'’/-]+|[;:,()~]", t[j:])[:n]
def fin_unite(t, j, P, deb_part_fin, niveau_ref):
    """premier délimiteur au niveau de parenthèses niveau_ref après j ; renvoie (type, indice)"""
    k = j
    while k < deb_part_fin:
        if P[k] < niveau_ref: return (")", k)
        if P[k] == niveau_ref:
            c = t[k]
            if c == ";": return (";", k)
            if c == ",": return (",", k)
            if c == ":" : return (":", k)
            if t.startswith(" ~ ", k): return ("~", k)
        k += 1
    return ("fin", deb_part_fin)
def classer(lg, t, o):
    """ -> dict(niveau, gauche, droite, fin, virgules_apres, reste_apres_virgule) pour l'occurrence o"""
    P = occ.prof(t); pts = occ.parties(t)
    a, b, _ = pts[o["part"] - 1]
    i, j = o["deb"], o["fin"]
    niv = P[i]
    G = mots_gauche(t, i, 3); D = mots_droite(t, j, 3)
    gl = G[-1].lower() if G else ""
    # parenthèse ?
    if niv > 0:
        ouv, fer = o["paren"]
        interieur_avant = t[ouv + 1:i].strip()
        initial = (interieur_avant == "" or re.fullmatch(r"(and|or|et|ou|,)?\s*", interieur_avant) is not None)
        ap = t[fer + 1:b].strip()
        # ce qui précède la parenthèse
        av = t[a:ouv].rstrip()
        tete = "apres_virgule" if av.endswith(",") else ("apres_pv" if av.endswith(";") else ("debut" if av == "" else "apres_mot"))
        suite = "fin_de_partie" if ap == "" else ("avant_pv" if ap.startswith(";") else ("avant_virgule" if ap.startswith(",") else "avant_texte"))
        return dict(niveau="parenthese", gauche="initial" if initial else "interne", droite="", fin=suite, tete=tete, virgules=0, reste="")
    # libre
    if gl in (";",) or i == a or (G and G[-1] == ";"): g = "debut_prop"
    elif G and G[-1] == ":": g = "apres_titre"
    elif G and G[-1] == ",": g = "virgule"
    elif G and G[-1] == "~": g = "apres_tilde"
    elif gl in COORD[lg]: g = "coord_" + ("virg" if (len(G) > 1 and G[-2] == ",") else "mot")
    elif gl in REL[lg]: g = "relatif"
    elif gl in COP[lg]: g = "copule"
    elif gl in PREP[lg]: g = "prep"
    elif G and G[-1] == "(": g = "apres_ouvrante"
    else: g = "apres_mot"
    dl = D[0].lower() if D else ""
    if not D or D[0] in ";:,()~": d = "rien"
    elif dl in PREP[lg]: d = "prep"
    elif dl in DET[lg]: d = "det"
    elif re.search(r"(ed|ing)$", dl) and lg == "en": d = "participe"
    elif re.search(r"(é|ée|és|ées|ant|i|u)$", dl) and lg == "fr": d = "participe"
    else: d = "autre"
    f, k = fin_unite(t, j, P, b, niv)
    # virgules jusqu'à la fin de la proposition (; ou fin de partie) au niveau 0
    nv = 0; kk = j
    while kk < b:
        if P[kk] == niv and t[kk] == ";": break
        if P[kk] == niv and t[kk] == ",": nv += 1
        kk += 1
    reste = "oui" if (f == "," and t[k + 1:kk].strip() != "") else "non"
    return dict(niveau="libre", gauche=g, droite=d, fin=f, tete="", virgules=nv, reste=reste)
