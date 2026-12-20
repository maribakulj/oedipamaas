"""Étape 4 : consignes remises à l'annotateur humain (§ 5.0, § 5.1, § 5.5 et § 3.3) ; elles sont celles, gelées, de chaque campagne.

    python3 -I 04_consignes.py SRC_P1 SRC_C5 OUT

Chaque consigne = un cadre de remise (règles communes du § 5.0, forme de la feuille TSV) + le texte de la consigne GELÉE des
agents reproduit MOT POUR MOT, après vérification de son empreinte (§ 5, rappel). Le cadre ne change pas le sens de la
question et n'oriente aucune réponse. Aucun résultat, aucune strate, aucun avis d'agent n'y figure (§ 3.1).

Consignes gelées utilisées :
  P1 : campagne/annot/{A,B}/CONSIGNES_P1.md (identiques ; vérifié) = « Partie commune » et « Jugement 1 » de CONSIGNES.md.
  c5 : PROTOCOLE.md du 14/12, bloc « Question et réponses », repris mot pour mot par la campagne du 19/12 (en-têtes de
       feuilles/fr.json et en.json) : l'égalité est vérifiée ligne à ligne, l'arrêt est immédiat sinon.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cah_commun as C
import cah_sources as S

REGLES_COMMUNES = """## Règles communes (§ 5.0 de la spécification de contre-annotation)

1. Vous jugez chaque élément **seul(e)**, sans moteur, sans autre annotateur, sans chercher ce que d'autres ont jugé.
2. @@REGLE2@@
3. `indecidable` : la consigne ne permet pas de trancher (ambigu, deux lectures, trop vague). La case `ne_sait_pas` (0 ou 1)
   signifie autre chose : vous n'avez pas pu juger vous-même (mot inconnu, notation obscure, texte mal lu). Ne mettez pas
   `indecidable` pour un défaut de connaissance. Si vous cochez `ne_sait_pas` (valeur 1), la colonne `reponse` peut rester vide
   ou recevoir votre meilleure lecture.
4. Pas d'outil de traduction automatique ni de modèle de langue pour juger.
5. Vous ne corrigez pas la consigne : si elle vous gêne, répondez au mieux et écrivez la gêne dans `remarque`.
6. Séances de 90 minutes au plus, avec pause. Notez l'heure de début et de fin de chaque lot (`debut`, `fin`).
7. Vous ne connaissez pas les résultats de la campagne ; ne les cherchez pas.
8. Le lot « pilote » (10 éléments) sert à vous familiariser avec la feuille et la consigne ; ses réponses ne sont pas gardées pour
   la mesure.
9. Un même élément peut vous être présenté plus d'une fois, dans des lots différents. Jugez-le chaque fois comme s'il était
   nouveau, sans chercher à retrouver votre réponse précédente.
"""

REGLE2_P1 = ("Vous répondez à la question posée avec l'une des trois étiquettes de la consigne (`oui`, `non`, `indecidable`) ; pour un "
             "`non`, avec un motif de la liste fermée.")
REGLE2_C5 = "Vous répondez à la question posée avec l'une des trois étiquettes de la consigne (`juste`, `fausse`, `indecidable`)."

FORME_FEUILLE_COMMUNE = """- Remplissez uniquement les colonnes de réponse ; ne modifiez aucune autre colonne ni l'ordre des lignes.
- `ne_sait_pas` : 0 ou 1 (vide = 0). `annotateur` : votre code d'annotateur (donné avec la feuille), jamais votre nom.
- `debut`, `fin` : date et heure au format AAAA-MM-JJThh:mm (facultatif si l'outil les enregistre).
- `remarque` : texte libre, sans tabulation ni saut de ligne. La consigne gelée demande une justification d'une ligne : ici elle
  s'écrit dans `remarque`. Elle est **obligatoire** pour `indecidable` (dire ce qui manque), pour tout doute (écrire « doute » et la
  raison, comme le demande la consigne gelée) et pour toute gêne causée par la consigne ; elle est facultative autrement.
"""


def cadre_p1(emp_gel):
    return """# Consigne remise à l'annotateur : contre-annotation P1 (couple lemme français × sens)

> Préparation du 20/12 (version 2). **Aucun élément n'a été annoté par un humain à ce jour.** Ce document accompagne les feuilles
> `P1_*.tsv`. La justesse des étiquettes des agents reste **non mesurée** tant que cette contre-annotation n'est pas faite.

