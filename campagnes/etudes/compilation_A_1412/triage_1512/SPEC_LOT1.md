# Spécification du lot 1 : levée de deux gardes non fondées, requêtes inchangées (chantier A)

Rôle : architecte formel. Spécification seulement ; l'implémentation est déléguée. Sigles des sources : ceux de
`TRI.md` ([F], [CC], [PR], [FS], [QN]). Dépend de **D-R0-éq**, rangé en
catégorie (ii) dans `TRI.md` (ligne 1). Si l'orchestrateur juge que D-R0-éq n'est pas couvert par la décision du 15/12,
ce lot attend la propriétaire : rien d'autre n'en dépend.

## 0. Choix du lot, et pourquoi pas les lots de HIERARCHIE

Un lot sans arbitrage doit : ne pas changer Q_s, ou la remplacer par une Q_s prouvée équivalente ; ne rien ajouter que
le libellé ne porte pas ; rester en E = 0. Écartés :
- **A1** (table des aspects) : dépend de A4 (substituer le personnage générique par `p`) et de Q1 (renforcement :
  « groupe ») ; voir `TRI.md` § 3.8.
- **A3** : contredit D18 (Q2) ; **L1b, R2, R3, R1, P3** : rattachements ouverts (portée), règles W/O ; **A2** : extension.
- **S8, S7** : Q_s nouvelle à rappel nul (S8), ou lemme anglais dans une requête française exposé aux homographes
  (S7 : « pan », « chair », « coin ») ; 230 lignes S8 ont une différence non lue.

Retenu : deux gardes dont le critère écrit montre qu'elles ne signalent aucune perte, sur un sous-ensemble fermé.
**Q_s et Q_n ne changent sur aucune ligne.** Seuls le statut et les raisons des lignes visées peuvent changer.
- **F1, renvoi biblique sans verset.** `libelles_iconclass:classer/3` range déjà en `renvoi` (hors définition, donc ni
  lu ni exigé) une parenthèse « chapitre:verset » (`[0-9]+[:,.][0-9]`). La même référence sans verset (« (Genesis 15) »,
  « (Nombres 13-14) ») tombe en `facultatif(C)` et rend la ligne partielle (`parenthese_non_lue`). Fondement :
  [F] § 3.3, « renvoi, numéro : hors définition » ; le livre est pris dans la liste fermée `fidelite:livres/1` (C7).
- **L11s, verbe seul.** La garde `evenement_sans_participant(V)` (`requetes_iconclass.pl` l. 377) rend partielle toute
  requête dont un événement n'a pas de rôle. Quand le libellé tout entier est un seul verbe au gérondif (en) ou à
  l'infinitif (fr), aucun mot n'est perdu : `evenement(e, Lemme)` dit tout ce que dit le libellé.

## 1. Critères (écrits, déterministes)

Notations : la ligne (N, L) de `requete_compilee/8` ; sa lecture `libelles_lus:partie(N, L, R, Origine, Net, Ms, Ph)`.

### 1.1 F1

- **F1-a.** C est le contenu d'une marque `facultatif(C)` de la partie 1 de (N, L), et C, espaces normalisés, vérifie en
  entier l'expression `^(?:[1-3] ?)?(?:Livres)\.? +[0-9]+(?:-[0-9]+)*$`, où `Livres` est l'alternative des éléments de
  `fidelite:livres/1` (la même liste que C7, sans ajout). Un contenu qui a « : », « , » ou « . » entre deux chiffres est
  déjà `renvoi` ; il n'est pas touché. Une forme composée avec espace (« Judges 6-8, 12 ») n'est pas visée (reste
  partielle). Les bornes du § 5 sont les mêmes avec cette expression et avec une plus large (`[-:,.]`) : vérifié
  (`travail/f1b.py`).
- **F1-b.** Effet : `parentheses_non_lues/3` (l. 490) ne produit pas `parenthese_non_lue(C)` pour un tel C. La lecture
  (`libelles_lus.pl`) n'est pas reconstruite : Net est le même, puisque la parenthèse en était déjà ôtée.
