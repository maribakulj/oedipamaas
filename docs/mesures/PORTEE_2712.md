# Mesure préinscrite des options de portée `identites` et `oeuvre_sujet` (écrite le 27/12, avant toute exécution)

Ce document fixe le critère avant de lancer quoi que ce soit. Il porte sur les options de
`docs/PORTEE_NEGATION_MODALITE.md` 0.13, fusionnées et désactivées par défaut (PR #160). La mesure est une mesure de
développement : elle ne dit rien de la justesse réelle du moteur, et aucun chiffre qui en sort ne doit être présenté
comme tel.

## Textes : aucune notice neuve

- **Série commune de cas opposés, partie visible** (`/mnt/project-files/cas_opposes_2612/serie_visible.jsonl` :
  27 paires, 54 textes). Elle sert au développement seulement. Personne n'ouvre `reserve_cachee/`, `cle/` ni
  `diagnostic_rap/cache/`.
- **Les phrases de l'audit externe**, reproduites par le fil de vérification (« Ce personnage n'est pas saint
  Georges. », « Le tableau représente un autre tableau. », et leurs témoins affirmatifs), en français et en anglais.
- **Textes déjà vus de la campagne B.** Ce sont les 1 200 notices de la mesure 2 de figuration et les 848 de la
  qualification 1.5, toutes inscrites au registre `TEXTES_CONSOMMES.tsv`. Aucun texte de la réserve n'est employé.
  Ces textes restent à usage interne : ni texte ni extrait n'entre dans le dépôt.

## Bras

