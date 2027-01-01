# La fidélité de chaque version d'un libellé (option C de VER-26)

Règle programmée le 31/12, **sans aucune attestation active**. Cadre : VER-26, CLO-26, arbitrages du 31/12 (§ 3),
`docs/ARCHITECTURE_MULTILINGUE.md`. Code : `oedipamaas/socle/versions_libelle.pl`.

## 1. La règle

**L'état d'une version.** Pour une notation, chaque langue de l'édition chargée a un état et un seul :

| état | condition |
|---|---|
| `absente` | aucun libellé non vide |
| `contredite(Source)` | un libellé présent, dont un témoin de contenu établit l'erreur : un défaut établi du registre, ou une exclusion nommée et sourcée |
| `non_formalisee(Raison)` | un libellé présent, non contredit, sans définition compilée en entier |
| `formalisee` | un libellé présent, non contredit, de définition `compilee` |

Une absence n'est pas une contradiction, et une version non formalisée n'est ni l'une ni l'autre. Un texte identique à
celui d'une autre langue est signalé, sans effet : dans la famille étudiée, 1 252 des 1 272 libellés tchèques recopient
l'anglais ; ils ne le confirment pas.

**La décision**, pour un code prouvé par la définition en L_Q :
- la version L_Q est `formalisee` et **attestée** pour cette signature exacte, et la notation figure dans la liste figée de
  l'attestation : les autres versions ne bloquent plus
  (lemme R⁺ : une version suffisante établit le code) ;
- L_Q est `formalisee` et seule version présente : même effet (F∨) ;
- sinon chaque autre version présente bloque : c'est l'option A, toujours en vigueur par défaut.

**L'effet.** Sans décision favorable, `etabli` devient `etablissable`, avec la raison `version_non_etablie`. La règle ne
peut que retirer des `etabli`. Avant elle, le moteur n'appliquait pas VER-26 : approuver une famille aurait suffi.
Tant qu'aucune famille n'est approuvée, les codes sont inchangés.

**Ce qu'une attestation ne lève pas.** Elle porte sur le texte du libellé, lu à sa place dans la hiérarchie. Restent entiers la
fidélité de la définition compilée à ce texte, le sens du mot, les liens lexicaux, l'identité des entités et la lecture
de la notice.

## 2. Le fondement d'une attestation (C1 amendée)

L'architecture 0.3 demandait une documentation de l'éditeur ou une relecture humaine. Choix de l'orchestrateur, réversible,
d'après CLO-26 (la relecture humaine n'est pas une condition systématique) et la règle des contre-annotations par modèle :
une mesure à l'aveugle sur un tirage de la population peut fonder une attestation, **étiquetée « par modèle »**. Ce n'est pas
une validation scientifique indépendante. Même règle, même tirage et même seuil pour toute langue. Ce choix touche un
critère de qualification : il reste **provisoire et sans effet** tant que la propriétaire ne l'a pas décidé.

## 3. La mesure du 31/12

Famille : définitions compilées réduites à un seul type (`signature(_, type(v1,w1))`), base `base_ref_3112t` : 1 099 notations
en anglais, 1 081 en français. Critère fixé avant : au plus 4 versions infidèles ou indécidables sur 200, et 80 % des
erreurs de contrôle vues.

| | anglais | français | contrôles |
|---|---|---|---|
| mesure 1 | 1 / 200 | 3 / 200 | **non tenu** : 24 et 25 erreurs réelles vues sur 32 |
| mesure 2, tirage neuf | **0 / 200** | **5 / 200** | tenus : 14 / 15 défauts réels, 16 / 16 libellés élargis |

- **Anglais : attestable** pour cette famille. **Français : non attestable** ; la limite est dépassée d'un cas. Un arbitrage
  a compté (« étagère » pour « what-not ») ; les quatre autres fautes sont unanimes : « ponton » (45E511), « compte »
  (46B3211), « custode » (11Q71431), « automate » pour « zombie » (13B451).
- La mesure 1 cachait la langue des textes : un libellé français écrit en anglais y passait pour fidèle. Le
  protocole 2, écrit avant son tirage, l'affiche.
- Allemand et italien, mesure 1 : 4 et 6 fautes sur 200 dans l'échantillon anglais, 9 et 6 dans le français.
  Les versions qui bloquent aujourd'hui contredisent donc rarement les autres.