- **F1-c.** Rien d'autre : un nombre seul (« (11) ») reste une variante de désignation ([F] § 3.3) et n'est pas visé ;
  « (Ripa) », « (Ovid …) » sont déjà `renvoi` ; un livre hors liste n'est pas visé.

### 1.2 L11s

La garde n'est pas émise pour (N, L) si **toutes** les conditions suivantes valent ; sinon elle est émise comme
aujourd'hui.
- **B1.** (N, L) a exactement une partie lue (`partie(N, L, 1, propre, Net, [], [phrase([M])])`) : aucune autre partie,
  aucune marque (pas de parenthèse, donc pas « (en général) »), une seule phrase, **un seul mot** M.
- **B2.** M = `mot(1, F, Lemme, 'VERB', Traits, 0, root, _, _)`, F commence par une minuscule, `Voice` absent de Traits,
  et : en, `VerbForm=Part`, `Tense=Pres` et F se termine par « ing » ; fr, `VerbForm=Inf`.
- **B3.** La suffisante est exactement `requete(N, evenement(v(V), Lemme))` (une seule variable, le lemme de M).
- **B4 (collision globale), décidé sur l'ensemble** (comme C8, dans `compiler_tout.pl` et `compiler_avec_voisins/3`) :
  aucune autre notation de même langue qui a une suffisante (`compilee` ou `partielle`) n'a une suffisante identique à
  un renommage des variables près. Si B4 échoue, la ligne garde exactement ses raisons d'avant.

Raison de B4 : un verbe nu prend son sens du contexte de la notation (31A2711 « marcher », mouvement du corps, contre
43C214 « marcher », sport, et 46C13181) ; deux notations à même requête montrent que le contexte porte la différence.

### 1.3 Pour les deux

- **C-1.** La ligne passe ensuite par **tous** les détecteurs, comme toute compilation qui « serait `compilee` » :
  C1 à C13, R1 à R5, puis C8 et C9 sur l'ensemble ([CC] § 1, § 6.2). Une ligne ne devient `compilee` que si aucune raison
  ne reste. Ils ne l'ont jamais examinée (L6 de [PR]).
- **C-2.** Toute ligne qui devient `compilee` par F1 ou L11s porte la note `recuperee(f1_renvoi)` ou
  `recuperee(l11_verbe_seul)`, déclarée dans `analyse_corrigee:note/1` (une note ne change pas le statut ; 39 lignes
  `compilee` portent déjà une note `lemme_corrige`). Les outils de mesure la classent en note (ni raison propre, ni
  voisinage).

## 2. Forme de Q_s et Q_n

Inchangées, octet pour octet, sur les 81 394 lignes. Exemples (index c6745e4) :
- 71C118 en, « God's covenant with Abraham (Genesis 15) » : Q_s, Q_n, famille d'avant ; raisons
  `[parenthese_non_lue("Genesis 15")]` → `[]` plus la note, si C-1 n'ajoute rien (C10 peut s'appliquer à « God's »).
- 46B411 fr, « acheter » : `requete('46B411', evenement(v(v_1_1), acheter))` pour Q_s et Q_n.

## 3. Invariants (critères d'acceptation sur l'index recompilé)

- **I1.** Q_s, Q_n, type et famille identiques sur toutes les lignes.
- **I2.** Une ligne change seulement si elle portait `parenthese_non_lue(C)` avec C vérifiant F1-a, ou
  `evenement_sans_participant(_)` avec B1-B4. Pour ces lignes : la raison levée disparaît ; d'autres raisons peuvent
  apparaître par C-1 ; le statut passe de `partielle` à `compilee` seulement si aucune raison ne reste.
- **I3.** Aucune ligne `compilee` d'avant ne change (statut, requêtes, raisons). Aucune ligne `non_prise_en_charge` ou
  `invalide` ne change. Aucune ligne ne passe de `compilee` à autre chose.
- **I4 (fidélité relative).** Pour une ligne récupérée, Q_s est la même que la Q_s d'avant, et la raison levée ne
  désignait aucun contenu de Φ : F1 parce que le renvoi est hors définition ([F] § 3.3) ; L11s parce que le libellé n'a
  pas d'autre mot que le verbe. Donc Q_s ⊑ Φ dès que la lecture du reste du libellé est fidèle, au même titre que les
  `compilee` existantes. Ce n'est pas une preuve absolue de Q_s ⊑ Φ : d'où la mesure du § 5.