## Ce que vous faites

Pour chaque ligne de la feuille, vous répondez à la question : **« Le mot français donné a-t-il ce sens, dans cette catégorie
grammaticale ? »** Les réponses sont `oui`, `non` ou `indecidable` ; pour un `non`, un motif de la liste fermée de la consigne.
Vous n'avez rien d'autre que ce qui figure sur la ligne : lemme français, catégorie, lemmes anglais du sens, glose, et la ligne
« hyperonyme » ou « sens voisin » telle que la consigne gelée la décrit.

""" + REGLES_COMMUNES.replace("@@REGLE2@@", REGLE2_P1) + """
## Ressources

Aucune : ni dictionnaire, ni ressource lexicale, ni moteur de recherche, ni autre fichier que votre feuille (consigne gelée, partie
« Ce que tu ne fais pas »).

## La feuille TSV

Colonnes fournies (ne pas modifier) : `id_feuille`, `lemme_fr`, `categorie`, `synset_glose`, `synset_lemmes` (lemmes anglais du
sens), `synset_relation` (ligne « hyperonyme » ou « sens voisin » de la feuille gelée).

Colonnes à remplir :
- `reponse` : `oui`, `non` ou `indecidable` ;
- `motif` : seulement si `reponse` vaut `non`, un des codes `autre_sens`, `sens_voisin`, `autre_categorie`, `autre_casse`,
  `mot_absent`, `autre` (définitions dans la consigne gelée ci-dessous ; pour `autre`, préciser dans `remarque`) ;
- `ne_sait_pas`, `remarque`, `annotateur`, `debut`, `fin`.

""" + FORME_FEUILLE_COMMUNE + """
## Consigne gelée des agents (reproduction littérale)

Le texte ci-dessous est celui que les agents ont reçu (fichier `CONSIGNES_P1.md` de la campagne P1, empreinte SHA-256
`%s`). Il s'adresse à « tu » et parle d'un « fichier JSON » : pour vous, la forme de la réponse est celle de la feuille TSV
décrite plus haut ; la section « Format de réponse » du texte gelé ne s'applique pas à la forme, mais ses règles de fond
s'appliquent. Les exemples du texte gelé ne sont pas des éléments à juger.

<!-- DEBUT DE LA CONSIGNE GELEE -->
""" % emp_gel


def cadre_c5(emp_gel, emp_proto):
    return """# Consigne remise à l'annotateur : contre-annotation c5 (précision du codage libre : couple texte × notation Iconclass)

> Préparation du 20/12 (version 2). **Aucun élément n'a été annoté par un humain à ce jour.** Ce document accompagne les feuilles
> `C5_*.tsv`. La justesse des étiquettes des agents reste **non mesurée** tant que cette contre-annotation n'est pas faite.

## Ce que vous faites

Pour chaque ligne de la feuille, vous répondez à la question : **« La description justifie-t-elle d'attribuer cette notation à
l'œuvre décrite ? »** d'après le **texte seul** : ce que le texte met dans l'image, et non ce que vous savez de l'œuvre. Les
réponses sont `juste`, `fausse` ou `indecidable` (définitions dans le texte gelé ci-dessous). Sur chaque ligne figurent le
texte entier de la description (dans sa langue d'origine, français ou anglais), la notation Iconclass, son libellé (en français
puis en anglais pour un texte français ; en anglais pour un texte anglais) et les libellés de ses ancêtres, de la racine au
parent.

""" + REGLES_COMMUNES.replace("@@REGLE2@@", REGLE2_C5) + """
## Ressources

Vous jugez d'après ce qui figure sur la ligne (texte, notation, libellé, libellés des ancêtres), comme les annotateurs du protocole
gelé, qui ne voyaient rien d'autre.

## La feuille TSV

Colonnes fournies (ne pas modifier) : `id_feuille`, `langue` (langue du texte), `texte`, `notation`, `libelle`,
`libelles_ancetres` (de la racine au parent, séparés par « > »).

Colonnes à remplir :
- `reponse` : `juste`, `fausse` ou `indecidable` ;
- `specificite` : **seulement si `reponse` vaut `juste`** (obligatoire alors), la marque de spécificité demandée par le texte gelé :
  `adequate`, ou `trop_generale` si le code est juste mais qu'un code plus précis serait attendu ; vide pour toute autre réponse ;
- `ne_sait_pas`, `remarque`, `annotateur`, `debut`, `fin`.

