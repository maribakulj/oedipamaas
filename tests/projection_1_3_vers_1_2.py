"""Projection 1.3 -> 1.2 de la sortie de la commande (F-27), étendue à la 1.4 (F-37, amendement A1), à la 1.5 (D0-b, D-r), à la 1.6 (étape 0 de la V1), à la 1.7 (deux rangs), à la 1.8 (les deux modes), à la 1.9 (politique d'approbation et témoins), à la 1.10 (identité des entités et catégories) et à la 1.11 (hypothèse de même sens), pour comparer la sortie à des références ÉCRITES EN 1.2.

LA 1.9 (la politique d'approbation et les témoins, 26/12). La commande écrit le protocole 1.9 : la 1.8 plus `versions.politique` (lignes et manifeste),
par preuve `temoins`, `type_preuve`, `sans_lien_lexical` (aussi dans les preuves de `diagnostic.preuves_avant_interruption`) et par code
`usage.sans_lien_lexical`. La projection les retire après contrôle de présence et de forme et traite le reste comme une 1.8.

LA 1.8 (les deux modes). La commande écrivait le protocole 1.8 : la 1.7 plus `versions.second_rang`. La projection le retire après contrôle, comme les
autres champs de rang : "non_calcule", "passage_unique" ou "sans_objet" (un seul passage ; « calcule » est un document fusionné, sans projection), et
jamais un rang 2 (contrôle de la 1.7). Le reste est traité comme une 1.7.

LA 1.7 (les propositions en deux rangs). La commande écrit le protocole 1.7 : la 1.6 plus `usage.rang`, `rang` des preuves et
`versions.k_rangs`. La projection en retire ces trois champs (forme vérifiée avant retrait), comme pour les champs ajoutés par la 1.3 à la 1.5, et traite
le reste comme une 1.6. Elle n'est définie que si tous les rangs valent 1 : un rang 2 change la classe d'usage et l'ordre des codes, que la 1.2 ne sait
pas dire (ProjectionImpossible, jamais une projection approchée).

LA 1.6 (étape 0 de la V1, 24/12). La commande écrit le protocole 1.6 : la forme de la 1.5, sans champ ajouté ni retiré ; seule une règle de cohérence du
validateur change (appui_lexical_direct => compilation « compilee »). La projection traite une ligne ou un manifeste 1.6 comme une 1.5. Elle ne défait
PAS le changement d'usage de l'étape 0 : les références le portent (tests/donnees_flux/LISEZMOI.md).

LA 1.5 (D0-b, D-r). La commande écrit le protocole 1.5 : la 1.4 plus `lecture` {genre, ancrage, strict} (document du noyau sans erreur qui a un texte de figure),
`versions.marqueurs_recit` {version, empreinte} (la liste M du récit rapporté) et, au manifeste, `documents_par_ancrage` {requis, par_construction}. La projection accepte
les sorties 1.5 : elle en retire ces trois champs (forme vérifiée avant retrait) et traite le reste comme une sortie 1.4 (ci-dessous). Rien d'autre n'y change.

LA 1.4 (F-37, A1). La commande écrivait le protocole 1.4 : le protocole 1.4 : la 1.3 plus, par document, `declarations` {titre, titre_texte?} et `figure`
(« sans_description »), tous deux facultatifs, et au manifeste `documents_sans_description`. La projection accepte les sorties 1.3 et 1.4 (toute
autre version est ProjectionImpossible) : une sortie 1.4 est projetée comme une 1.3, après retrait de `declarations` et `figure` des documents et de
`documents_sans_description` du manifeste (champs vérifiés avant retrait : forme, cohérence). Un document qui porte `figure` (« sans_description » : aucun
texte de figure, rien n'a été lu) n'a PAS de projection : ProjectionImpossible (A2, A1-2), car la 1.2 ne sait pas dire « rien n'a été lu » et le
projeter en document complet sans code serait l'inférence interdite (C9). Un manifeste 1.4 dont `documents_sans_description` > 0 n'a pas de projection non plus (par cohérence avec ses lignes) ; à 0, il se projette. Un document qui porte `declarations` et une description se projette. `declarations` et `figure` dans un document 1.3,
ou `documents_sans_description` dans un manifeste 1.3, sont refusés (schéma fermé). Le nom du fichier est resté ; « 1.3 » y désigne la version
d'où l'on projette, et la 1.4 s'y ajoute.

POURQUOI. La commande écrivait le protocole 1.3 (F-27 ; spécification : SPEC_F27.md, § 4 et avenant § 7, A-1 à A-4). Les références de
tests/donnees_flux/ (propriété (b) de tests/test_chaine_ci_flux.py) sont des sorties 1.2 de la version de référence SANS flux. Elles ne se
régénèrent jamais d'après le code testé (tests/donnees_flux/LISEZMOI.md), et il n'existe pas de version de référence sans flux qui écrive la
1.3. Décision de l'orchestrateur : les références restent intactes ; les tests (b) comparent la référence à la PROJECTION 1.3 -> 1.2 de la sortie,
et un test séparé contrôle que la projection n'ôte (ou ne réécrit) que ce que la 1.3 ajoute (liste fermée : CLES_AJOUTEES_PAR_LA_1_3 et
les réécritures ci-dessous).

LA 1.11 (docs/HYPOTHESE_MEME_SENS.md). La 1.10 plus, par preuve (celles du diagnostic comprises), `meme_sens_suppose` : retiré (présence et forme
vérifiées avant retrait) comme `identites` ; le manifeste ne change que de version.

CE QUE LA PROJECTION FAIT (une ligne de sortie ; le manifeste est traité à part, `projeter_manifeste`).
  Document : retire `complet_diagnostic` et `interruption_diagnostique` ; `protocole` "1.3" -> "1.2" ; la chaîne `qualification` perd EXACTEMENT
  la phrase que la 1.3 y ajoute (PHRASE_QUALIFICATION_1_3 ; absente ou présente deux fois : erreur) ; `complet` 1.2 = complet ET complet_diagnostic
  (vue couplée du § 4 ; pour une ligne en erreur, les deux sont faux : sans effet).
  Code (chaque élément de `codes`) : retire `complet_diagnostic` et `satisfaction.necessaire_etat` ; `complet` 1.2 = complet ET complet_diagnostic du
  code ; `satisfaction.necessaire` d'un code incomplet (au sens couplé) = null (A-4) ; `exploitabilite.exploitable` 1.2 = exploitable ET
  complet_diagnostic du code ET complet_diagnostic du document.
  Manifeste : `protocole` "1.2" ; retire `incomplets_diagnostiques` ; `incomplets` 1.2 = incomplets + incomplets_diagnostiques (couplé).

DEUX MODES.
  - Strict (défaut) : la projection n'est définie que si elle est une SIMPLE SUPPRESSION de ce que la 1.3 ajoute, c'est-à-dire si aucun document sans
    erreur et aucun code n'a `complet_diagnostic` faux (calcul diagnostique complet : I-F27-2 du § 5, la sortie 1.3 est la sortie 1.2 plus des champs).
    Sinon la 1.2 réelle n'est pas déductible de la 1.3 (un code dont seule la Q_n est interrompue garde son statut et ses preuves en 1.3, I-F27-3 ; en
    1.2 il était `incomplet`) : ProjectionImpossible, jamais une projection approchée. C'est le mode des tests (b), dont les documents sont complets.
  - `vue_couplee=True` : la VUE couplée du § 4 et de l'avenant A-4 (complet, exploitable, interruption, ecartes, sans_suffisante, nécessaire), faite
    pour la mesure : ce n'est pas la ligne que la 1.2 aurait écrite (statut, preuves, usage, raisons de non-établissement peuvent différer). Pour un
    document sans erreur, complet au sens décisionnel et incomplet au seul sens diagnostique : `interruption` = {cause: celle de
    interruption_diagnostique, phase: "satisfaction"} (la phase où la commande 1.3 range les interruptions de la nécessaire ; la spécification ne la
    nomme pas : A-4 dit seulement que le détail délai/budget par code n'est pas récupérable), `ecartes` = null et `diagnostic.sans_suffisante` = null
    (celles du document incomplet en 1.2). `exploitabilite.raison`, quand l'exploitabilité passe de vrai à faux à cause de la complétude diagnostique :
    "code incomplet" (si le code l'est) sinon "document incomplet" ; une exploitabilité déjà fausse garde sa raison (au mieux : la raison n'est pas dans
    la liste d'A-4).

TOUTE CLÉ OU VALEUR INATTENDUE LÈVE ProjectionImpossible : les ensembles de clés sont fermés (document, code, satisfaction, exploitabilité,
interruption, interruption_diagnostique, manifeste), les booléens sont des booléens, `necessaire_etat` est dans la liste fermée du § 4 et cohérent avec
`necessaire` (I-F27-4). Aucune projection silencieuse.

SÉRIALISATION. La commande écrit chaque ligne par json_fixe_ecrire(Out, L, [width(0)]) (socle/json_fixe.pl, la mise en forme de SWI-Prolog 11.0.x : espaces
après les deux-points des objets et listes non vides, ordre standard des clés). Elle n'est pas reproduite en Python : `serialiser_comme_la_commande`
fait relire chaque ligne projetée par tests/serialiser_ligne_json.pl, qui l'écrit avec le même prédicat, les mêmes options. La comparaison reste donc
octet pour octet. Le contrôle de cette équivalence est un test (la relecture d'une vraie sortie de la commande est identique à elle-même, octet pour octet).
Le manifeste, lui, se compare comme objet JSON (la commande l'écrit avec width(80), et les tests (b) le comparaient déjà comme objet)."""
import copy
import json
import subprocess
from pathlib import Path

