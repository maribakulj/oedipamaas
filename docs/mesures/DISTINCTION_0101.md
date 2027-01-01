# Mesure : deux noms dits identiques ne sont pas dits distincts (DIS), 01/01

Changement : `docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md`, § 15. Spécification : `SPEC_DISTINCTION.md`, v0.1.

## Méthode

Index entiers, avant (`1bdf27a4`) et après, reconstruits par `outils/base/reconstruire_chaine.pl` :

- **Stanza** : deux copies de `campagne_b_rp/base_finale_0101/base/` (libellés repris), `definitions_index.pl` et `requetes_index.pl` refaits ;
- **UDPipe** : copie de `base_ref_2712b/base/`, chaîne entière refaite (`--tout --udpipe --base-ci`) avec le code d'avant, puis les deux index avec la
  règle. Ce n'est pas une base de référence.

Les 81 394 lignes sont comparées (aucune recompilation partielle). Le contrôle de D-2 recalcule la fermeture des `meme` sans code du moteur : la
suffisante d'après doit être celle d'avant privée, dans chaque conjonction, des seuls `distincts` entre membres d'une même classe.

## Critères D-1 et D-2

| | Stanza avant | Stanza après | UDPipe avant | UDPipe après |
|---|---|---|---|---|
| suffisantes | 66 202 | 66 202 | 65 896 | 65 896 |
| avec une branche qui exige `meme` et `distincts` (fermeture comprise) | 371 | **0** | 325 | **0** |
| dont entièrement insatisfiables | 364 | **0** | 321 | **0** |
| sonde `contra.pl` (paire directe) : entièrement insatisfiables | 342 | **0** | 297 | **0** |
| dont `compilee` | 11 | **0** | 3 | **0** |

- **D-1 tenu.** La fermeture trouve 22 lignes (Stanza) et 24 (UDPipe) de plus que la sonde : la paire y passe par une chaîne de `meme`.
- **D-2 tenu.** Lignes changées : 371 (Stanza) et 325 (UDPipe), exactement les lignes contradictoires d'avant ; 119 clés communes. Seuls des
  `distincts` entre membres d'une même classe sont retirés. Statut, nécessaire, raisons et type identiques ; **aucun statut ne monte**. Le champ
  dérivé `famille` (la liste des foncteurs) change sur 179 et 196 lignes, celles dont le dernier `distincts` tombe. `definitions_index.pl` est
  identique à l'octet.
- Statuts des lignes changées : 11 `compilee`, 352 `partielle`, 8 `non_prise_en_charge` (Stanza) ; 3, 317 et 5 (UDPipe).
- La spécification donnait 7 `compilee` insatisfiables sous UDPipe ; il en reste 3 sur le code d'avant (qui contient le genre et DEG).

## Consommateurs de `distincts`

`requetes.pl` (forme), `satisfaction.pl`, `satisfaction_reference.pl`, `verificateur.pl`, `inclusion.pl`, `signature_famille.pl`,
`sortie_noyau.pl` : ils lisent la contrainte ; aucun ne change. Les `distincts/3` de K portent sur des individus et ne sont pas en cause. La
nécessaire ne porte jamais de `distincts`.

## Où la règle s'applique

`distinctions/2`, sur les conditions d'une lecture, qui portent alors tous ses `meme`. L'héritage des noms ajoute un `nom` ou en élargit la liste,
sans `meme` ; le renommage des variables d'un terme renomme ensemble `meme` et `distincts`. Avec l'option `--coordination-classes` (désactivée, aucun
des index ci-dessus ne l'emploie), la distribution d'un dépendant réunit les atomes de deux lectures : la règle y est appliquée à nouveau
(`sans_distinctions_dites/2`, trois points de réunion). Ce chemin n'a pas de mesure sur index entier.

## Identités réunies (pour D-3, non jugées)

La liste des lignes changées donne les noms réunis : `/mnt/project-files/distinction_0101/lignes_changees.tsv` (Stanza) et
`lignes_changees_udpipe.tsv`. Le risque annoncé y est visible : des énumérations lues comme des appositions (`MARY MAGDALENE = MARTHA`, 29 lignes
sous Stanza), dans des lignes `partielle` ; et une `compilee` réunit `SOLOMON = SONG` (`71X2` en). L'échantillon de D-3 n'est pas tiré ici.

## Correction de la coordination (`coordination_mal_formee`, `43C7123` fr)

Avec `--coordination-classes`, le balayage des 24 184 lignes `classe` et `genre` (base Stanza, règle DIS comprise) s'arrêtait sur une ligne :
un dépendant (« de ce jeu ») était reporté sur la variable du verbe de tête d'une alternative (« où l'on saute… »), qui est un événement, d'où une
formule à deux sortes. La variable d'un verbe de tête n'est plus prise pour un référent (`referent_du_segment/5`) ; faute de référent, le dépendant
est posé tel quel. Après correction : 0 erreur, 1 511 suffisantes renforcées (1 510 avant, plus `43C7123`, désormais compilée, `partielle`), les
étapes d'ensemble passent, et la seule ligne différente est `43C7123` fr. Sans l'option, les index reconstruits avec ce code sont identiques à
l'octet à ceux de la règle DIS seule.

