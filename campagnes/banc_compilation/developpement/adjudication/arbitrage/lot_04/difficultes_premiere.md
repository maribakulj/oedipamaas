# Lot 04, lecture première de l'arbitre A4 : difficultés

Ce fichier accompagne le premier temps (GUIDE_ADJUDICATION.md, § 3). Les 42 fiches sont dans `premiere/<id>.json`
(`annotateur` : `A4-premiere`, `version_guide` 2.1). Elles ont été écrites d'après la feuille seule, le guide v2.1,
l'errata et le journal des règles R-1 à R-18. Le journal est figé ; son empreinte a été vérifiée avant la lecture
(sha256 12b8b2da…a595).

Validation : les 42 fiches passent le schéma 2.1 (jsonschema, Draft 2020-12, `python3 -I`), les contrôles croisés du
§ 10 et R-F1. Le validateur est dans le brouillon de l'arbitre (`arbitre_A4/valider.py`). Ses contrôles : sous-chaînes,
identifiants et références, `choix`, D8 et D9, `type` sur un référent, concepts déclarés, syntaxe de `q_ref` (§ 7.1),
règle fixe du § 7.2, R-F1.

Aucune escalade bloquante. Aucune clé `cle_nom` refusée (E-3) dans ce lot.

## 1. Les critères généraux adoptés, que ni le guide ni le journal ne donnent

- **G1. « ; » ou « , » entre deux propositions.** Un « ; » qui sépare deux propositions à verbe, ou deux groupes de
  même rang décrivant deux parties d'une même scène, est relevé en D1 (« deux verbes »), fonction `autre`
  (conjonction). C'est le cas de ab15a4a3, 55315fd9 et ef818e19. En revanche, une proposition qui explique la
  précédente est une apposition, sans D1 (ab15a4a3, dans le contenu du décret). Un « ; » placé devant une partie
  facultative n'est pas un D1 non plus (08129883, 3f6fc71d, 21af68af, 57969c0e, 1039b8cf). Le guide ne cite que des
  mots comme termes.
- **G2. « en » de cadre ou d'état.** Dans « en prière » et « en plein air », « en » n'est pas un D5. C'est l'extension
  du non-déclencheur « cadre de lieu sans verbe » (§ 2.1) à un cadre d'état (d93fef28, 7d72bd0b).
- **G3. Le contenu d'un verbe de parole.** Les cas visés sont « annonce de », « demander le chemin » et une citation
  entre guillemets. Le contenu est un référent `concept`, de rôle `theme` (5.6, R-13). Il prend un type composé quand
  il tient en une partie (4b2c07ad, fd3cc35a, 4386ae04), et plusieurs référents `concept` quand il en a plusieurs
  (ab15a4a3). Pour 4386ae04, ce critère passe avant R-7 (patient).
- **G4. La tête élidée d'un complément coordonné.** Les cas sont « dieu de la guerre et du tonnerre » et « soins
  relatifs à la religion et au bien-être physique ». On relève un D1 sur tout le groupe, plus un D13 `tete_elidee` sur
  le second terme, sur le modèle de 45C14(LANCE) (7327abb5, 83de8c34).
- **G5. Un lieu qui situe une scène à plusieurs figures.** La relation part de l'événement : le 5.6 dit « la figure ou
  la scène qu'il situe », et R-3 ne dit pas de quelle figure elle partirait (ddb3a703). « au genou » part lui aussi de
  l'événement, sans appartenance non dite (51184852). Une seule figure : la relation part de la figure (R-3).
- **G6. « types de X ».** Ce « de » classe X ; ce n'est pas une possession. Pas de D4 (940661ef).
- **G7. Deux prépositions de temps coordonnées.** Pour « avant et après », on relève un D1. L'énumération est exclue
  par R-9, qui ne la permet qu'entre des groupes nominaux. La fonction est donc `autre`, avec une disjonction qu'imposent
  les enfants (e4b31cf7). Le guide n'a pas d'élément pour un rapport de temps hors d'un récit ; l'élément est `autre`.
- **G8. Un numéral multiplicateur.** « sept fois plus » est relevé en D12 sans précision : aucune des trois ne
  convient. Le degré est écrit dans un élément `autre` (ef818e19).
- **G9. Un intervalle.** « December - March » n'est pas un D1. Il s'écrit dans un élément `autre` (bf5c262e).
- **G10. Les lemmes.**
  - Un adjectif prend le masculin singulier (`lex:humain`, `lex:idéal`, `lex:original`) : R-1 exclut les adjectifs
    sans dire leur forme.
  - Un participe d'état garde sa forme de participe (`lex:tenu`, `lex:courbé`, `lex:added`, `lex:divided`).
  - Un verbe pronominal garde son pronom (`lex:se_promener`, `lex:s_abattre`).
- **G11. Une propriété qui qualifie le genre.** « représentation allégorique » : la propriété porte sur l'élément
  `genre`. Le langage ne peut pas la dire : limite `autre` (4812c851).

## 2. Les unités en difficulté (une phrase chacune)

