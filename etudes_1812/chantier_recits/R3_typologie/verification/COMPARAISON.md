# R3 : vérification à l'aveugle de la typologie (30 écarts)

Rôle : semantic-auditor. Mes classements sont dans `classements.jsonl` (horodatés à 2026-12-18T03:07:45Z ; empreinte
dans `classements.jsonl.sha256`). Je les ai écrits d'après TYPOLOGIE.md § 2 seulement, avant d'ouvrir
`ECHANTILLON_VERIFICATION.jsonl`, `typologie.jsonl` et les autres sections. J'ai complété la trace jointe par les graphes
et les sorties brutes de `R3_mesures/complet/` (items 11, 12, 13, 14, 15, 17), en lecture seule.

Vocabulaire des composants. Le § 2 n'en donne pas la liste. J'ai donc employé : lecteur, portee (qualificatifs, une
partie du lecteur), compilation, K, delai, mesure, hors_moteur. Pour comparer, j'ai ramené `compilation_libelles` à
compilation, `codage_delai` à delai et `qualificatifs_portee` à portee.

## 1. Accord

| | Accord | Remarque |
|---|---|---|
| Classe (classe principale) | **21/30** (70 %) | 23/30 si l'on compte 27 et 28 au niveau de la famille `surgeneration_hors_etalon`, sans le mécanisme |
| Composant principal | **14/30** (47 %) | 26/30 si j'applique la règle de l'architecte (§ 1 : la cause principale est la première faute de la chaîne) à mes propres listes de fautes |
| Classe, sur les 16 items sans motif visible (1-10, 23-28) | 9/16 | |
| Composant, sur ces 16 items | 2/16 | |

**Biais de l'échantillon.** 14 items (11-22, 29, 30) livrent dans l'échantillon à l'aveugle le `motif` et le
`sous_mecanisme` de l'architecte. Sur ces items, l'accord (12/14 en classe, 12/14 en composant) n'est donc pas une
preuve indépendante. Le vrai test, ce sont les items 1-10 et 23-28.

Accords nets : 2, 8 (identification par le titre, portée) ; 11, 21 (conjoint tilde, avec K en secondaire comme moi) ;
13, 15, 18-20, 22 (compilation) ; 14, 30 (délai) ; 29 (artefact de mesure).

## 2. Désaccords motivés

### D1. Composant des transferts C3/C4 (items 1, 3, 4, 5, 6, 7, 9, 10) : un composant fixé par construction, pas établi sur la trace

`classer.py` donne `comp = 'qualificatifs_portee'` à **toute** ligne C3/C4 (3050 sur 3050 dans `typologie.jsonl`).
C'est la conséquence de la règle d'ordre du § 1 (le lecteur et les qualificatifs passent avant la compilation). Le titre
du § 3, « composant principal = qualificatifs/portée », est donc une conséquence de la définition, pas un constat.

Mon critère est contrefactuel : si on corrige ce composant, l'écart disparaît-il ? Pour ces 8 items, non. Le code
resterait faux, même avec une portée correcte et même si le texte décrivait l'image.

- Items 1, 3, 5, 9 : 71H17 « David and Jonathan » vient de « Bethsabée … vue par David ». Le seul `nom(DAVID)` suffit,
  parce que la compilation réduit la disjonction au nom (`personne_heritee_non_liee`). Un titre lu correctement comme
  désignation donnerait encore ce code faux.