RACINE = Path(__file__).resolve().parents[1]
SERIALISEUR = RACINE / "tests" / "serialiser_ligne_json.pl"

# La phrase que la 1.3 ajoute à la fin de `qualification` (sortie_noyau.pl, qualification_du_noyau/1 ; A-2 : « la chaîne qualification du document
# peut changer pour dire la complétude décisionnelle, et l'écart est inscrit »). Le texte est celui du code de la 1.3 (la spécification ne le fixe
# pas) : si la phrase change, la projection échoue (erreur), elle ne s'adapte pas.
PHRASE_QUALIFICATION_1_3 = ("; complet est décisionnel (suffisantes et vérification), complet_diagnostic dit la complétude des conditions "
                            "nécessaires (protocole 1.3)")

# La liste fermée de ce que la 1.3 ajoute à une ligne (§ 4), par niveau ; les autres changements sont des réécritures (protocole, qualification,
# valeurs dérivées par la vue couplée), dites dans le docstring.
VERSIONS_PROJETABLES = ("1.3", "1.4", "1.5", "1.6", "1.7", "1.8", "1.9", "1.10", "1.11")
CLES_AJOUTEES_PAR_LA_1_11 = {"preuve": ("meme_sens_suppose",)}
CLES_AJOUTEES_PAR_LA_1_10 = {"document": ("versions.politique.strates", "versions.politique.versions_attestees"),
                             "code": ("categorie", "versions_libelle"), "preuve": ("identites",),
                             "manifeste": ("codes_par_categorie",)}
