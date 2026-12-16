# Lot 10, lecture première de l'arbitre A10 : les difficultés

- **Ce qui a été fait.** Il y a 47 fiches dans `premiere/`, une par unité de `paquets/lot_10/index_phase1.md`. L'annotateur est `A10-premiere`, la version du guide `2.1`.
- **Les sources lues.** J'ai lu les feuilles de phase 1, le guide d'annotation v2.1, le guide d'adjudication, `CHANGEMENTS_V2_1.md`, le schéma, les exemples et `ERRATA_GUIDE_V2_1.md`. J'ai aussi lu le journal figé `journal_regles_dev.md` (sha256 e157fe31…6848, vérifiée).
- **Les contrôles.** Toutes les fiches passent :
  - le schéma (Draft 2020-12) ;
  - les contrôles croisés du § 10 ;
  - la règle R-F1.

  Le validateur est dans le brouillon de l'arbitre (`arbitre_A10/valider.py`). Il a été éprouvé sur les dix fiches exemplaires (aucune erreur) et sur cinq contre-épreuves (toutes rejetées).
- **Ce qui n'a pas été fait.** Aucune fiche n'est scellée, et aucune empreinte n'a été calculée.

## Les unités en difficulté (une ligne chacune)

- **741b354b, 71N1342 (fr)**
  - C'est un libellé narratif long : dix constructions, et la confiance est basse.
  - « à son retour » est écrit comme une partie du récit (`source_texte`, 3.10).
  - « auprès du roi » est le but d'un déplacement, sans D2.
  - **La divergence entre les langues.** L'anglais dit « Elisha's servant », le français dit « Élisée ». Chaque langue est jugée sur son libellé (pratique d'E-9). C'est à verser au relevé des défauts de ressource.
- **8735e83f, 12U(THEOSOPHY)10 (en)**
  - Le générique répété après le tiret est lu comme X (4.9). Il donne un seul D1 pour une étendue répétée, par analogie avec R-12.
  - « miscellaneous » n'est pas dans la liste des marques du D11.
  - « personified or symbolized » est écrit comme une disjonction de deux éléments `symbole` (L9), et la sorte de la doctrine est `concept`. Le guide ne dit pas comment écrire « X personnifié ».
- **280c787b, 71Z41 (en)**
  - « praying for the dead » : le bénéficiaire est écrit par un élément `autre` (L5).
  - Les morts sont de sorte `concept` (R-25, « for »).
  - Il y a une tension avec le D2, que je relève à la lettre (deux figures nommées).
- **5072a5b0, 73D682 (fr)**
  - R-9 écarte l'énumération des trois propositions.
  - L'enfant 73D6821 ne satisfait aucune lecture fidèle. Je n'en tire aucune exclusion (pratique d'E-8).
  - L'anglais, une liste de noms, laisserait l'énumération ouverte.
- **0c4e699b, 71E133 (fr)**
  - Deux événements (l'alliance, le sacrifice) sont les participants d'un troisième (« confirmer »). Le guide ne dit pas si un rôle peut avoir un événement pour participant ; R-31 n'exclut que les liens qui ne sont pas des rôles.
  - Les enfants sont des sous-scènes du récit : ils n'excluent rien.
- **d8d489e7, 46C1595 (fr)** : « dans une gare, à un abri ». R-9 (des termes à article) écarte l'énumération, et il reste la conjonction. L'anglais suggère deux cas. La portée de R-9 sur des groupes prépositionnels est le point ouvert O-17.
- **be6345d8, 41C382 (fr)** : « banquet ~ nature morte » porte un D9 et un D7 sur le même lien. J'ai écrit `genre` et `sujet_oeuvre`, sans `theme`. Le 4.1 et le 4.3 ne disent pas comment les deux règles se combinent.
- **caea1c9c, 23R32 (en), et 89a8334d, 71K422 (fr)** : je les ai marquées en ambiguïté intrinsèque entre `cardinalite_figuree` et `epithete_d_un_ensemble` (4.6), faute d'une source qui tranche.
- **6057d0d6, 12A943 (en)** : « 'Torah' and other books » est en ambiguïté intrinsèque entre l'énumération et la coprésence.
  - La Torah est un nom (entre guillemets, 5.3), qui n'entre pas dans une union. L'énumération s'écrit donc par une disjonction.
  - « other » est perdu dans la branche disjonctive.
- **2360d434, 53A22 (fr), et 3ef17b5c, 57A7 (en)**
  - Les noms de Ripa sont des clés (R-15, R-21), ce qui les rend exigés dans Φ.
  - Le titre 'Benevolenza o Affettione' fait une seule clé : le « o » italien n'est pas un déclencheur.
- **f20b4eca, 94M25 (fr)** : « amoureux de Phèdre » est un D4 à la lettre (« de » suivi d'une figure). Φ ne contient pas de possession, mais la relation `lex:amoureux_de` (5.2, par analogie avec « doté de »).
- **e0d0f3be, 11H(FRANCIS) (fr)** : « , ou Franciscains » est lu comme une variante du nom de l'ordre : une clé, sans D1. C'est R-22 par analogie, alors que R-22 ne vise qu'une parenthèse.
- **5bf4ccdf, 11I425 (en)**
  - « symbols of the evangelists » donne un D4 à la lettre, mais Φ s'écrit par un élément `symbole` (L9).
  - Les évangélistes sont de sorte `concept`, puisque les enfants montrent des symboles sans évangéliste.
  - La sorte `concept` n'est pas couverte par la liste de R-25.

## Les critères généraux adoptés (ni le guide ni le journal ne les donnent)

- **G1. Le « en » d'état, de manière ou de lieu n'est pas un D5.**
  - Exemples : « en adoration », « en conversation », « en perspective », « en exil », « en Assyrie ».
  - Le D5 ne vise que le « en » d'apparence ou de rôle (« Christ en femme »). Le 3.9 exclut déjà le « as » de temps ou de cause.
  - L'autre langue ne porte, dans ces cas, aucun « as ».
  - Dans Φ, le « en » devient un événement, une propriété ou une relation de lieu.
- **G2. Un point-virgule ou un « et » entre deux propositions verbales est un D1 de fonction `autre`** (741b354b, 92670c1b). Aucune des fonctions du guide ne décrit la coordination de deux actions.
- **G3. Le marquage d'un `theme` suit ses termes.** Le `theme` est une `difference` dès que l'un de ses sujets est une différence, même si l'aspect est non distinctif (§ 6 : « prises avec leurs termes »).
- **G4. Le générique d'un gabarit (« male saint », « person from classical history ») est marqué à la lettre du § 6.**
  - Il est `non_distinctif` si toutes les sœurs le contiennent ou l'impliquent (« St. X » impliquant « saint »).
  - Sinon, il est une `difference` (Sulpicia, Adam, Malefactors, où une sœur ne le contient pas).
- **G5. Une appartenance que le libellé ne dit pas ne s'écrit pas (5.8), même quand l'autre langue la dit** (« camels » / « ses chameaux », d6fce74b).
- **G6. Un nom d'événement qui n'est pas un nom d'action formé sur un verbe est un référent, non un événement** (« tournament », « accident »). La sorte d'un tel nom est déjà un point ouvert de la vague 3.
- **G7. Un participe ou un adjectif suivi d'une préposition qui porte la relation est le type de la relation**, comme `lex:doté_de` : `lex:amoureux_de`, `lex:auprès_de`, `lex:on_the_way_to`, `lex:in_front_of`, `lex:out_of`.
- **G8. Un enfant qui ne satisfait aucune lecture fidèle au libellé n'exclut rien** (pratique d'E-8, étendue à 73D682 et 71E133).

## Les escalades

Aucune. Aucune feuille n'est incomplète, et aucune clé n'a été refusée par le motif `cle_nom` (E-3 n'a pas servi).

- **La divergence de langue de 71N1342.** Elle est signalée, mais elle n'a pas empêché d'écrire une fiche valide.
- **Les tensions entre règles.** R-9 contre les enfants ou l'autre langue, R-25 contre le D2, 4.1 contre 4.3 : elles sont signalées au-dessus. Aucune n'a empêché d'écrire une fiche.