**Volume** (codes de P-1 après la PR 172, bornes supérieures ; aucune autre condition n'est levée) : 99 codes anglais sur T-c5
et 451 sur les notices passeraient la condition des versions, contre 0 avec l'option A ; 0 code français.

**Limites.** Les annotateurs sont deux instances d'un même modèle (740 types égaux sur 746) : leurs erreurs peuvent être
communes. Le concept d'une notation n'est connu que par ses versions et sa place. Si les autres langues ont été
traduites de l'anglais, une erreur de l'anglais s'y propage et devient invisible : le 0 / 200 anglais est à lire
ainsi, non comme une préséance.

## 4. L'examen exhaustif des éléments naturels (1/1/2027)

Liste figée de 69 notations (Iconclass 25F, 25G, 25H, 26, 34B), proposée par le chantier du chemin complet sur la justesse
des codes, sans regarder la fidélité des libellés. Toutes sont jugées, dans les deux langues : rien n'est extrapolé, et le
5 / 200 français reste acquis pour la famille entière. Méthode écrite avant les feuilles : deux annotateurs de modèles
différents, à l'aveugle ; un seul refus exclut la version, sans adjudication.

| | anglais | français |
|---|---|---|
| versions attestables | **69 / 69** | **67 / 69** |
| erreurs de contrôle vues | 12 / 12 | 28 / 28, dont 16 défauts réels du registre |

- **Exclues en français** : 25F714 (« mites » pour *mites*, les acariens) et 26D42 (« glaçon » pour *icicle*, trop large).
- **Gardée** : 25F34, « hiboux » pour *owls*, plus étroit : ce qui montre un hibou montre bien le sujet ; le français trouvera moins
  de cas.
- **Ce que les contrôles ne montrent pas.** Les 12 contrôles anglais sont des erreurs grossières fabriquées (texte du parent ou d'une
  sœur), et aucun des 16 défauts français réels n'est dans ces cinq branches. Les deux fautes trouvées sont plus fines (faux ami, mot
  trop large). 40 sur 40 ne mesure donc pas la capacité à voir une faute fine, et même pour les erreurs grossières laisse
  possible, à 95 %, jusqu'à 22 % de manqués en anglais et 10 % en français.
- **Ce n'est pas un jeu neuf** : 50 des 69 notations figuraient déjà dans les feuilles des mesures 1 et 2 (26D42 y était déjà
  fautive), et 9 des 16 défauts avaient déjà servi. Les annotateurs, eux, étaient neufs.
- **Liste choisie après coup** : les éléments naturels ont été retenus après lecture de la justesse des codes par branche.
- **Autres limites** : jugements par modèle, le modèle de chaque annotateur étant connu par la configuration de l'agent et non par
  une transcription ; une erreur commune à toutes les versions reste invisible. La définition compilée, le sens du mot et la
  lecture des notices ne sont pas examinés ici.

## 5. Avant toute activation

1. L'identité et l'empreinte de la politique des versions dans la sortie (I-3), avec l'état des versions par code : fait en
   protocole 1.10 (`versions.politique.versions_attestees`, `codes[].versions_libelle` ; `docs/INTEGRATION_NOYAU.md`).
2. Une **population figée** par attestation : fait. `version_attestee(Signature, L, notations(Ns), qualification(Id, Date, Ref))`, liste
   obligatoire, publiée et couverte par l'empreinte de la politique ; une notation hors de la liste n'est pas couverte.
3. Une édition complète, contrôlée au manifeste : une langue manquante ferait croire une version seule.
4. Les notations trouvées fautives entrent comme exclusions, avec leur source.
5. Le registre des défauts chargé est celui de la base servie.
6. La décision de la propriétaire sur le fondement « par modèle » (§ 2), de préférence après un contrôle par fautes fines (faux amis, mots
   voisins) dans ces branches et dans les deux langues.

Pour le français, un nouveau tirage demande un changement de méthode décidé d'avance, par exemple une population
resserrée par un critère mécanique qui ne prenne aucune langue pour référence.

Données, protocoles, feuilles, clés, jugements et revue : `/mnt/project-files/versions_ver26_3112/`.