CLASSES_DE_CATEGORIE = {"etabli", "conditionnel_qualifie", "exploratoire_non_qualifie", "hors_categorie"}
CLES_AJOUTEES_PAR_LA_1_9 = {"document": ("versions.politique",), "code": ("usage.sans_lien_lexical",),
                            "preuve": ("temoins", "type_preuve", "sans_lien_lexical"), "manifeste": ("versions.politique",)}
CLES_POLITIQUE = {"identifiant", "empreinte", "familles"}
CLES_AJOUTEES_PAR_LA_1_8 = {"document": ("versions.second_rang",), "manifeste": ("versions.second_rang",)}
SECONDS_RANGS_NON_FUSIONNES = ("non_calcule", "passage_unique", "sans_objet")
CLES_AJOUTEES_PAR_LA_1_7 = {"document": ("versions.k_rangs",), "code": ("usage.rang",), "preuve": ("rang",), "manifeste": ("versions.k_rangs",)}
PUBLICATIONS_DES_RANGS = ("publies", "absents")
CLES_AJOUTEES_PAR_LA_1_5 = {"document": ("lecture", "versions.marqueurs_recit"), "manifeste": ("documents_par_ancrage",)}
CLES_LECTURE = {"genre", "ancrage", "strict", "marqueurs_sans_portee"}
CLES_AJOUTEES_PAR_LA_1_4 = {"document": ("declarations", "figure"), "manifeste": ("documents_sans_description",)}
CLES_DECLARATIONS = {"titre", "titre_texte"}
CLES_AJOUTEES_PAR_LA_1_3 = {
    "document": ("complet_diagnostic", "interruption_diagnostique"),
    "code": ("complet_diagnostic",),
    "satisfaction": ("necessaire_etat",),
    "manifeste": ("incomplets_diagnostiques",),
}

CLES_DOCUMENT_1_3 = {"protocole", "document", "raisonneur", "qualification", "versions", "complet", "complet_diagnostic", "interruption",
                     "interruption_diagnostique", "codes", "ecartes", "diagnostic", "couts_ms", "erreur"}
CLES_CODE_1_3 = {"notation", "satisfaction", "compilation", "qualification", "exploitabilite", "hypotheses", "complet", "complet_diagnostic",
                 "raisons_non_etablissement", "usage"}
CLES_SATISFACTION_1_3 = {"statut", "necessaire", "necessaire_etat", "preuves"}
CLES_EXPLOITABILITE = {"exploitable", "raison"}
CLES_INTERRUPTION = {"cause", "phase"}
CLES_INTERRUPTION_DIAGNOSTIQUE = {"cause", "necessaires_interrompues"}
ETATS_NECESSAIRE = ("absente", "calculee", "interrompue", "mal_formee")
CAUSES = ("delai", "budget")
PHASE_NECESSAIRES_1_2 = "satisfaction"


class ProjectionImpossible(Exception):
    """Une clé, une valeur ou un cas que la projection ne connaît pas (ou ne peut pas déduire) : jamais corrigé en silence."""


def _exiger(condition, message):
    if not condition:
        raise ProjectionImpossible(message)


def _cles(objet, attendues, ou):
    _exiger(isinstance(objet, dict), f"{ou} : un objet est attendu, obtenu {type(objet).__name__}")
    manque, en_trop = sorted(attendues - set(objet)), sorted(set(objet) - attendues)
    _exiger(not manque and not en_trop, f"{ou} : clés manquantes {manque}, clés inattendues {en_trop}")


def _bool(objet, cle, ou):
    _exiger(isinstance(objet.get(cle), bool), f"{ou}.{cle} : un booléen est attendu, obtenu {objet.get(cle)!r}")
    return objet[cle]


def retirer_phrase_1_3(qualification):
    """La chaîne `qualification` 1.2 : la phrase de la 1.3 retirée exactement (une fois, en fin de chaîne), sinon ProjectionImpossible.
    La 1.2 se termine sur « ... de la machine et du lot » : la phrase de la 1.3 s'y accole après un « ; »."""
    _exiger(isinstance(qualification, str), "qualification : une chaîne est attendue")
    _exiger(qualification.count(PHRASE_QUALIFICATION_1_3) == 1 and qualification.endswith(PHRASE_QUALIFICATION_1_3),
            "qualification : la phrase de la 1.3 doit être présente une seule fois, en fin de chaîne")
    court = qualification[:-len(PHRASE_QUALIFICATION_1_3)]
    _exiger(court.endswith(" "), "qualification : la phrase de la 1.3 doit suivre une espace")
    court = court[:-1]
    _exiger(court != "" and not court.endswith(";"), "qualification : reste inattendu après retrait de la phrase de la 1.3")
    return court


