# Consigne R-B, phase 1 : annotation ouverte et aveugle (version 0.2, 22/12, après le pilote ; la 0.1 est gardée)

Protocole : `docs/mesures/PROTOCOLE_C5_SUIVANTE_RAPPEL.md`, § 10.2. Cette phase construit, sans aucune sortie de moteur,
la liste des notations Iconclass qu'une description justifie. Elle sert de référence au rappel et à la validité
sémantique ; elle ne se modifie jamais d'après le moteur.

## Question

Pour chaque texte : **quelles notations Iconclass la description justifie-t-elle d'attribuer à l'œuvre décrite ?**
D'après le **texte seul** : ce que le texte met dans l'image (ou dans l'objet), non ce que vous savez de l'œuvre, de son
auteur ou de son sujet habituel.

## Règles

1. **Le texte seul.** Une notation est justifiée si le texte dit, explicitement ou par une désignation sans ambiguïté
   (« saint Jérôme dans le désert », « une Annonciation »), que ce contenu est représenté. Une conjecture du texte
   (« peut-être », « sans doute ») donne `certitude: faible`. Le titre compte comme du texte, mais marquez `source: titre`
   quand la notation ne repose que sur lui.
2. **La notation la plus précise justifiée**, pas ses ancêtres : si le texte justifie `25F23(LION)`, n'ajoutez pas `25F23`
   ni `25F`. Si le texte ne justifie qu'un niveau général (« un animal »), donnez ce niveau.
3. **Une notation par contenu distinct.** Plusieurs personnages, objets, actions ou lieux donnent plusieurs notations.
   Ne doublez pas un même contenu par deux branches voisines ; si deux notations conviennent également, donnez les deux et
   écrivez `alternative_de` sur la seconde.
4. **Noms et clés.** Les notations à nom entre parenthèses (`11H(JEROME)`, `61B2(...)`) sont attendues quand le texte nomme
   la personne ou le lieu. Les clés (`+`) ne sont données que si le texte les justifie clairement ; elles sont facultatives.
5. **Pas d'invention de notation.** Toute notation doit exister dans Iconclass : vérifiez-la avec l'outil de recherche
   fourni (`chercher_iconclass`). Ne construisez pas une notation par analogie.
6. **Hors de l'image.** Matériau, technique, dimensions, provenance, histoire de l'objet, fonction non représentée : pas de
   notation, sauf si Iconclass a une notation pour un contenu représenté que le texte décrit.
7. **Aucun moteur, aucun autre annotateur, aucune sortie d'Oedipamaas.** Ne cherchez pas les résultats d'une campagne.
8. **La nature de l'objet n'est pas une notation.** Lettre, service à thé, papier peint, rouleau, vase : le type de
   l'objet décrit n'est pas annoté. Ce qui est représenté **sur** l'objet l'est. Un objet n'est annoté que s'il est
   représenté dans une image (une lettre peinte dans un tableau, par exemple).
9. **Scène narrative et motifs.** Quand le texte désigne une scène qui a sa notation (une histoire biblique ou
   mythologique, par exemple), donnez cette notation. Ajoutez une notation générique (un cheval, une épée, la nudité) seulement
   si le texte mentionne cet élément comme un élément distinct de l'image. N'ajoutez pas ce que la notation narrative
   contient déjà par définition.
10. **Ancêtres et doublons.** La règle 2 n'exclut que les ancêtres d'une notation déjà donnée. Une notation d'une autre
    branche qui porte le même contenu est un doublon (règle 3) : donnez la plus précise, l'autre en `alternative_de`.
11. **Rattachement approché.** S'il n'existe pas de nœud exact, prenez le nœud existant le plus proche et marquez
    `rattachement: approche` ; sinon `rattachement: exact`. Un nom entre parenthèses absent des listes est admis quand la
    forme générique `(...)` existe (« nom libre »). Il est alors marqué `approche` s'il y a un doute sur l'orthographe
    usuelle.
12. **Détails.** Posture, geste, vêtement, parenté : à annoter quand le texte les décrit comme visibles et qu'Iconclass
    a une notation pour eux, sans chercher l'exhaustivité au-delà de ce que le texte affirme.
13. **Vide permis.** Un texte qui ne décrit aucun contenu iconographique reçoit une liste vide et une remarque.

## Sortie, une ligne JSON par notation (fichier `phase1_<annotateur>.jsonl`)

    {"id_texte": "...", "notation": "...", "libelle": "<libellé Iconclass>", "extrait": "<mots du texte qui la justifient>",
     "certitude": "forte|faible", "rattachement": "exact|approche", "source": "description|titre",
     "alternative_de": null, "remarque": ""}

Pour un texte sans notation : une ligne `{"id_texte": "...", "notation": null, "remarque": "..."}`. Notez dans
`journal_<annotateur>.md` les difficultés de consigne et le temps passé par texte.

## Adjudication

Deux annotateurs indépendants, puis une adjudication aveugle (première lecture scellée, F-22 b). Les notations d'un seul
annotateur sont adjugées ; l'adjudicateur peut retenir, retirer ou préciser, jamais ajouter une notation que le texte ne
justifie pas.