## Références du flux

L'index des extraits de la CI change d'une ligne (`71A3` en) : dix-septième étape (`tests/donnees_flux/LISEZMOI.md`). Seule `versions.base` change
dans les sorties. La chaîne de la CI passe sur le code final : 89 réussis.

## `73A36` fr (Stanza) : pas de `coordination_sous_frequence`

La ligne est typée `scene` sous Stanza (`classe` sous UDPipe). La coordination, A13 compris, ne s'applique qu'aux lignes `classe` et `genre` :
`analyser_coordination` rend bien la raison sur ses mots, mais la compilation d'une scène ne l'appelle pas. Ce n'est pas un oubli de la règle écrite.

## Tests existants (code final, base Stanza)

Fichiers de `fichiers_sautes.txt` qui lisent les requêtes (61) et fichiers qui touchent `requetes_iconclass` ou la coordination (25 de plus).
**Des tests échouent à cause de la règle ; aucun n'est modifié.**

- `test_heritage_noms.pl`, groupe `heritage_noms_reel`, 5 tests (réussis avant) : ils exigent que la suffisante avec héritage implique celle d'un
  index figé d'avant. Les six lignes nommées par les échecs diffèrent de la compilation d'avant la règle par les seuls `distincts` retirés.
- `test_coord_classes_spec.pl`, `coord_requete:sans_coordination_conjonctive_sans_note_ni_changement` (`12I12` en, réussi avant) : l'attendu porte
  `meme` et `distincts` entre « ISLAM » et « MOHAMMEDANISM ».
- même fichier, `coord_inchanges:requetes_des_scenes_individus_recits_rubriques` : ce test échoue aussi sans la règle ; elle y ajoute trois lignes
  (`11H(JOHN)7` en, `11H(ALL SAINTS)33` fr, `71F521` fr).

Échecs **sans rapport avec la règle**, démasqués par la correction de la coordination : avant elle, le groupe `coord_balayage` s'arrêtait en erreur
et les groupes suivants n'étaient pas joués. Rejoué sur le code d'avant la règle, avec la seule correction de la coordination, le fichier donne
36 échecs contre 37 avec la règle (l'écart est `12I12`) : `coord_forme`, `coord_plafond` (« registre des défauts ni chargé ni déclaré absent »),
`coord_11l61`, `coord_inchanges`, `coord_metamorphique`, entre autres échecs déjà présents avant.

`test_defauts_ressource.pl`, `test_lot3_detecteurs_impl.pl`, `test_bout_en_bout.pl`, `test_compilation_fidelite.pl` et `test_d_r_recit.pl` ont les
mêmes échecs avant et après. `test_requete_fermee_substitution.pl` a échoué une fois en passe parallèle (`delai_quasi_nul` : un délai d'une
microseconde interrompt à une étape qui dépend de la charge) et réussit rejoué seul ; les deux journaux sont gardés.

## Identités fausses rencontrées par les tests (pour D-3)

Sur les six lignes de `test_heritage_noms.pl`, la règle retire le `distincts` de : Thésée et Lycomède (`94M68` fr), Arles et François d'Assise
(`11H(ANTONY OF PADUA)343` en), Lazare et Marie-Madeleine (`11H(LAZARUS)68` et `0` en), Paul et Jean (`11H(JOHN & PAUL)69` fr), Scipion et
l'Africain (`98B(SCIPIO AFRICANUS MAJOR)57` fr). Seule la dernière identité est juste : les autres viennent d'un `meme` mal lu. Ces compilations
sont celles de la base du test (libellés d'avant l'héritage), pas des index mesurés plus haut.