def _verifier_etat_necessaire(sat, ou):
    etat, nec = sat["necessaire_etat"], sat["necessaire"]
    _exiger(etat in ETATS_NECESSAIRE, f"{ou}.necessaire_etat : {etat!r} hors de la liste fermée {ETATS_NECESSAIRE}")
    _exiger(nec is None or isinstance(nec, bool), f"{ou}.necessaire : null ou booléen attendu, obtenu {nec!r}")
    if etat in ("absente", "mal_formee"):
        _exiger(nec is None, f"{ou} : necessaire_etat {etat!r} exige necessaire null (I-F27-4)")
    elif etat == "calculee":
        _exiger(isinstance(nec, bool), f"{ou} : necessaire_etat 'calculee' exige necessaire booléen (I-F27-4)")
    else:   # interrompue : jamais false (I-F27-4)
        _exiger(nec is not False, f"{ou} : necessaire false avec necessaire_etat 'interrompue' (I-F27-4)")


def _projeter_code(code, i, complet_document, complet_diag_document, vue_couplee):
    ou = f"codes[{i}]"
    _cles(code, CLES_CODE_1_3, ou)
    complet, complet_diag = _bool(code, "complet", ou), _bool(code, "complet_diagnostic", ou)
    _cles(code["satisfaction"], CLES_SATISFACTION_1_3, ou + ".satisfaction")
    _cles(code["exploitabilite"], CLES_EXPLOITABILITE, ou + ".exploitabilite")
    _verifier_etat_necessaire(code["satisfaction"], ou + ".satisfaction")
    exploitable = _bool(code["exploitabilite"], "exploitable", ou + ".exploitabilite")
    _exiger(not exploitable or (complet and complet_document),
            f"{ou} : exploitable avec un code ou un document incomplet au sens décisionnel (I-F27-1)")
    if not complet_diag and not vue_couplee:
        raise ProjectionImpossible(f"{ou} : complet_diagnostic faux : la 1.2 réelle n'est pas déductible (mode strict) ; vue_couplee=True pour la vue de la mesure")
    p = copy.deepcopy(code)
    del p["complet_diagnostic"]
    del p["satisfaction"]["necessaire_etat"]
    p["complet"] = complet and complet_diag                                # la vue couplée (§ 4)
    if not p["complet"]:
        p["satisfaction"]["necessaire"] = None                             # A-4 : la nécessaire d'un code incomplet est null en 1.2
    if exploitable and not (complet_diag and complet_diag_document):
        p["exploitabilite"] = {"exploitable": False, "raison": "code incomplet" if not complet_diag else "document incomplet"}
    elif not exploitable and not complet_diag and code["exploitabilite"]["raison"] == "document incomplet":
        p["exploitabilite"] = {"exploitable": False, "raison": "code incomplet"}
    return p


def _rang_1(objet, ou):
    """L'objet sans `rang`, qui doit être l'entier 1 (un rang 2 n'a pas de projection)."""
    _exiger(isinstance(objet, dict) and type(objet.get("rang")) is int and objet["rang"] == 1,
            f"{ou}.rang : 1 attendu (un rang 2 n'a pas de projection), obtenu {objet.get('rang') if isinstance(objet, dict) else objet!r}")
    return {k: v for k, v in objet.items() if k != "rang"}


def _retirer_k_rangs(versions, *, erreur):
    """`versions` sans `k_rangs` : "publies" ou "absents" ; null avec la référence historique (k_mode null) ou sur une ligne en erreur."""
    _exiger(isinstance(versions, dict) and "k_rangs" in versions, "versions.k_rangs : champ obligatoire en 1.7")
    v = versions["k_rangs"]
    _exiger(v in PUBLICATIONS_DES_RANGS or (v is None and (erreur or versions.get("k_mode") is None)),
            f"versions.k_rangs : {PUBLICATIONS_DES_RANGS} attendu, obtenu {v!r}")
    return {k: x for k, x in versions.items() if k != "k_rangs"}


def _retirer_second_rang(versions):
    """`versions` sans `second_rang` : obligatoire en 1.8, une valeur d'un seul passage (« calcule » : document fusionné, sans projection)."""
    _exiger(isinstance(versions, dict) and "second_rang" in versions, "versions.second_rang : champ obligatoire en 1.8")
    v = versions["second_rang"]
    _exiger(v in SECONDS_RANGS_NON_FUSIONNES, f"versions.second_rang : {SECONDS_RANGS_NON_FUSIONNES} attendu, obtenu {v!r}")
    return {k: x for k, x in versions.items() if k != "second_rang"}


