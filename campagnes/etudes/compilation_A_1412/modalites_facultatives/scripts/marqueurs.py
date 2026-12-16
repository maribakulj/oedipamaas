"""Table des marqueurs de modalité et d'option (définition unique, utilisée par tous les scripts).
Chaque marqueur : (id, langue, famille, regex insensible à la casse). Familles :
  F  fréquence ou typicité (sometimes, usually…)        H  vraisemblance, possibilité, modal (possibly, may…)
  O  option explicite (with or without, or not…)         A  alternative (or, either…or, alternatively…)
  X  exemplification, saillance (e.g., especially…)       D  degré, approximation (partially, almost…)
  P  « possible attributes » (liste facultative de la grammaire)
  N  voisins NON retenus (also, instead of…) : comptés pour mémoire, jamais traités comme facultatifs"""
import re
W0, W1 = r"(?<![\w'’-])", r"(?![\w'’-])"
def m(i, lg, fam, rx, flags=re.I): return (i, lg, fam, re.compile(rx, flags))
def mot(i, lg, fam, w): return m(i, lg, fam, W0 + w + W1)
MARQUEURS = [
 # ---- anglais, fréquence
 mot("sometimes","en","F","sometimes"), mot("occasionally","en","F","occasionally"), mot("often","en","F","often"),
 mot("usually","en","F","usually"), mot("generally","en","F","generally"), mot("mostly","en","F","mostly"),
 mot("frequently","en","F","frequently"),
 mot("normally","en","F","normally"), mot("typically","en","F","typically"), mot("commonly","en","F","commonly"),
 mot("rarely","en","F","rarely"), mot("seldom","en","F","seldom"), mot("sometime","en","F","sometime"),
 m("as_a_rule","en","F",W0+r"as a rule"+W1), m("now_and_then","en","F",W0+r"(now and then|from time to time|at times)"+W1),
 # hedge / possibilité
 mot("possibly","en","H","possibly"), mot("perhaps","en","H","perhaps"), mot("maybe","en","H","maybe"),
 mot("probably","en","H","probably"), m("may_be","en","H",W0+r"may( also| perhaps)? (be(?! attached)|have|stand|wear|hold|carry|appear|show|include|bear)\b"),
 m("may","en","H",W0+r"(may|might|could)"+W1+r"(?! be attached)(?! (also |perhaps )?(be|have|stand|wear|hold|carry|appear|show|include|bear)\b)", 0), m("can_be","en","H",W0+r"can (be|also)"+W1),
 m("possibility","en","H",W0+r"possibility"+W1), m("presumed","en","H",W0+r"(presumed|supposed|alleged)"+W1),
 # option
 m("with_or_without","en","O",W0+r"(with or without|without or with)"+W1), m("or_not","en","O",W0+r"(or not|whether or not)"+W1),
 m("if_any","en","O",W0+r"if any"+W1), m("at_will","en","O",W0+r"(at will|if (necessary|desired|possible))"+W1),
 m("not_necessarily","en","O",W0+r"not (necessarily|always)"+W1),
 # alternative
 mot("or","en","A","or"), m("and_or","en","A",W0+r"and/or"+W1), mot("either","en","A","either"),
 mot("alternatively","en","A","alternatively"), m("or_other","en","A",W0+r"or (other|else|otherwise)"+W1),
 m("one_or_more","en","A",W0+r"one-or-more"+W1), mot("otherwise","en","A","otherwise"),
 # exemplification
 m("eg","en","X",r"(?<![\w])e\.g\."), m("such_as","en","X",W0+r"such as"+W1), mot("including","en","X","including"),
 mot("especially","en","X","especially"), m("in_particular","en","X",W0+r"in particular"+W1), mot("mainly","en","X","mainly"),
 m("etc","en","X",r"(?<![\w])etc\.?"), mot("particularly","en","X","particularly"),
 # degré
 mot("partially","en","D","partially"), mot("partly","en","D","partly"), mot("almost","en","D","almost"), mot("nearly","en","D","nearly"),
 # attributs possibles
 m("possible_attributes","en","P",W0+r"possible attributes?"+W1),
 # voisins non retenus
 mot("also","en","N","also"), mot("regularly","en","N","regularly"), m("boilerplate_nom","en","N",W0+r"may be attached"+W1), m("instead_of","en","N",W0+r"instead of"+W1), mot("even","en","N","even"),
 m("so_called","en","N",W0+r"so-called"+W1), m("as_well","en","N",W0+r"as well( as)?"+W1),
 # ---- français, fréquence
 mot("parfois","fr","F","parfois"), mot("quelquefois","fr","F","quelquefois"), mot("souvent","fr","F","souvent"),
 mot("generalement","fr","F","généralement"), mot("habituellement","fr","F","habituellement"),
 mot("ordinairement","fr","F","ordinairement"), m("d_ordinaire","fr","F",W0+r"d['’](ordinaire|habitude)"+W1),
 mot("normalement","fr","F","normalement"), mot("couramment","fr","F","couramment"), mot("frequemment","fr","F","fréquemment"),
 mot("rarement","fr","F","rarement"), mot("occasionnellement","fr","F","occasionnellement"),
 m("de_temps_en_temps","fr","F",W0+r"(de temps en temps|de temps à autre)"+W1), m("le_plus_souvent","fr","F",W0+r"le plus souvent"+W1),
 mot("tantot","fr","F","tantôt"), mot("quelquefois2","fr","F","quelques fois"),
 # hedge / possibilité
 mot("eventuellement","fr","H","éventuellement"), m("peut_etre","fr","H",W0+r"peut-être"+W1), mot("probablement","fr","H","probablement"),
 m("il_se_peut","fr","H",W0+r"il se peut"+W1), m("peut_peuvent","fr","H",W0+r"(peut|peuvent|pouvant|pourrait|pourraient)"+W1+r"(?! apposer)"),
 mot("possibilite","fr","H","possibilité"), mot("eventuel","fr","H","éventuel(le)?s?"), m("suppose","fr","H",W0+r"(supposée?s?|présumée?s?|prétendu(e|s|es)?)"+W1),
 # option
 m("avec_ou_sans","fr","O",W0+r"(avec ou sans|sans ou avec)"+W1), m("ou_non","fr","O",W0+r"(ou non|ou pas)"+W1),
 m("le_cas_echeant","fr","O",W0+r"(le cas échéant|au choix|selon le cas)"+W1), m("pas_necessairement","fr","O",W0+r"pas (nécessairement|toujours)"+W1),
 # alternative
 mot("ou","fr","A","ou"), m("et_ou","fr","A",W0+r"et/ou"+W1), m("soit","fr","A",r"(?:(?<=, )|(?<=\()|(?<=: )|(?<=; )|(?<=^))soit"+W1), m("ou_bien","fr","A",W0+r"ou bien"+W1),
 mot("sinon","fr","A","sinon"), m("ou_autre","fr","A",W0+r"ou (autre|autres|encore)"+W1), mot("alternativement","fr","A","alternativement"),
 m("ou_alors","fr","A",W0+r"ou alors"+W1),
 # exemplification
 m("pex","fr","X",r"(?<![\w])p\. ?ex\."), m("par_exemple","fr","X",W0+r"par exemple"+W1), mot("y_compris","fr","X","y compris"),
 m("en_particulier","fr","X",W0+r"en particulier"+W1), mot("notamment","fr","X","notamment"), mot("surtout","fr","X","surtout"),
 mot("principalement","fr","X","principalement"), mot("tel_que","fr","X","tels? que"), mot("specialement","fr","X","spécialement"),
 m("etc_fr","fr","X",r"(?<![\w])etc\.?"),
 # degré
 mot("partiellement","fr","D","partiellement"), mot("presque","fr","D","presque"), mot("en_partie","fr","D","en partie"),
 # attributs possibles
 m("attributs_possibles","fr","P",W0+r"attributs? possibles?"+W1),
 m("possible_fr_attr","fr","P",W0+r"possibles? attributs?"+W1),
 # voisins non retenus
 mot("aussi","fr","N","aussi"), m("boilerplate_nom","fr","N",W0+r"on peut apposer"+W1), m("soit_subj","fr","N",r"(?<!, )(?<!\()(?<!: )(?<!; )(?<!^)"+W0+r"soit"+W1), mot("egalement","fr","N","également"), mot("meme","fr","N","même"),
 m("au_lieu_de","fr","N",W0+r"au lieu d[ue'’]"+W1), m("soi_disant","fr","N",W0+r"(soi-disant|dit|dite)"+W1), m("accident","fr","N",W0+r"accidentellement"+W1),
]
FAMILLES = {"F":"fréquence / typicité", "H":"vraisemblance, possibilité, modal", "O":"option explicite", "A":"alternative",
            "X":"exemplification / saillance", "D":"degré / approximation", "P":"« possible attributes »", "N":"voisin non retenu"}