- **4812c851 (31A140 fr).** Le D7 est relevé sans contre-indice, et « allégorique » est écrit en propriété du genre.
  Une lecture où « allégorique » est une personnification (L9, l'enfant « Bellezza feminile ») n'a pas été retenue,
  faute de ce qui serait symbolisé.
- **ab15a4a3 (71E5284 en).** C'est l'unité la plus incertaine : D1 `autre` sur le « ; » (G1), contenu du décret en
  trois concepts (G3, qui étend R-13), D4 et D1 `autre` dans ce contenu.
- **d7155901 (31A26252 fr).** « debout » est écrit comme un événement (R-3, figure non dite). La station sur une jambe
  est marquée non distinctive, alors que le parent français dit « sur un pied » (l'anglais dit « on one leg »).
- **0a682fc2 (41AA196 fr).** On hésite entre `categorie` et `contexte_restrictif` pour « architecture civique :
  intérieur » : Φ est le même, et « intérieur » est un type sur la caverne.
- **d93fef28 (11Q21 fr).** « une personne » (en « one person ») n'est pas pris pour un numéral (hors de la liste du
  4.6). La lecture « une seule personne » (L8) n'est pas écrite, faute d'un « seul » dit.
- **55315fd9 (73DD652 en).** Le « ; » est relevé en D1 `autre` (G1), et « following the crucifixion » en
  `source_texte` (3.10). La lecture « épithète d'un ensemble » de « the three crosses » est écartée par le libellé et le
  parent qualifié, une exclusion discutable.
- **a2733b49 (46C285 fr).** Le marquage suit le parent français seul. Le navire est une différence, alors que le parent
  anglais dit « ~ ship ».
- **08129883 (11H(PETER NOLASCO) en).** Le D4 « co-founder of the Mercedarians » est relevé. Le français dit « de
  l'ordre » : si c'est une institution, il n'y a ni D4 ni `distincts`.
- **fc6fd799 (92D19219 fr).** Le conte est désigné par son titre (D6 `titre_d_oeuvre`), alors que le guide ne prévoit
  le titre qu'au nom de la notation. L'autre voie (D1 coprésence `designation_d_episode`, 3.3) est écartée par les
  sœurs, une exclusion discutable.
- **bf5c262e (23H321 en).**
  - « other » n'est pas relatif aux sœurs : le parent porte déjà la marque.
  - Le numéral de la parenthèse est une épithète d'ensemble (l'autre précision est écartée par les sœurs).
  - Tous les éléments sont non figurés.
  - Confiance basse.
- **3f6fc71d (11HH(BRIDGET)6 en).** « Order of Bri(d)gettines » est lu comme une apposition (3.7). « female » est
  marqué non distinctif par « widow » et « foundress », « saint » par les sœurs. Il n'y a qu'un parent (cf. E-6).
- **ef818e19 (71P133 fr).** L'ambiguïté est intrinsèque : « les trois Hébreux », nombre figuré ou nom du groupe (4.6).
  « sept fois » est sans précision (G8), et « Hébreux » est un nom de groupe (5.3).
- **e4b31cf7 (47F fr).** Rien de figuré n'est dit. Le guide n'a pas d'élément pour « avant / après » hors d'un récit
  (G7).
- **57969c0e (11H(BERNARDINO)33 fr).** L'ambiguïté est intrinsèque : union ou conjonction des deux aspects (un
  participe et un nom ; R-9 exclut l'énumération, d'où `autre`). Les sœurs ne donnent qu'un indice.
- **fd3cc35a (71W64(Job 41) en).** La citation est écrite en contenu `concept`, de type composé (G3) ; Léviathan n'est
  pas figuré.
- **4b2c07ad (71F311 fr).** Les mots-clés donnent « femme de Manoah » entier (5.2, un seul type), mais le 3.7 écrit la
  parenté par une relation. Le 3.7 est suivi.
- **ddb3a703 (73B3 en), à signaler à l'orchestrateur.** L'enfant 73B31 (« circumcision of the Christ-child by Mary »)
  relève de la notation sans prêtre. Par le 8.2, il rendrait trop étroite toute lecture fidèle au libellé (« by the
  priest »). Φ est gardé tel que le libellé le dit. C'est un conflit interne à la feuille (la hiérarchie Iconclass),
  non un défaut du guide.
- **51184852 (92L72168 fr), à signaler à l'orchestrateur.** Le libellé français du parent 92L7216, « (histoire de)
  Chiron - attributs », ne correspond pas à l'anglais, « suffering, misfortune of Chiron ». C'est un défaut de la
  ressource, de même nature que E-4 et E-7 ; le marquage et le contexte suivent l'anglais. Deux autres choix sont
  discutables : la flèche, complément d'agent du passif, est écrite agent (règle du 5.6) plutôt qu'instrument ; les
  centaures sont `co_agent` (L5, plus forte).
- **4386ae04 (46C5131 fr).** Le chemin est écrit en contenu `concept`, de rôle `theme` (G3), et non en patient (R-7).
- **2a3babdf (96B71 fr).** Le siège est marqué comme différence : le parent coordonne le siège et le retour, que se
  partagent les deux sœurs. Lire cette coordination comme une implication donnerait l'inverse.
- **940661ef (92L314 fr).** « types de » ne fait pas de D4 (G6) ; « types » n'est pas écrit comme une condition de
  l'image.