def _retirer_ajouts_1_7(ligne):
    """Vérifie `versions.k_rangs`, `usage.rang` des codes et `rang` des preuves d'une ligne 1.7, puis rend la ligne sans eux (copie)."""
    ligne = copy.deepcopy(ligne)
    ligne["versions"] = _retirer_k_rangs(ligne.get("versions"), erreur=ligne.get("erreur") is not None)
    for i, c in enumerate(ligne.get("codes") or []):
        c["usage"] = _rang_1(c.get("usage"), f"codes[{i}].usage")
        c["satisfaction"]["preuves"] = [_rang_1(p, f"codes[{i}].satisfaction.preuves[{j}]") for j, p in enumerate(c["satisfaction"]["preuves"])]
    diagnostic = ligne.get("diagnostic")
    if isinstance(diagnostic, dict):                # les preuves trouvées avant une interruption portent leur rang, quel qu'il soit
        for e in diagnostic.get("preuves_avant_interruption") or []:
            for p in e["preuves"]:
                _exiger(p.get("rang") in (1, 2), "diagnostic.preuves_avant_interruption : rang attendu")
                del p["rang"]
    return ligne


def _retirer_ajouts_1_4(ligne):
    """Vérifie `declarations` et `figure` d'une ligne 1.4 (forme et cohérence), puis rend la ligne sans eux (copie ; l'argument n'est pas modifié)."""
    ligne = dict(ligne)
    a_decl = "declarations" in ligne
    decl = ligne.pop("declarations", None)
    if a_decl:
        _exiger(isinstance(decl, dict) and "titre" in decl and set(decl) <= CLES_DECLARATIONS,
                f"declarations : {{titre, titre_texte?}} attendu, obtenu {decl!r}")
        for k, v in decl.items():
            _exiger(isinstance(v, str) and v != "", f"declarations.{k} : une chaîne non vide est attendue")
        _exiger("titre_texte" not in decl or decl["titre_texte"] != decl["titre"], "declarations.titre_texte : doit différer de titre")
    if "figure" in ligne:                       # A2, A1-2 : la 1.2 ne sait pas dire « rien n'a été lu » ; la projeter serait l'inférence interdite (C9)
        raise ProjectionImpossible(
            f"figure {ligne['figure']!r} : un document sans texte de figure (rien n'a été lu ni calculé) n'a pas de projection 1.2 : "
            "la 1.2 le dirait complet, sans code, comme un document analysé qui n'a rien donné (inférence interdite, C9)")
    return ligne


def _retirer_ajouts_1_5(ligne):
    """Vérifie `lecture` et `versions.marqueurs_recit` d'une ligne 1.5 (forme), puis rend la ligne sans eux (copie ; l'argument n'est pas modifié)."""
    ligne = dict(ligne)
    if "lecture" in ligne:
        lec = ligne.pop("lecture")
        _exiger(isinstance(lec, dict) and set(lec) == CLES_LECTURE and isinstance(lec["genre"], str) and isinstance(lec["ancrage"], str)
                and isinstance(lec["strict"], bool) and isinstance(lec["marqueurs_sans_portee"], int) and not isinstance(lec["marqueurs_sans_portee"], bool)
                and lec["marqueurs_sans_portee"] >= 0, f"lecture : {{genre, ancrage, strict, marqueurs_sans_portee}} attendu, obtenu {lec!r}")
    if isinstance(ligne.get("versions"), dict) and "marqueurs_recit" in ligne["versions"]:
        mr = ligne["versions"]["marqueurs_recit"]
        _exiger(isinstance(mr, dict) and set(mr) == {"version", "empreinte"}, f"versions.marqueurs_recit : {{version, empreinte}} attendu, obtenu {mr!r}")
        ligne["versions"] = {k: v for k, v in ligne["versions"].items() if k != "marqueurs_recit"}
    return ligne


def _retirer_politique(versions):
    """`versions` sans `politique` : obligatoire en 1.9 ; null (référence historique) ou {identifiant, empreinte, familles}."""
    _exiger(isinstance(versions, dict) and "politique" in versions, "versions.politique : champ obligatoire en 1.9")
    v = versions["politique"]
    _exiger(v is None or (isinstance(v, dict) and set(v) == CLES_POLITIQUE and isinstance(v["identifiant"], str)
                          and isinstance(v["empreinte"], str) and isinstance(v["familles"], list)),
            f"versions.politique : null ou {sorted(CLES_POLITIQUE)} attendu, obtenu {v!r}")
    return {k: x for k, x in versions.items() if k != "politique"}


def _retirer_temoins(preuve, ou):
    """La preuve sans `temoins`, `type_preuve` et `sans_lien_lexical`, obligatoires en 1.9."""
    ajouts = CLES_AJOUTEES_PAR_LA_1_9["preuve"]
    _exiger(isinstance(preuve, dict) and all(k in preuve for k in ajouts), f"{ou} : {ajouts} obligatoires en 1.9")
    _exiger(isinstance(preuve["temoins"], list) and all(isinstance(t, dict) for t in preuve["temoins"]), f"{ou}.temoins : liste d'objets attendue")
    _exiger(preuve["type_preuve"] is None or isinstance(preuve["type_preuve"], str), f"{ou}.type_preuve : null ou chaîne attendu")
    _bool(preuve, "sans_lien_lexical", ou)
    return {k: x for k, x in preuve.items() if k not in ajouts}


