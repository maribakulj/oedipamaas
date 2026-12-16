# Lot 09 : difficultés de la lecture première (arbitre A9)

Premier temps seulement (GUIDE_ADJUDICATION § 3). 47 fiches dans `premiere/`, `annotateur` : `A9-premiere`,
`version_guide` : 2.1. Toutes passent le schéma (Draft 2020-12), les contrôles croisés du § 10 et R-F1 (validateur
de l'arbitre, dans son brouillon). Rien n'est scellé : le coordinateur scelle.

Bilan : confiance haute 5, moyenne 32, basse 10 ; une seule unité intrinsèquement ambiguë (67a93ab6) ; lectures :
26 équivalentes, 2 seulement plus fortes, 20 non représentables.

## 1. Unités en difficulté (confiance basse)

| unité | notation | difficulté |
|---|---|---|
| 48877fa4 | 94L4114 (fr) | « où ils avaient voulu immoler le héros » : le guide ne règle pas l'intention ; j'en fais un contenu non figuré (R-13 étendu à « vouloir »), sans D2. |
| 05eb695f | 98B(BRUTUS, L.J.)68 (fr) | Clé « BRUTUS, L.J. » refusée par le motif (E-3), écrite « BRUTUS L.J. » ; le lien « dans un combat singulier » entre deux événements, écrit par R-31, rend la lecture non représentable. |
| 3fef24e5 | 11H(ALL SAINTS)69 (fr) | Base longue (apposition, liste avec « etc. », « tous ») ; le corps « du saint » relié au groupe nommé sans distincts. |
| 67a93ab6 | 23R31 (en) | « the first 12 hours » : cardinalité figurée ou ensemble connu, aucune source ne tranche (4.6) : deux lectures. |
| 20045593 | 33C3211 (fr) | Trois désignations synonymes (mots-clés) dont la première est une scène : union de trois types composés sur un même événement (5.2, « sans autre condition »), la structure interne est perdue. |
| bd13671c | 12F92(SAECULARES LUDI) (en) | « in honour of Pluto and Proserpina » : les dieux honorés sont-ils figurés (but, R-25) ? Gardés en individus nommés. |
| 50737c2e | 73F2921 (en) | « story of » suivi d'un événement, non d'une figure : R-19 appliquée par analogie. |
| d31ad6b9 | 92L7213 (fr) | Défaut de ressource connu (E-7) : l'anglais ne dit pas la même chose et les libellés français des sœurs sont décalés ; le libellé français est jugé tel quel. |
| c93bd9f0 | 92G47 (en) | « specific aspects, allegorical aspects, as patron of » : disjonction entre le theme et le rôle de patron. |
| 04ef077b | 95B(POLYXENA)7 (en) | Même cas que 92G47 ; parent français fautif (« Scylla », E-7), non retenu. |

## 2. Critères généraux adoptés, que ni le guide ni le journal ne donnent

- **G1. Le « ; » entre une proposition et un groupe nominal** n'est pas un D1 (nature différente, 2.1). Les deux
  parties sont conjointes dans Φ. Unités : aaddae0a, 52108caf.
- **G2. Une coordination de verbes ou de participes d'un même sujet** est un D1 de fonction `autre`, en conjonction ;
  l'énumération est écartée par R-9. Unités : 4e45f1f3, e8eafe27, 0eba78b9. Même fonction pour deux compléments
  coordonnés d'un même nom (« god of war and thunder », 5139a0e0).
- **G3. Plusieurs verbes coordonnés qui ont les mêmes participants** donnent un seul D2, du premier participant au
  dernier verbe (4e45f1f3).
- **G4. La cause.**
  - Entre deux événements (« mort … causée par absorption … »), elle s'écrit par un élément `autre` (R-31 étendu à la
    cause) : 69719534.
  - Vers un objet (« causée par objets empoisonnés »), elle s'écrit par une relation `lex:causé_par` (5.2) :
    1e32f244.
- **G5. Le complément infinitif d'un verbe de volonté** (« avaient voulu immoler ») est un contenu non figuré (R-13
  étendu) : 48877fa4.