- **I5 (INV-NEC).** Q_n inchangée : rien à vérifier au-delà de I1. Aucune sortie ne lit `recuperee/1`.
- **I6.** Aucune conclusion ajoutée hors des lignes récupérées ; aucune Q_s nouvelle.
- **I7.** Aucun détecteur en erreur ou en échec (`detecteur_en_erreur`, `detecteur_en_echec` : zéro).

## 4. Cas tirés de l'index (à mettre dans les tests, sans les ajuster aux sorties)

**F1, la raison est levée** (statut final selon C-1) : 71C118 en « God's covenant with Abraham (Genesis 15) » et fr
« alliance de Dieu avec Abraham (Genèse 15) » ; 12A221 fr « lois juives concernant la lèpre (Lévitique 13-14) » ;
71H23 en « David at En-gedi (1 Samuel 24) » ; 71O91 fr « la vocation d'Ézéchiel (Ézéchiel 1-3) » ; 71P54 fr
« quatrième vision de Daniel sur les bords du Tigre (Hiddekel) (Daniel 10-12) ».

**F1, la ligne reste `partielle`** : 71C115 en « Abraham and Lot separating (Genesis 13) » (garde `non_lie`, garde sa
scène, le livre ne devient pas un `type`) ; 71E315 en et fr « reconnaissance of Canaan (Numbers 13-14) » (garde
`divergence_des_langues`, C9 monotone) ; 12A222 fr (« Lévitique 15 », divergence) ; 43A1453 fr « fête de la
Saint-Martin (11 novembre) » (pas un livre) ; synthétique « the Twelve Labours: (11) » (numéro seul, non visé).

**L11s, la garde est levée** : 31B62321 en « laughing » ; 31A61 fr « uriner » ; 43B141 en « botanizing » et fr
« herboriser » ; 46B411 en « buying » et fr « acheter » ; 47I131 fr « semer » ; 31E1 en « dying » et fr « mourir ».

**L11s, la garde reste** : 92G6 en « Ate » (B2 : `VerbForm=Fin`, majuscule) ; 49D433 en « parallelepiped » (B2) ;
47A211 fr « établi » (B2 : participe) ; 41D4261 en « mangle » (B2 : forme de base) ; 31A2734 fr « être tiré » (B1, B2) ;
31E231312 en « partially buried » (B1) ; 11Q733 fr « prêcher (en général) » (B1 : marque ; « (in general) » est un
arbitrage ouvert) ; 47I131 en « sowing » (B4 : même suffisante que 47I2122 « sow ») ; 41C11 en « eating » (B4 : même
suffisante que 92G6, mal lu) ; 33B32 en « kicking » (B4 : 31A2744, 46C13186) ; 31A2714 et 31A2721 fr « sautiller » (B4).

## 5. Mesure attendue et contrôles

**Bornes que j'ai mesurées** (mes scripts sur l'index en texte, avant toute implémentation ; ce ne sont pas des mesures du
compilateur) :

| composant | lignes à raison levée et sans autre raison propre | dont sans raison de voisinage (borne haute de `compilee` nouvelles) | en / fr | usage dev (masse) |
|---|---|---|---|---|
| F1 | 151 | 129 | 62 / 67 | 146 |
| L11s | 73 (après B4 ; 87 avant) | 63 | 22 / 41 | 838 |
| total | 224 | **≤ 192** | 84 / 108 | **≈ 984 sur 166 143 (0,6 %)** |

F1 retire en outre la raison sur 148 lignes qui restent partielles par d'autres raisons (I2). Le gain réel sera plus
bas : C-1 s'applique (C10 sur les possessifs, C2, C9). Ce lot est petit à dessein ; il rapporte peu en lignes et en
usage, et valide la chaîne « levée → détecteurs → mesure » avant les lots qui dépendent de Q1.