def _retirer_ajouts_1_9(ligne):
    """Vérifie les champs ajoutés par la 1.9 (présence et forme), puis rend la ligne sans eux (copie)."""
    ligne = copy.deepcopy(ligne)
    ligne["versions"] = _retirer_politique(ligne.get("versions"))
    for i, c in enumerate(ligne.get("codes") or []):
        usage = c.get("usage")
        _exiger(isinstance(usage, dict) and "sans_lien_lexical" in usage
                and (usage["sans_lien_lexical"] is None or isinstance(usage["sans_lien_lexical"], bool)),
                f"codes[{i}].usage.sans_lien_lexical : booléen ou null obligatoire en 1.9")
        del usage["sans_lien_lexical"]
        c["satisfaction"]["preuves"] = [_retirer_temoins(p, f"codes[{i}].satisfaction.preuves[{j}]")
                                        for j, p in enumerate(c["satisfaction"]["preuves"])]
    diagnostic = ligne.get("diagnostic")
    if isinstance(diagnostic, dict):
        for e in diagnostic.get("preuves_avant_interruption") or []:
            e["preuves"] = [_retirer_temoins(p, "diagnostic.preuves_avant_interruption") for p in e["preuves"]]
    return ligne


def _retirer_politique_1_10(versions):
    """La politique sans `strates`, `versions_attestees` ni `regime_identite` des familles, obligatoires en 1.10 ; null (référence
    historique) laissé tel quel."""
    _exiger(isinstance(versions, dict) and "politique" in versions, "versions.politique : champ obligatoire en 1.10")
    v = versions["politique"]
    if v is None:
        return versions
    _exiger(isinstance(v, dict) and isinstance(v.get("strates"), list) and isinstance(v.get("familles"), list)
            and isinstance(v.get("versions_attestees"), list)
            and all(isinstance(f, dict) and "regime_identite" in f for f in v["familles"]),
            f"versions.politique : strates, versions_attestees et familles[].regime_identite obligatoires en 1.10, obtenu {v!r}")
    familles = [{k: x for k, x in f.items() if k != "regime_identite"} for f in v["familles"]]
    return {**versions, "politique": {**{k: x for k, x in v.items() if k not in ("strates", "versions_attestees")}, "familles": familles}}


def _retirer_identites(preuve, ou):
    _exiger(isinstance(preuve, dict) and isinstance(preuve.get("identites"), list), f"{ou}.identites : liste obligatoire en 1.10")
    return {k: x for k, x in preuve.items() if k != "identites"}


def _retirer_ajouts_1_10(ligne):
    """Vérifie les champs ajoutés par la 1.10 (présence et forme), puis rend la ligne sans eux (copie)."""
    ligne = copy.deepcopy(ligne)
    ligne["versions"] = _retirer_politique_1_10(ligne.get("versions"))
    for i, c in enumerate(ligne.get("codes") or []):
        cat = c.get("categorie")
        _exiger(isinstance(cat, dict) and set(cat) == {"classe", "raison", "strate"} and cat["classe"] in CLASSES_DE_CATEGORIE,
                f"codes[{i}].categorie : {{classe, raison, strate}} obligatoire en 1.10, obtenu {cat!r}")
        del c["categorie"]
        _exiger("versions_libelle" in c and (c["versions_libelle"] is None or isinstance(c["versions_libelle"], list)),
                f"codes[{i}].versions_libelle : null ou liste, obligatoire en 1.10")
        del c["versions_libelle"]
        c["satisfaction"]["preuves"] = [_retirer_identites(p, f"codes[{i}].satisfaction.preuves[{j}]")
                                        for j, p in enumerate(c["satisfaction"]["preuves"])]
    diagnostic = ligne.get("diagnostic")
    if isinstance(diagnostic, dict):
        for e in diagnostic.get("preuves_avant_interruption") or []:
            e["preuves"] = [_retirer_identites(p, "diagnostic.preuves_avant_interruption") for p in e["preuves"]]
    return ligne


def _retirer_meme_sens(preuve, ou):
    _exiger(isinstance(preuve, dict) and isinstance(preuve.get("meme_sens_suppose"), list),
            f"{ou}.meme_sens_suppose : liste obligatoire en 1.11")
    return {k: x for k, x in preuve.items() if k != "meme_sens_suppose"}


def _retirer_ajouts_1_11(ligne):
    """Vérifie le champ ajouté par la 1.11 à chaque preuve (présence et forme), puis rend la ligne sans lui (copie)."""
    ligne = copy.deepcopy(ligne)
    for i, c in enumerate(ligne.get("codes") or []):
        c["satisfaction"]["preuves"] = [_retirer_meme_sens(p, f"codes[{i}].satisfaction.preuves[{j}]")
                                        for j, p in enumerate(c["satisfaction"]["preuves"])]
    diagnostic = ligne.get("diagnostic")
    if isinstance(diagnostic, dict):
        for e in diagnostic.get("preuves_avant_interruption") or []:
            e["preuves"] = [_retirer_meme_sens(p, "diagnostic.preuves_avant_interruption") for p in e["preuves"]]
    return ligne