""" + FORME_FEUILLE_COMMUNE + """- La justification d'une ligne que le texte gelé demande pour toute réponse s'écrit dans `remarque`, comme indiqué ci-dessus ; la marque de
  spécificité a sa propre colonne (`specificite`).

## Consigne gelée des agents (reproduction littérale)

Le texte ci-dessous est le bloc « Question et réponses » du protocole c5 du 14/12 (`PROTOCOLE.md`), repris mot pour mot en tête des feuilles
de la campagne du 19/12 (empreinte SHA-256 du fichier entier
`%s`, du bloc reproduit `%s`), que reproduisaient aussi les en-têtes des feuilles des agents. Les réponses « accompagnées d'une
justification d'une ligne » et « d'une marque de spécificité » se remplissent dans les colonnes `remarque` et `specificite`, comme indiqué plus haut.

<!-- DEBUT DE LA CONSIGNE GELEE -->
""" % (emp_proto, emp_gel)


def lignes_utiles(texte):
    return [l for l in texte.split("\n") if l.strip() != ""]


def verifier_entetes_c5(src_c5, bloc):
    """La consigne c5 du 19/12 (en-têtes de feuilles/fr.json et en.json) reprend le bloc du protocole du 14/12 mot pour mot."""
    import json
    attendu = None
    for lg in ("fr", "en"):
        f = json.load(open(os.path.join(src_c5, "feuilles", "%s.json" % lg), encoding="utf-8"))
        rec = ["## Question et réponses", f["question"]] + f["table_des_reponses"] + f["accompagnement_des_reponses"]
        if attendu is None:
            attendu = rec
        if rec != attendu:
            sys.exit("ARRÊT : les en-têtes fr et en du 19/12 diffèrent")
        if lignes_utiles(bloc) != rec:
            sys.exit("ARRÊT : le bloc du protocole du 14/12 diffère de l'en-tête des feuilles du 19/12 (consigne non identique)")
    return C.sha256_octets("\n".join(attendu).encode("utf-8"))


def main(src_p1, src_c5, out):
    base = os.path.join(src_p1, S.P1_REL, "annot")
    a = open(os.path.join(base, "A", "CONSIGNES_P1.md"), encoding="utf-8", newline="").read()
    b = open(os.path.join(base, "B", "CONSIGNES_P1.md"), encoding="utf-8", newline="").read()
    if a != b:
        sys.exit("ARRÊT : les deux exemplaires gelés de la consigne P1 diffèrent")
    emp_p1 = C.sha256_octets(a.encode("utf-8"))
    texte_p1 = cadre_p1(emp_p1) + a + "<!-- FIN DE LA CONSIGNE GELEE -->\n"
    C.ecrire_texte(os.path.join(out, "consignes", "CONSIGNE_P1.md"), texte_p1)

    chemin = os.path.join(src_p1, S.C5_1412_REL, "PROTOCOLE.md")
    proto_octets = open(chemin, "rb").read()
    proto = proto_octets.decode("utf-8").split("\n")
    i0 = proto.index("## Question et réponses")
    i1 = proto.index("## Annotation et adjudication")
    bloc = "\n".join(proto[i0:i1]).rstrip("\n")
    emp_entete = verifier_entetes_c5(src_c5, bloc)
    emp_bloc = C.sha256_octets(bloc.encode("utf-8"))
    texte_c5 = cadre_c5(emp_bloc, C.sha256_octets(proto_octets)) + bloc + "\n<!-- FIN DE LA CONSIGNE GELEE -->\n"
    C.ecrire_texte(os.path.join(out, "consignes", "CONSIGNE_C5.md"), texte_c5)
    C.ecrire_json(os.path.join(out, "tirage", "empreintes_consignes_gelees.json"), {
        "P1": {"fichier": S.P1_REL + "/annot/A/CONSIGNES_P1.md", "sha256": emp_p1, "identique_a": S.P1_REL + "/annot/B/CONSIGNES_P1.md"},
        "C5": {"fichier": S.C5_1412_REL + "/PROTOCOLE.md", "sha256_fichier": C.sha256_octets(proto_octets), "bloc_reproduit": "## Question et réponses",
               "sha256_bloc": emp_bloc, "verifie_egal_a": "c5_ablations/feuilles/{fr,en}.json (question, table_des_reponses, accompagnement_des_reponses)",
               "sha256_lignes_entete_19_12": emp_entete}})
    print("consignes écrites")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2], sys.argv[3])