- Item 7. Contre-exemple exécutable : 73D68 (« events … around Jerusalem at the moment of Christ's death ») sort en **C1 sur 60 des 64 lignes (59 `conditionnel`, 1 `incomplet`), et de même en C2**. Il passe par le seul membre `type(event)`, sans
  titre ni sujet (`R3_mesures/complet/brut/M0/C1.jsonl`, notation 73D68). La portée n'y est pour rien ; la faute est
  dans la compilation.
- Item 6. 11I62(DAVID)41 « David penitent » est compilé en `nom(v(p),['DAVID'])` au statut `compilee`, avec
  `raisons []` (`base_mesure_r3/requetes_index.pl:17895`). « penitent » est mis en `Compatible` (`definitions_index.pl:90140`).
  L'attribut est donc perdu **sans être déclaré**. Les secondaires de l'architecte (`designation` seul) ne le disent
  pas. La même forme touche 61 codes anglais (« St. Barnabas preaching » donne `nom(BARNABAS)`, « most important deeds of
  Thoth » donne `nom(THOTH)`, tous `compilee`, `[]`). Voir ESCALADES.md, point d.
- Item 10. Le seul membre `type(épouse)` suffit (`non_lie`). L'appui femme > épouse est discutable, mais il n'est pas
  absurde.

Avis : c'est un désaccord de critère, pas de lecture de la trace. Ma liste de fautes contient bien la portée en
secondaire. Mais avec la règle d'ordre, « portée » devient une étiquette uniforme pour C3/C4. Elle masque que la
compilation suffit à produire ces faux, et la conclusion du § 3 sur le composant à corriger en dépend.

### D2. Classe des appuis polysémiques en C3/C4 (items 23, 24, 25, 26) et mécanisme en C1 (27, 28)

Dans les quatre cas, la preuve minimale tient sur **un seul** appui `chemin` sous `hyp(lecture_sens)`, et le sens n'est
pas dans le texte : loss vient de « Sacrifice », mouvement de « tête », document de « Retour », classe de « État ». C'est
exactement la définition N : `appui_par_sens_polysemique`.

`classer.py` ne peut pas attribuer cette classe en C3/C4 : la branche C3/C4 n'a pas d'issue `appui_par_sens_polysemique`.
En C1/C2, elle ne l'attribue que si la forme n'est ni une disjonction ni un libellé tronqué. D'où un seul cas en C1, et
zéro en C3/C4. Dans `typologie.jsonl` (M0, complet), **2287** codes C3/C4 (1762 + 525) appuyés seulement par `chemin`
sous `lecture_sens` sont rangés en `requete_affaiblie` ou en `transfert_titre_vers_figure`. Tous ne prennent pas un
mauvais sens ; il faudrait juger chaque cas. Mais la classe est sous-comptée par construction, et les effectifs du § 3
(« requete_affaiblie 723/1437 ») l'absorbent.

Pour 27 et 28, l'architecte retient le mécanisme M2 (disjonction à un membre) et la compilation ; je retiens K. Les deux
fautes sont présentes, et le § 5 le dit lui-même (« requête monoatomique faible × hyperonymie non désambiguïsée »).
Selon sa règle d'ordre, son choix est cohérent. Le mien suit le critère contrefactuel : « temps ← hommes » et « tribu ←
homme » sont des appuis sans fondement, quelle que soit la forme de la requête.

### D3. Item 4 : `recit_reduit_a_un_nom` appliqué à un code qui n'est pas un récit

11D14 (« prefigurations of Christ, Christ and his prefigurations ») n'est ni un récit ni un épisode. Or la définition du
§ 2 exige un « code de récit (ou d'épisode avec un nom) ». La règle `nom_seul_disjonction → recit_reduit_a_un_nom` de
`classer.py` ne regarde pas la nature du code. Selon le § 2, la classe est `requete_affaiblie_a_la_compilation`
(disjonction de mots satisfaite par un seul membre).

### D4. Items 12 et 13 : la règle d'ordre de l'architecte n'est pas appliquée à ses propres omissions

- Item 12. Le graphe porte `propriete(q_1_5, e_1_6, armoure)`, un lemme malformé. C'est une faute du lecteur, la
  première de la chaîne. L'architecte la met en secondaire et retient K. De plus, la définition « omission : K » suppose
  « la requête et le graphe sont corrects », ce qui n'est pas le cas ici. Le motif reste juste sur le fond : il faudrait
  aussi la dérivation armoured > armour.
- Item 13. Le graphe porte `coin > counting` : le participe est attaché comme propriété de « coin », ce qui est une faute
  d'attachement du lecteur. J'ai retenu la compilation (« counting, calculating » est compilé en **conjonction**
  `type(counting) ∧ evenement(calculate)`, ce que le motif ne dit pas). Selon sa propre règle, l'architecte aurait dû
  retenir le lecteur.

### D5. Item 16 : inférence de scène, pas compilation

Le texte n'a aucun mot pour « boire » (« a glass raised »). Le motif de l'architecte le reconnaît (« inférence »). Selon
la définition N : `omission_inference_de_scene` (« aucun mot du texte ne la porte »), c'est la classe principale. La
catégorie grammaticale de `type(drinking)` ne change rien, puisqu'aucun mot ne pourrait la satisfaire.

### Détails sans effet sur la classe

- Item 17. Le motif dit « man>old », mais le graphe porte `man > older` (comparatif non lemmatisé). Même décomposée en
  tête et propriété, la requête n'aboutirait pas. C'est une faute secondaire du lecteur, omise.
- Items 2 et 8. L'exclusion « not in biblical context » n'est pas représentée (`exclusion_non_representee`), alors que
  le texte est biblique. Le code est faux même si l'image montrait Joseph ou David. Les secondaires l'omettent.
- Items 11 et 21. La sonde montre que `type(nimbe)` est lui-même `inconnue` : le graphe a `nimbé` ou `nimber` en
  propriété. Corriger le conjoint tilde ne suffirait pas. L'architecte a bien mis K en secondaire.

## 3. Avis sur la fiabilité de la typologie

1. **La forme et la classe sont fiables pour les classes fortes.** C'est le cas de `identification_par_le_titre`,
   `recit_reduit_a_un_nom` (sous la réserve D3), des omissions de compilation, du délai et de l'artefact de mesure. Les
   faits cités se vérifient sur la trace. J'ai recompté 604 codes, 1770 codes, les 5 interdits et +0,003 du rappel (ii),
   sans écart.
2. **Le composant principal en C3/C4 n'est pas une mesure** : il vaut `qualificatifs_portee` par une règle du code. La
   phrase « composant principal = qualificatifs/portée » ne doit pas guider à elle seule la priorité des corrections. Le
   contre-exemple 73D68 (C1 : 60 lignes sur 64) montre que la compilation produit ces faux sans titre.
3. **La classe `appui_par_sens_polysemique` est sous-comptée par construction**, jusqu'à 2287 cas en C3/C4. Les
   effectifs du § 3 et du § 5 sont à lire comme des effectifs par forme, pas comme des effectifs par cause.
4. **Les classes du § 2 ne s'excluent pas** : `attribution_sans_figuration` englobe tout C3/C4, et `requete_affaiblie`
   recoupe `recit`, `identification` et `transfert`. Sans ordre de priorité écrit dans le § 2, deux classeurs honnêtes
   divergent, comme mes 7 désaccords de classe le montrent.
5. **La règle d'ordre du § 1 n'est pas appliquée de façon uniforme** : les omissions classées à la main (12, 13, 17)
   l'enfreignent.
6. **L'échantillon n'est qu'à moitié aveugle** : le motif et le sous-mécanisme sont visibles pour 14 items sur 30.

Conclusion : la typologie est utilisable pour décrire **ce qui** se passe (formes, effectifs, sous-mécanismes
d'omission). Elle n'est pas encore fiable pour dire **quel composant corriger d'abord**. À décider par l'orchestrateur :
(A) garder la règle « première faute de la chaîne » en la déclarant comme convention, et ajouter un champ contrefactuel
(« faux même avec ce composant corrigé ») ; ou (B) remplacer le composant principal par la faute suffisante, et refaire
le classement de C3/C4.