def projeter_ligne(ligne, *, vue_couplee=False):
    """La ligne de sortie 1.3, 1.4, 1.5, 1.6, 1.7, 1.8, 1.9, 1.10 ou 1.11 (dict, tel que relu) -> la ligne 1.2 (nouveau dict ; l'argument n'est pas modifié). Voir le docstring du module."""
    _exiger(isinstance(ligne, dict) and ligne.get("protocole") in VERSIONS_PROJETABLES,
            f"protocole : {VERSIONS_PROJETABLES} attendu, obtenu {ligne.get('protocole') if isinstance(ligne, dict) else ligne!r}")
    if ligne["protocole"] == "1.11":
        ligne = {**_retirer_ajouts_1_11(ligne), "protocole": "1.10"}                                     # la 1.11 = la 1.10 + meme_sens_suppose
    if ligne["protocole"] == "1.10":
        ligne = {**_retirer_ajouts_1_10(ligne), "protocole": "1.9"}                                      # la 1.10 = la 1.9 + identité et catégories
    if ligne["protocole"] == "1.9":
        ligne = {**_retirer_ajouts_1_9(ligne), "protocole": "1.8"}                                       # la 1.9 = la 1.8 + politique et témoins
    if ligne["protocole"] == "1.8":
        ligne = {**ligne, "protocole": "1.7", "versions": _retirer_second_rang(ligne.get("versions"))}   # la 1.8 = la 1.7 + second_rang
    if ligne["protocole"] == "1.7":
        ligne = _retirer_ajouts_1_7(ligne)         # la 1.7 = la 1.6 + les rangs et versions.k_rangs : retirés, la ligne est une 1.6
        ligne["protocole"] = "1.6"
    if ligne["protocole"] == "1.6":
        ligne = {**ligne, "protocole": "1.5"}       # la 1.6 a la forme de la 1.5
    if ligne["protocole"] == "1.5":
        ligne = _retirer_ajouts_1_5(ligne)         # la 1.5 = la 1.4 + lecture + versions.marqueurs_recit : retirés, la ligne est une 1.4
        ligne["protocole"] = "1.4"
    if ligne["protocole"] == "1.4":
        ligne = _retirer_ajouts_1_4(ligne)         # la 1.4 = la 1.3 + declarations + figure : retirés, la ligne est une 1.3
        ligne["protocole"] = "1.3"
    _cles(ligne, CLES_DOCUMENT_1_3, "document")
    complet, complet_diag = _bool(ligne, "complet", "document"), _bool(ligne, "complet_diagnostic", "document")
    erreur, interruption, int_diag = ligne["erreur"], ligne["interruption"], ligne["interruption_diagnostique"]
    if interruption is not None:
        _cles(interruption, CLES_INTERRUPTION, "interruption")
        _exiger(interruption["cause"] in CAUSES, f"interruption.cause : {interruption['cause']!r}")
    _exiger((interruption is None) == complet or erreur is not None,
            "interruption : nulle si et seulement si le document est complet au sens décisionnel (§ 4)")
    p = copy.deepcopy(ligne)
    p["protocole"] = "1.2"
    p["qualification"] = retirer_phrase_1_3(ligne["qualification"])
    del p["complet_diagnostic"], p["interruption_diagnostique"]
    if erreur is not None:                                                 # une ligne en erreur : A-1, faux / null ; complet faux dans les deux protocoles
        _exiger(complet is False and complet_diag is False and int_diag is None and ligne["codes"] is None,
                "ligne en erreur : complet et complet_diagnostic faux, interruption_diagnostique null, codes null attendus (A-1)")
        return p
    if complet_diag:
        _exiger(int_diag is None, "interruption_diagnostique doit être null si complet_diagnostic est vrai")
    else:
        _cles(int_diag, CLES_INTERRUPTION_DIAGNOSTIQUE, "interruption_diagnostique")
        _exiger(int_diag["cause"] in CAUSES, f"interruption_diagnostique.cause : {int_diag['cause']!r}")
        _exiger(isinstance(int_diag["necessaires_interrompues"], int) and not isinstance(int_diag["necessaires_interrompues"], bool)
                and int_diag["necessaires_interrompues"] >= 0, "interruption_diagnostique.necessaires_interrompues : un entier >= 0")
        if not vue_couplee:
            raise ProjectionImpossible("document : complet_diagnostic faux : la 1.2 réelle n'est pas déductible (mode strict) ; vue_couplee=True pour la vue de la mesure")
    _exiger(isinstance(ligne["codes"], list), "codes : une liste est attendue pour un document sans erreur")
    p["codes"] = [_projeter_code(c, i, complet, complet_diag, vue_couplee) for i, c in enumerate(ligne["codes"])]
    p["complet"] = complet and complet_diag
    if complet and not complet_diag:                                       # incomplet au seul sens diagnostique : le document 1.2 est interrompu
        p["interruption"] = {"cause": int_diag["cause"], "phase": PHASE_NECESSAIRES_1_2}
        p["ecartes"] = None
        if isinstance(p["diagnostic"], dict):
            _exiger("sans_suffisante" in p["diagnostic"], "diagnostic : sans_suffisante attendu")
            p["diagnostic"]["sans_suffisante"] = None
    return p