**Contrôles mécaniques** (par un agent autre que l'implémenteur) :
1. I1 à I7 sur les 81 394 lignes (comparaison avant/après) ; le décompte des transitions est publié par composant,
   langue et raison ajoutée par C-1.
2. Les listes `LOT1_candidats_F1.tsv` et `LOT1_candidats_L11.tsv` donnent les bornes : toute ligne devenue `compilee`
   hors de ces listes est une anomalie à expliquer avant la fusion (pas un ajustement des listes).

**Adjudication** : exhaustive, puisque la population est petite. Chaque ligne devenue `compilee` est annotée deux fois,
du libellé et du chemin de la notation (le contexte de rubrique compte), sans voir Q_s ; un arbitre adjuge ; un juge
de comparaison décide Q_s ⊑ Φ. Le banc de compilation (`banc_compilation`) n'est ni lu ni modifié par ce lot ; si sa
partition de développement est figée avant l'implémentation, on y rapporte aussi les lignes du lot qui s'y trouvent.
**Critère d'acceptation** : aucune ligne infidèle par composant. Une seule ligne infidèle retire le composant et
remonte à l'orchestrateur ; on ne resserre pas le critère d'après les lignes adjugées (pas de population neuve pour
le re-mesurer).

**Limite déclarée pour L11s** : un verbe nu hérite du contexte de rubrique (31A : le corps humain ; 41C : le repas). Selon
[F] § 3.4, une rubrique ne donne aucune condition ; `evenement(eat)` est donc satisfait par un animal qui mange. C'est
la règle de toutes les `compilee` actuelles, non une particularité du lot ; l'adjudication la mesure. Si l'arbitre juge
ces lignes infidèles pour cette raison, le composant est retiré (critère ci-dessus) et la question du contexte de
rubrique remonte (elle touche aussi des `compilee` existantes).

## 6. Tests

Écrits d'après cette spécification, avant le code, par un agent autre que l'implémenteur ; lectures synthétiques
(`partie/7` écrites à la main) là où l'index ne suffit pas.

**Tests de spécification** : les cas du § 4, sur la sortie de `compiler/3` puis `compiler_avec_voisins/3` (statut, raisons,
Q_s et Q_n égales à celles de l'index d'avant).

**Tests métamorphiques.**
- **TM1 (renvoi ajouté).** Pour une lecture synthétique `compilee` (« Abraham praying »), ajouter une marque
  `facultatif("Genesis 22")` ne change ni statut, ni raisons, ni requêtes ; ajouter `facultatif("Genesis 22:1-3")` non
  plus (déjà `renvoi`). Ajouter `facultatif("Genesis")` (sans numéro) rend la ligne partielle (`parenthese_non_lue`).
- **TM2 (livre hors liste).** Remplacer le livre par un nom hors de `livres/1` (« Hesiod 3 ») : partielle.
- **TM3 (mot ajouté).** À une lecture L11s levée (« laughing »), ajouter un deuxième mot (« laughing loudly »,
  « laughing child ») : la garde revient (B1).
- **TM4 (forme).** Remplacer le gérondif par la forme de base (« laugh ») ou par un participe passé (« laughed ») : la
  garde revient (B2).
- **TM5 (collision).** Ajouter à un index synthétique une seconde notation de même langue dont la suffisante est
  `evenement(v(_), laugh)` : les deux gardent leur raison (B4) ; retirer la seconde : la levée revient.
- **TM6 (non-interférence).** Sur un index synthétique, une ligne `compilee` qui ne porte aucune des deux raisons est
  identique avant et après, quelle que soit la présence d'autres lignes F1 ou L11s.
- **TM7 (monotonie de C9).** Lever F1 d'un seul côté d'une paire à suffisantes divergentes laisse les deux côtés
  `partielle` avec `divergence_des_langues`.
- **TM8 (détecteurs).** Une lecture F1 dont le reste porte un possessif non lié (« his covenant with Abraham (Genesis
  17) ») reste partielle par `possessif_non_lie` (C10), non par `parenthese_non_lue`.

Aucun test existant n'est modifié ni désactivé ; CE1 à CE22 restent en place.

## 7. Escalade prévue

- Une ligne infidèle à l'adjudication (§ 5).
- Une transition hors des listes de bornes, une modification de Q_s ou Q_n, un détecteur en erreur.
- Le contexte de rubrique (§ 5), s'il est jugé infidèle.