Il y a quatre bras, sur le même code (main au moment de l'exécution, au plus tôt 82a0f2f), la même base de référence
en vigueur sur ce main et le K de production passe 1 :
- sans option ;
- `identites` ;
- `oeuvre_sujet` ;
- les deux options ensemble.

Seuls comptent les codes du premier rang (mode opérationnel). Un document interrompu par le délai dans un bras au
moins est écarté de la comparaison et compté.

## Ce qu'on compte

1. **Paires distinguées** sur la série visible, par catégorie : les deux attentes de la paire sont tenues au premier
   rang.
2. **Cas de l'audit** : 11H(GEORGE) absent du premier rang sous la négation et présent dans le témoin affirmatif ;
   48C514 sans appui tiré de l'œuvre décrite.
3. **Sur les textes déjà vus**, et pour chaque bras comparé au bras sans option :
   - les codes ajoutés et retirés au premier rang ;
   - les transitions de statut.

## Jugements

Les changements de chaque option sont recensés dans chaque langue :
- s'il y en a 150 ou moins par sens (ajout, retrait), on les juge tous ;
- au-delà, on en juge 150 tirés au hasard (graine 20261228, sur la liste triée des couples texte–notation).

En face, on juge un témoin de 100 codes inchangés du premier rang par langue (même graine), pour estimer la précision
du bras sans option sur les mêmes textes.

La procédure est la suivante :
- deux annotateurs à l'aveugle, puis une adjudication, avec la feuille de la qualification 1.5 ;
- l'annotateur ignore le bras dont vient un code ;
- **jugements par modèle**.

Deux conventions de Marcel sont encore ouvertes : le « type de l'œuvre elle-même » et le portrait « en buste ». Les
deux variantes de chacune sont calculées et publiées.

## Critère

On l'évalue pour chaque option, dans chaque langue.

- **P1 (aucune régression sur la série visible).** Aucune paire distinguée sans option ne cesse de l'être.
- **P2 (cas de l'audit).** Les attentes du point 2 sont tenues sous l'option qui les vise : `identites` pour Georges,
  `oeuvre_sujet` pour le tableau.
- **P3 (origine des ajouts).** Chaque code ajouté s'explique par une coréférence de I-a ou par un qualificatif rendu
  par I-c. Le contrôle est mécanique, sur la preuve. Un ajout sans cette origine fait échouer le critère.
- **P4 (retraits).** Parmi les retraits jugés, la part de codes justes a une borne supérieure de Wilson à 95 % qui ne
  dépasse pas la précision estimée du bras sans option sur le témoin.
- **P5 (ajouts).** Parmi les ajouts jugés, la précision a une borne inférieure de Wilson à 95 % qui atteint au moins
  la précision estimée du témoin. Avec moins de 20 ajouts jugés, P5 n'est pas évaluable : on le dit, et il ne compte
  ni pour ni contre.
- **P6 (statuts).** Aucune transition ne renforce un code (vers `etabli` ou `conditionnel`), hors celles des ajouts
  comptés en P3 et P5.

## Décision

Une option est déclarée **activable** si P1 à P6 tiennent dans les deux langues et dans les deux variantes de chaque
convention. Un critère qui échoue dans une variante seulement est rapporté comme tel, sans choix de variante après
coup. Sinon, l'option reste désactivée. Dans tous les cas, l'activation par défaut se fera dans une PR à part, qui
demande en plus la correction des trois points relevés par la seconde revue (portée 0.13, « À corriger avant toute
activation par défaut »). Les mesures défavorables sont gardées.

## Archives

On archive dans `/mnt/project-files/portee_2712/` les sorties, les jugements, les scripts, le commit et la base, avec
leurs sommes, une restauration testée et une ligne au registre de conservation.

## Résultats (30/12, après exécution ; critère inchangé)

**Conditions.**
- **Code :** main `6388902`. La PR #164 a été fusionnée avant l'exécution, à la demande du coordinateur, et la tête a été figée avant le calcul.
- **Base :** `base_ref_2712s`, aux libellés lus par Stanza. Elle a été reconstruite pour ce code, pour les définitions et les requêtes ; son contenu est identique à celui de la base de référence (`definitions_index` 2256946d, `requetes_index` c7ce1343).
- **K :** K de production, passe 1. **Textes :** lus par UDPipe.
- **Exécution :** quatre bras, 4 fils, délai de 30 s.
- **Incidents :** dans deux bras (`sans`, `identites`), un document a été perdu par manque de mémoire, et le bras est sorti avec rc=1. Les 2 048 documents ont tous été écrits. Ces passes ont été gardées et le fait est noté dans le journal. Une passe interrompue par un redémarrage de la machine a été refaite en entier.
- **Comparaison :** sur 1 940 documents complets dans les deux bras (1 280 fr, 660 en) ; 108 documents sont écartés.

**Série visible et cas de l'audit.**
- **P1 tient.** Aucune paire distinguée sans option ne cesse de l'être. Sans option, 2 paires sur 27 sont distinguées (P, T). Sous `identites`, une paire de plus l'est (I01). Sous `oeuvre_sujet`, il n'y a aucun changement.
- **P2 tient.**
  - Sous `identites`, 11H(GEORGE) disparaît du premier rang pour « Ce personnage n'est pas saint Georges » et pour « This figure is not Saint George ». Il reste pour les témoins affirmatifs.
  - Sous `oeuvre_sujet`, 48C514 reste pour « Le tableau représente un autre tableau ». Ses preuves ne citent plus que l'objet (« un autre tableau »), et jamais le sujet. Sans l'option, la moitié des preuves citaient le sujet. 48C514 disparaît pour « Le tableau représente un lion » et pour « The painting does not depict a lion ».

**Notices déjà vues (premier rang).**

| bras | ajouts fr / en | retraits fr / en | transitions qui renforcent |
|---|---|---|---|
| `identites` | 0 / 0 | 4 / 1 | 0 |
| `oeuvre_sujet` | 0 / 0 | 191 / 148 | 0 |
| `deux` | 0 / 0 | 195 / 149 | 0 |

- **P3 et P6 tiennent** : aucun ajout, aucun statut renforcé. Les seules autres transitions sont un passage de conditionnel à non certifié et un passage de non certifié à absent.
- **P5 n'est pas évaluable**, faute d'ajout. Il ne compte ni pour ni contre.

**Jugements**, par modèle et à l'aveugle :
- 814 couples, sans doublon entre les bras ni entre les rôles ;
- deux annotateurs, d'accord sur 807 couples ;
- 9 désaccords adjugés : 7 `fausse` et 2 `indecidable`.

**P4**, retraits jugés contre la précision du témoin du bras sans option, sur les mêmes textes :

| bras, langue | retraits justes (lecture littérale) | borne sup. | témoin | retraits justes (type de l'œuvre = juste) | borne sup. | témoin |
|---|---|---|---|---|---|---|
| `identites` fr | 0/4 | 49,0 % | 4,0 % | 0/4 | 49,0 % | 5,1 % |
| `identites` en | 0/0 (1 indécidable) | non évaluable | 2,0 % | 0/0 | non évaluable | 3,0 % |
| `oeuvre_sujet` fr | 1/149 | 3,7 % | 0,0 % (0/98) | 6/149 | 8,5 % | 1,0 % |
| `oeuvre_sujet` en | 3/147 | 5,8 % | 3,1 % | 15/147 | 16,2 % | 4,2 % |
| `deux` fr | 1/149 | 3,7 % | 3,0 % | 6/149 | 8,5 % | 4,0 % |
| `deux` en | 3/147 | 5,8 % | 3,1 % | 15/147 | 16,2 % | 4,2 % |

**Écart de mise en œuvre, déclaré.** La préinscription prévoyait un témoin de 100 codes par langue, pour estimer la
précision du bras sans option. L'outil l'a tiré par bras, parmi les codes du premier rang inchangés entre ce bras et
le bras sans option. Ce sont donc des codes du bras sans option, mais l'ensemble où l'on tire dépend du bras. Le
verdict n'en dépend pas : P4 échoue avec chacun des témoins tirés.

**Documents écartés** (incomplets par délai ou en erreur, dans l'un des deux bras comparés au moins) : 68 en français
et 40 en anglais, les mêmes pour les trois comparaisons. Du côté du bras sans option, ils se répartissent en
67 incomplets et 1 document en erreur (fils tué par manque de mémoire) en français, et 40 incomplets en anglais. Les
bras avec option ont moins d'incomplets : 64, 60 et 62 en français, 27, 27 et 24 en anglais, pour `identites`,
`oeuvre_sujet` et `deux`. `identites` a aussi un document en erreur, pour la même cause.

La convention du portrait « en buste » ne change rien : aucun élément n'est marqué comme tel. Le témoin est tiré par bras, parmi les codes inchangés de ce bras ; c'est pourquoi il varie d'un bras à l'autre.

**P4 échoue partout, dans les deux variantes. Aucune option n'est activable. Les deux restent désactivées.**

**Ce que l'échec dit, et ce qu'il ne dit pas.**
- **La précision du premier rang est très basse.** Sur ces textes, elle se situe entre 0 et 5 % selon le témoin. Pour que P4 tienne, il faudrait qu'une borne supérieure de Wilson passe sous ce niveau. Cela demande environ 150 retraits, presque tous faux.
- **En lecture littérale, les retraits de `oeuvre_sujet`** sont faux à 98-99 % : 1 juste sur 149 en français, 3 sur 147 en anglais. C'est le même ordre que les codes gardés. Leur effet sur la précision est donc à peu près neutre, et non négatif, mais le critère ne permet pas de le démontrer.
- **Si l'on compte comme justes les codes du type de l'œuvre elle-même**, convention encore ouverte chez Marcel, les retraits anglais de `oeuvre_sujet` sont justes à 10 % (15/147), contre 4 % pour le témoin. Dans cette variante, l'option retire en anglais plus de justes que la moyenne.
- **`identites`** ne touche presque rien sur des notices réelles (5 retraits pour 1 940 documents). L'effet visé, l'identité niée, est réel sur les cas construits, mais rare dans ces notices.
- **Le critère n'est pas modifié après coup.** Une mesure future de ces options demandera un critère préinscrit adapté à un premier rang de cette précision, ou une fois la précision de base relevée. Cette décision est à prendre avant toute nouvelle exécution.

**Archives.** Dans `/mnt/project-files/portee_2712/` : `base_mesure_6388902.tar.xz` et `portee_2712_mesure.tar.xz`. Ce dernier contient :
- les sorties des quatre bras ;
- les comptes ;
- l'outil `outils/mesure/portee_2712.py` et ses tests, gardés hors du dépôt ;
- les feuilles ;
- les réponses ;
- l'adjudication ;
- la clé, à usage interne.

Les restaurations sont testées, et les archives sont inscrites au registre de conservation.