def projeter_manifeste(m, *, vue_couplee=False):
    """Le manifeste 1.3, 1.4, 1.5, 1.6, 1.7, 1.8, 1.9, 1.10 ou 1.11 (dict) -> le manifeste 1.2 : protocole "1.2", sans `incomplets_diagnostiques` (ni, en 1.4, `documents_sans_description`),
    `incomplets` couplé (somme)."""
    _exiger(isinstance(m, dict) and m.get("protocole") in VERSIONS_PROJETABLES,
            f"manifeste : protocole {VERSIONS_PROJETABLES} attendu, obtenu {m.get('protocole') if isinstance(m, dict) else m!r}")
    if m["protocole"] == "1.11":
        m = {**m, "protocole": "1.10"}              # la 1.11 n'ajoute rien au manifeste
    if m["protocole"] == "1.10":
        comptes = m.get("codes_par_categorie")
        _exiger(isinstance(comptes, dict) and set(comptes) == CLASSES_DE_CATEGORIE
                and all(isinstance(v, int) and not isinstance(v, bool) and v >= 0 for v in comptes.values()),
                f"manifeste : codes_par_categorie : les quatre classes (entiers >= 0) attendues, obtenu {comptes!r}")
        m = {**{k: x for k, x in m.items() if k != "codes_par_categorie"}, "protocole": "1.9",
             "versions": _retirer_politique_1_10(m.get("versions"))}
    if m["protocole"] == "1.9":
        m = {**m, "protocole": "1.8", "versions": _retirer_politique(m.get("versions"))}
    if m["protocole"] == "1.8":
        m = {**m, "protocole": "1.7", "versions": _retirer_second_rang(m.get("versions"))}
    if m["protocole"] == "1.7":
        m = {**m, "protocole": "1.6", "versions": _retirer_k_rangs(m.get("versions"), erreur=False)}
    if m["protocole"] == "1.6":
        m = {**m, "protocole": "1.5"}               # la 1.6 a la forme de la 1.5
    if m["protocole"] == "1.5":
        pa = m.get("documents_par_ancrage")
        _exiger(isinstance(pa, dict) and set(pa) == {"requis", "par_construction"}
                and all(isinstance(v, int) and not isinstance(v, bool) and v >= 0 for v in pa.values()),
                f"manifeste : documents_par_ancrage : {{requis, par_construction}} (entiers >= 0) attendu, obtenu {pa!r}")
        m = {k: v for k, v in m.items() if k != "documents_par_ancrage"}    # la 1.5 = la 1.4 + ce champ : retiré, le manifeste est une 1.4
        if isinstance(m.get("versions"), dict) and "marqueurs_recit" in m["versions"]:
            m = {**m, "versions": {k: v for k, v in m["versions"].items() if k != "marqueurs_recit"}}
        m["protocole"] = "1.4"
    if m["protocole"] == "1.4":
        n = m.get("documents_sans_description")
        _exiger(isinstance(n, int) and not isinstance(n, bool) and 0 <= n <= m.get("documents", -1),
                f"manifeste : documents_sans_description : un entier entre 0 et documents attendu, obtenu {n!r}")
        _exiger(n == 0, f"manifeste : documents_sans_description = {n} : le lot contient des documents sans texte de figure, que la 1.2 ne sait pas dire "
                        "(leurs lignes n'ont pas de projection) ; le manifeste n'en a pas non plus (A2, A1-2)")
        m = {k: v for k, v in m.items() if k != "documents_sans_description"}     # la 1.4 = la 1.3 + ce champ : retiré, le manifeste est une 1.3
    else:
        _exiger("documents_sans_description" not in m, "manifeste 1.3 : documents_sans_description est un champ de la 1.4")
    _exiger(isinstance(m.get("incomplets_diagnostiques"), int) and not isinstance(m["incomplets_diagnostiques"], bool)
            and isinstance(m.get("incomplets"), int), "manifeste : incomplets et incomplets_diagnostiques sont des entiers")
    if m["incomplets_diagnostiques"] and not vue_couplee:
        raise ProjectionImpossible("manifeste : des documents incomplets au seul sens diagnostique : la 1.2 réelle n'est pas déductible (mode strict)")
    p = copy.deepcopy(m)
    p["protocole"] = "1.2"
    p["incomplets"] = m["incomplets"] + m["incomplets_diagnostiques"]
    del p["incomplets_diagnostiques"]
    return p


def serialiser_comme_la_commande(lignes):
    """Une liste de dicts -> le texte JSONL que la commande écrirait (une ligne par dict, saut de ligne final), par json_fixe_ecrire(width(0))
    (tests/serialiser_ligne_json.pl). Un échec du sérialiseur est une erreur."""
    entree = "".join(json.dumps(l, ensure_ascii=False, allow_nan=False) + "\n" for l in lignes)
    p = subprocess.run(["swipl", str(SERIALISEUR)], input=entree.encode("utf-8"), capture_output=True, cwd=RACINE,
                       env={"LANG": "C.UTF-8", "LC_ALL": "C.UTF-8", "PATH": __import__("os").environ["PATH"]})
    if p.returncode != 0:
        raise RuntimeError("tests/serialiser_ligne_json.pl : code %d : %s" % (p.returncode, p.stderr.decode("utf-8", "replace")[-500:]))
    return p.stdout.decode("utf-8")


def projeter_texte(texte, *, vue_couplee=False):
    """Un JSONL de sortie 1.3 -> le JSONL de la projection 1.2, sérialisé comme la commande (voir le module)."""
    lignes = [json.loads(l) for l in texte.splitlines()]
    return serialiser_comme_la_commande([projeter_ligne(l, vue_couplee=vue_couplee) for l in lignes])