- **G6. « condamner » après un parent de prédication** est un acte de parole (R-27) : 9b318650.
- **G7. Un nom d'action réciproque** (« réconciliation de X et Y », « fight between X and Y ») suit le 3.5 : deux
  agents, un élément `autre` (L5) et une lecture seulement plus forte (rôles croisés). Unités : aaddae0a, 73443919 ;
  05eb695f pour « se tuent mutuellement ».
- **G8. Un enfant qui contredit le libellé n'exclut rien** (pratique E-8). Unités :
  - 69719534 et 1e32f244 : enfants EE « mort incertaine » ;
  - 73443919 : folie et suicide d'Ajax ;
  - 687390bf : rançon de Chryséis.
- **G9. Une rubrique « R ~ X - aspect »** d'une notation à nom donne le theme de R-28, et l'aspect après le tiret est
  un événement conjoint (df168233).
- **G10. « specific aspects, allegorical aspects, as patron of ».** C'est une disjonction entre le theme des rubriques
  et le type `patron` : l'enfant « triumph » exclut un patron conjoint. Unités : c93bd9f0, 04ef077b.
- **G11. La sorte.**
  - `concept` pour « antiquité classique » dans le gabarit 98B, comme la fiche exemplaire (conflit O-16 avec R-25) :
    9610e15d.
  - `concept` pour l'Ancien et le Nouveau Testament, comme F5 : 274c2f80, a5b6e791, f4872298.
  - Ailleurs, R-25 à la lettre : « war », « thunder » en `individu`, « saisons » en `entite` (5139a0e0, dd2652bc).
- **G12. Le marquage.**
  - Une inclusion analytique compte comme implication : « empereur » du parent implique le générique « personnage »
    (9610e15d).
  - Un parent qui nomme un épisode comme borne d'une suite (« from the quarrel about Briseis to the death of
    Patroclus ») ne l'implique pas (R-32 par analogie) : 687390bf.
- **G13. Les ordres religieux** sont des noms de groupe, selon le 5.3 (majuscule dans les deux langues, sans article
  indéfini) : PREMONTRES, FRIARS MINOR / FRANCISCANS, MERCEDARIANS.
  - « l'ordre des X », « the Order of X » : une apposition, un seul référent, avec un élément type `ordre`.
  - « founder of the Mercedarians » : of + groupe de figures, donc un D4.
  - Unités : 3adb2f05, 6efe058e, 7a403d0c.
- **G14. Une clé de notation avec une virgule** (« BRUTUS, L.J. ») perd la virgule (« BRUTUS L.J. »), selon E-3 ; avec
  « & », R-2 (GOG ; MAGOG). Unités : 05eb695f, f4872298.
- **G15. La portée d'un adjectif placé après le dernier terme coordonné.**
  - Il est commun aux termes quand l'autre langue le place avant le premier (« miraculous activities and events »,
    df168233).
  - Sinon il reste dans le dernier terme (« transaction, opération monétaire », ef9bb669).
- **G16. « in exile »** est un nom d'état, écrit comme un événement dont la figure est patiente (bde52d5d) ;
  **« in honour of »** est une relation (R-35) : bd13671c.
- **G17. « designation_d_episode »** est appliqué à la lettre du 3.3, seulement quand le parent est une « histoire »
  (4e45f1f3). Sinon, `copresence` : 48877fa4, 73443919, aaddae0a.

## 3. Défauts de ressource relevés (sans effet sur les fiches)

- **11H(JOHN)4**, sœur dans la feuille ff1dcede. Le libellé français est « autres métamorphoses de femmes (avec NOM)
  en eau, air ou un autre élément (+ variante) », sans rapport avec l'anglais. Ce défaut n'est pas dans les errata.
- **98B(VESPASIAN)9**, sœur dans la feuille 9610e15d. Le libellé français est en anglais (« portrait of Vespasian »).
- **92L7213** (d31ad6b9) et le parent français de **95B(POLYXENA)** (04ef077b) : défauts déjà notés en E-7.

## 4. Escalades

Aucune. Aucune feuille n'est incomplète ou illisible. Aucune contradiction du guide n'empêche une fiche valide. E-3 a
été traité par R-2 et par G14.
