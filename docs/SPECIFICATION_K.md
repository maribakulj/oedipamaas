# La spécification de K, la base de connaissances fédérée (version 0.2, 29/11)

**Ce que c'est.** Le contrat unique, neutre et versionné de K, décidé par la propriétaire le 28/11
(`docs/ARCHITECTURE_LANGAGES.md`, § 4). Toute implémentation s'y conforme et cite la version de la spécification
qu'elle suit :
- le constructeur de K, en Prolog ;
- l'interface que consomme le noyau (`docs/NOYAU.md`, § 2) ;
- la syntaxe des connaissances de l'interpréteur de référence (`docs/LANGAGE_REFERENCE.md`, § 1.10), qui reste écrite
  indépendamment.

L'unité du langage ne garantit pas l'unité de la sémantique : c'est ce document qui la porte.

**Ce que ce n'est pas.** Ce n'est ni une ontologie générale, ni un dictionnaire, ni un raisonneur. K fédère des
ressources, garde la provenance de chacune, qualifie ce qu'elles proposent, et compile ce qui est qualifié vers le
noyau.

**Ses sources :**
- l'esquisse de `docs/MESURE_RESSOURCES_LEXICALES.md`, § 11 ;
- les décisions de la propriétaire du 28/11 ;
- le pilote de `docs/AUDIT_LANGAGES.md`, § 6, et la reproduction de ses problèmes (§ 6.1 ci-dessous).

**Les numéros de règle** sont stables. Une règle retirée garde son numéro, marqué « retiré ».

## 1. Les opérations, et ce qu'elles ont le droit de faire

K se construit en cinq opérations distinctes. **Aucune des quatre premières ne raisonne** : elles ne dérivent ni valeur
logique, ni statut de requête, ni preuve.

| opération | entrée | sortie | ce qu'elle peut faire | ce qu'elle ne fait jamais |
|---|---|---|---|---|
| **K1. importer** | un fichier de ressource | des entrées brutes, avec leur provenance | lire ; calculer l'empreinte du fichier effectivement lu ; signaler une erreur de syntaxe ou d'encodage | corriger, filtrer en silence, dédupliquer |
| **K2. transformer** | des entrées brutes | des entrées normalisées et des alignements proposés | calculer des clés (§ 4) ; aligner par une méthode déclarée ; voter | effacer la forme d'origine ; fusionner deux entrées ; donner un statut autre que `proposée` |
| **K3. valider** | les entrées, les alignements et les jugements | des violations d'invariants (§ 6) | contrôler, et échouer explicitement | réparer, ou ignorer une violation |
| **K4. compiler** | ce qui est validé | un module de faits pour le noyau, avec son manifeste | écrire des faits, avec la provenance et les versions | écrire un fait sans provenance, ou un fait dont le statut effectif ne le permet pas (§ 3.4) |
| **K5. raisonner** | le module compilé | — | c'est le noyau, hors de K | — |

**Une erreur est une erreur.** Un ensemble attendu vide, un fichier tronqué, une ligne mal formée ou une arité
inattendue arrêtent l'opération avec un message qui nomme la règle. Ils ne donnent jamais un code de sortie nul avec
une sortie vide.

## 2. Le modèle

### 2.1 Les ressources

Chaque ressource a :
- un `id` stable (`wordnet30`, `wolf`, `wonef_f`, `dbnary_fr`, `aat`, `joconde_th284`…) ;
- une `version`, prise telle quelle de la ressource (une chaîne, non interprétée) ;
- une `licence` exacte, avec ses obligations : attribution, partage à l'identique, et ce qui est permis pour la
  redistribution publique ;
- la `source` de téléchargement et sa date ;
- l'`empreinte` sha256 de chaque fichier lu.

### 2.2 Les entrées

**Une entrée** est ce qu'une ressource dit, à l'unité où elle le dit. C'est par exemple un littéral d'un synset WOLF,
un sens DBnary ou un concept de l'AAT. Elle a :
- `ressource` et `version` ;
- `id_origine`, l'identifiant dans la ressource, ou, à défaut, l'adresse de l'élément lu (fichier, ligne ou nœud) ;
- `forme_origine`, la chaîne telle que lue, octet pour octet après le décodage déclaré ;
- `provenance` : le fichier, son empreinte, la ligne ou le nœud ;
- ses attributs propres : la catégorie, la langue, les notes de la ressource (par exemple le `lnote` de WoNeF), sans
  interprétation.

**L'identité d'une entrée** est le triplet (`ressource`, `version`, `id_origine`). Elle ne passe jamais par une forme
normalisée. Quand la ressource ne donne pas d'identifiant à l'unité lue, comme un littéral WOLF dans son synset,
`id_origine` est l'identifiant de l'unité englobante suivi de la **forme d'origine exacte**, sans normalisation.

Il en découle trois choses :
- « Chose » et « chose », ou « été » en NFC et en NFD, sont deux entrées d'un même synset. Leur clé de vote commune les
  fait voter ensemble (§ 4), et la collision est rapportée (INV-N1). C'est la réponse à l'escalade du rapport de
  robustesse (§ 6.1).
- Deux entrées de même identité et de contenus différents sont une violation (INV-ID2).
- Deux entrées identiques en tout sont un doublon de la ressource : il est signalé et compté, jamais fusionné en silence
  (INV-ID3).

### 2.3 Les concepts

Un identifiant conceptuel est un espace de noms suivi d'un identifiant de la ressource : `wn30:02084071-n`,
`aat:300033618`, `joconde:th291/…`, `iconclass:…`. **Un identifiant conceptuel ne se dérive jamais d'une chaîne
normalisée** (§ 4).

Les concepts de travail `oc:` sont déclarés dans K. Chacun a sa glose, sa justification (le cas ou la règle qui en
demande la distinction) et ses alignements, eux-mêmes sourcés. On n'en crée que si un cas démontre le besoin de la
distinction.

### 2.4 Les relations

Une relation a :
- une `espece` : `lexicalisation` (une entrée vers un concept), `inclusion`, `partie`, `alias`, `distinction`,
  `incompatibilite` (indexée par le porteur, le moment et le contexte), `restriction_de_selection`, `typique` ou
  `alignement_concept` ;
- ses arguments ;
- sa `methode` : `lecture` (dite par la ressource elle-même), `alignement_automatique` (par un pivot, avec la règle),
  `vote` ou `redaction` ;
- sa provenance.

**Les espèces ne se mélangent pas.** L'antonymie de WordNet est une relation `typique` d'opposition proposée. Ce n'est
jamais une `incompatibilite` (`docs/INTERPRETATIONS_ADMISSIBLES.md`, § 6.1).

**Une attestation documentaire n'est pas une implication logique** (décision de la propriétaire du 29/11). Ce qu'une
ressource dit d'une relation, et ce que cette relation permet de déduire, sont deux choses distinctes.
- `skos:broader`, la hiérarchie d'Iconclass, l'hyperonymie de WordNet et l'inclusion logique ne sont pas
  interchangeables.
- Une relation lue dans une ressource garde son espèce d'origine :
  - `hierarchie_documentaire` pour `skos:broader`, `gvp:broader*` et les hiérarchies des thésaurus et d'Iconclass ;
  - `hyperonymie` pour WordNet ;
  - et ainsi de suite.
- **Elle n'entre dans l'ordre ⊑ du noyau (`inclusion`) que par une règle de passage déclarée.** Cette règle est
  versionnée et justifiée, et elle a ses contre-exemples. Par exemple : « l'hyperonymie nominale de WordNet 3.0, hors
  instances, vaut inclusion dans K1 ». Une hiérarchie documentaire n'y passe jamais sans une telle règle.
- **La règle de passage est elle-même une connaissance qualifiée** (§ 3), et le fait compilé cite la règle qui l'a fait
  passer.

**Le contrat de K s'aligne sur les constructions du langage de référence** (`docs/LANGAGE_REFERENCE.md`, § 1.10) :

| espèce de K | construction du langage | remarque |
|---|---|---|
| `inclusion` (après règle de passage) | `inclusion` | l'ordre ⊑ |
| `hyperonymie`, `hierarchie_documentaire` | aucune, tant qu'aucune règle de passage ne l'admet | attestation documentaire seulement |
| `partie` | `partie` | aucune règle de transfert en version 1 |
| `alias`, `distinction` | `alias`, `distinction` | portent sur des identifiants d'individus (§ 4), jamais sur des clés |
| `incompatibilite` | `incompatibilite`, indexée (porteur, moment, contexte) | un appui négatif attesté |
| `typique`, opposition | `typique`, `antonymie`, `opposition_typique` | une hypothèse, ou rien ; jamais une déduction |
| `restriction_de_selection` | `restriction_de_selection` | dans son domaine de validité |
| `regle_conditionnelle` | `regle` : `implication`, `condition_suffisante`, `condition_necessaire`, `consequence_conditionnelle` | les prémisses et la conclusion sont des structures du langage ; la contraposition seulement là où le langage la permet |
| `definition` | `definition` (suffisante, nécessaire, statuts) | les conditions nécessaires et suffisantes, chacune avec son statut |
| `lexicalisation`, `alignement_concept` | `sens` (K:sens), `equivalence` (après règle de passage) | un alignement est `proposée` par défaut |

Chaque fait compilé porte sa provenance (§ 2.2) et, s'il ne fonde qu'une hypothèse, la nature de cette hypothèse
(`connaissance_non_attestee`, ou `connaissance_contestee` pour une relation contestée, § 3.3).

**Les espaces d'identifiants propres sont gardés.** Les concepts de DBnary, de l'AAT et de Joconde restent dans leur
espace (`dbnary:`, `aat:`, `joconde:`). Ils ne sont pas projetés systématiquement sur WordNet. Un alignement vers
WordNet est une relation à part, proposée, qui ne remplace pas le concept d'origine.

### 2.5 L'origine d'une connaissance : un postulat de référence ou une ressource externe

La propriétaire a demandé de distinguer ces deux origines le 28/11. Chaque relation de K a une `origine` :
- **`ressource_externe`** : la relation vient d'une ressource (§ 2.1). Sa qualification suit le § 3 ;
- **`postulat_reference`** : la relation est un postulat de signification de la sémantique de référence (K\*,
  `docs/INTERPRETATIONS_ADMISSIBLES.md`, § 2.2 ; le guide d'annotation, § 1). Elle n'a pas besoin d'une ressource pour
  valoir au niveau (a). Elle doit en revanche être déclarée, avec :
  - son énoncé ;
  - sa justification ;
  - la version de la sémantique de référence qui l'admet ;
  - les cas qui l'emploient.
  - **ses contre-exemples :** au moins un cas où il ne doit pas s'appliquer, vérifié par un test (`LANGAGE_REFERENCE.md`,
    § 3.13, D5).

  Ce n'est jamais une correction ad hoc d'un banc : un postulat vaut pour tout son domaine. L'origine
  `postulat_reference` est validée par la propriétaire (29/11).

  Elle n'est **pas** `attestée` au sens du § 3 : ce statut est réservé à ce qu'une ressource ou une relecture nommée
  établit.

**Ce que cela règle,** sous réserve de la confirmation de la propriétaire. Les deux pilotes de représentation formelle
se sont heurtés à la même contradiction (`docs/mesures/FORMEL_BANCS.md`, § 2.2 ; `QUALIFICATION_DELEGATION.md`, § 2) :
- un postulat du guide (« tenir ⇒ avec ») est un `postulat_reference` ; il vaut au niveau (a) sans attestation ;
- au niveau (b), relatif à un K nommé, il ne vaut que si ce K l'inclut. Un K nommé dit lesquels il inclut.

## 3. La qualification : les jugements et les statuts

### 3.1 Trois statuts de qualification

`proposée`, `attestée` et `rejetée` qualifient une relation d'origine `ressource_externe`. Ce sont des statuts de
**qualification des connaissances**. Ils ne sont ni des valeurs logiques (V, F, B, N), ni des statuts de satisfaction
d'une requête (`etablie`, `ecartee`…), et ne s'y traduisent pas directement : le § 3.4 dit ce que le noyau en fait.

- **`proposée`** est le statut de tout ce que produit une méthode automatique : un alignement par pivot ou un vote.
- **`attestée`** ne s'obtient que de deux façons :
  - une relecture humaine nommée ;
  - une ressource dont le fait est une décision éditoriale humaine, comme un libellé de thésaurus pour son propre
    concept ou une hiérarchie interne à un thésaurus.
- **`rejetée`** est un fait positif : une relation examinée et refusée, avec la même traçabilité qu'une attestation.
  **Le rejet d'une inclusion n'est pas une preuve de disjonction entre les concepts.** Rejeter « A ⊑ B » n'établit ni
  « A et B incompatibles », ni « aucun A n'est B ». Le rejet retire la relation. Il ne crée aucun appui négatif.

### 3.2 Les jugements, conservés

**Un jugement** porte sur une relation. Il a :
- un `statut`, parmi les trois ;
- une `source`, une personne ou une ressource ;
- une `methode` ;
- un `perimetre` : la langue, le domaine, le contexte d'emploi ou le K nommé pour lequel il vaut ;
- une `version`, celle de la relation jugée et celle du guide de relecture ;
- une `date` et une `justification`.

**Les jugements ne s'écrasent jamais.** Un nouveau jugement s'ajoute. Les précédents restent, et leurs contradictions
aussi. L'historique est en ajout seul (INV-J1).

### 3.3 Le statut effectif

Le statut effectif d'une relation, pour un périmètre donné, se **calcule** sur l'ensemble de ses jugements par une
règle déclarée et versionnée. Il ne se stocke pas à la place des jugements.

**La règle de la version 0.1,** proposée et à confirmer :
1. sans jugement, le statut est `proposée` si la relation vient d'une méthode automatique, `attestée` si elle est une
   lecture d'une ressource éditoriale (§ 3.1) ;
2. avec des jugements de même périmètre qui s'accordent, le statut est le leur ;
3. avec des jugements de même périmètre qui se contredisent (`attestée` et `rejetée`), la relation est **contestée**
   (validé par la propriétaire le 29/11). Ce n'est pas un quatrième statut, mais un état du calcul. Une relation
   contestée :
   - **ne fonde qu'une hypothèse,** de nature `connaissance_contestee` ;
   - **ne sert jamais à éliminer une interprétation,** ni à certifier une conclusion inconditionnelle ;
   - **reste identifiable** dans les preuves, les traces et la sortie, avec les jugements qui la contredisent ;
4. un jugement d'un autre périmètre ne s'applique pas.

**L'adjudication d'une relation contestée** est un jugement de plus, qui ne remplace rien :
- **il porte la méthode `adjudication`,** l'adjudicateur nommé, les jugements qu'il départage (cités par leur empreinte),
  sa justification et sa date ;
- **la règle du statut effectif** donne à l'adjudication la préséance sur les jugements qu'elle cite, et sur eux seuls. Un
  jugement postérieur qui la contredit rouvre la contestation ;
- **l'historique reste complet** (INV-J1) : les jugements contredits restent lisibles et cités.

### 3.4 Ce que le noyau reçoit

| statut effectif | ce que la relation peut fonder |
|---|---|
| `attestée` | un appui certain, dans son périmètre |
| `proposée`, ou contestée | une hypothèse seulement, de nature `connaissance_non_attestee` pour une relation proposée, `connaissance_contestee` pour une relation contestée (§ 3.3 ; correction du 06/12, écart E5 de `NOYAU_0_4.md` : ce tableau disait `connaissance_non_attestee` dans les deux cas) (`LANGAGE_REFERENCE.md`, § 3.12, L7). Elle peut ordonner des hypothèses ; elle ne peut ni établir ni exclure |
| `rejetée` | rien : la relation n'est pas compilée comme appui. Le rejet est compilé comme fait de qualification, pour la trace |

Une relation d'origine `postulat_reference` n'est compilée que dans un K nommé qui la déclare (§ 2.5).

## 4. Les chaînes : formes d'origine et clés

**La forme d'origine est toujours gardée** (`forme_origine`, § 2.2). La normalisation ne la remplace pas. Elle calcule
des **clés**, chacune pour un usage, et n'efface aucune distinction sémantique ou documentaire.

| clé | usage | calcul (version 0.1) | ce qu'elle peut confondre |
|---|---|---|---|
| `cle_recherche` | trouver une entrée à partir d'un mot du texte | NFC, puis pliage de casse complet (Unicode CaseFolding, statut C et F), puis NFC ; toute suite de caractères `White_Space` (dont U+00A0) réduite à une espace U+0020 ; aucun retrait de diacritique ; pas de NFKC, qui confondrait des distinctions typographiques et documentaires | la casse, les variantes d'espace |
| `cle_vote` | compter les voix sur un même couple (forme, concept) | la `cle_recherche` | la même chose ; une confusion qui changerait un vote est rapportée (INV-N2) |
| identifiant conceptuel | désigner un concept | l'identifiant de la ressource (§ 2.3), jamais une chaîne normalisée | rien |
| identifiant d'individu | désigner un individu documenté (alias, distinction) | l'identifiant d'une ressource documentaire, ou un identifiant de K déclaré avec sa source | rien |

- **Une égalité de clés n'est jamais une preuve d'identité** (décision du 29/11). Paris, la ville, et Pâris, le berger
  troyen, écrit « Paris » dans les textes anglais, ont la même `cle_recherche` (`paris`) et sont deux individus. « Pâris »
  a une autre `cle_recherche` (`pâris`), puisque aucun diacritique n'est retiré ; il n'a la même clé que « Paris » que
  par la clé historique (`normaliser_nom`), que lit encore `K:cle_de_nom/2` (§ 7). `alias` et `distinction` portent sur des identifiants d'individus, et la clé ne
  sert qu'à trouver des candidats.
- **La normalisation historique (`normaliser_nom`) reste figée pour T1/T2.** Les index du nouveau moteur sont reconstruits
  avec ces clés, et versionnés.
- **Une collision est rapportée, pas fusionnée.** Deux formes d'origine différentes de même clé sont deux entrées, liées
  par leur clé commune (INV-N1).
- **Une forme suspecte est signalée, pas corrigée.** Un caractère de contrôle C1 (U+0080 à U+009F) dans une forme
  d'origine en est un exemple : c'est le cas des 16 entrées WOLF d'OMW où U+009C remplace « œ »
  (`docs/AUDIT_LANGAGES.md`, § 6.5). L'entrée garde sa forme d'origine et reçoit l'attribut `forme_suspecte`. Une
  correction éventuelle est une relation `proposée` vers la forme corrigée, avec sa raison (INV-N3).
- **La v1 du pilote divergeait** entre Python et Prolog sur « İ » : la mise en minuscules simple n'est pas le pliage
  complet. Le pliage complet est donc exigé, et un test le vérifie.

### 4 bis. Variantes d'orthographe françaises (1er janvier 2027 ; option, non qualifiée)

Sous `OEDIPAMAAS_VARIANTES_FR=1`, désactivée par défaut, un mot français qui n'a **aucun** sens dans K est aussi cherché sous ses
variantes : la ligature (« soeur » sous « sœur ») et l'alternance é/è des rectifications de 1990 (« sécheresse » sous « sècheresse »).
Les clés stockées ne changent pas. C'est un repli, jamais une addition : un mot qui a un sens n'acquiert rien, le fondement du lien
reste celui de la relation trouvée, et un inventaire trouvé ainsi n'est jamais complet.

- Mesure de développement : 17 mots gagnés sur 13 948 couples (catégorie, mot), aucun rapprochement faux relevé. Le volume de
  propositions monte nettement pour ces mots (« soeur » : 14 codes, puis 51) ; leur justesse n'est pas mesurée.
- **À décider avant toute activation avec un K qui déclare des inventaires complets** (aucun aujourd'hui) : texte « sœur », requête
  « soeur », lien attesté et mot du texte exhaustif donnent `etablie` au lieu d'`inconnue`, sans hypothèse. Soit on admet que les deux
  graphies sont le même mot, soit on exige une hypothèse « variante ».
- Une faute de saisie peut tomber sur un autre mot (« géne » pour « gêne », lu « gène »). « grèle » (26D2) est une faute du libellé et
  « maelström » (25H23141) n'a pas de règle : ils restent sans sens.

À part, et sans option, la compilation des libellés rend son lemme à un nom français au singulier coupé d'une lettre (« stratus » lu
« stratu ») : 23 libellés, 12 mots, tous relus (`analyse_corrigee.pl`, S3). Le trait Number=Sing de l'analyseur n'étant pas sûr, la liste
des mots changés se relit à chaque nouvelle base.

## 5. Les versions et le manifeste

- **La spécification** a une version, ici 0.2. Toute implémentation la cite. La règle du statut effectif (§ 3.3) et le
  calcul des clés (§ 4) ont leur propre version, ici 0.1.
- **Un K construit** a pour version l'empreinte de ses entrées : la version de la spécification, la version du
  constructeur, la liste des ressources avec leur version et l'empreinte de chaque fichier lu, la règle du statut
  effectif (§ 3.3), et le K nommé.
- **Le module compilé** porte cette version (`K:version/1`, `NOYAU.md`, § 2) et un manifeste qui l'énumère.
- **Un K nommé** (`NOTATION_REFERENCE.md`, § 5) est un ensemble de ressources, de statuts admis et de postulats de
  référence déclarés. K0-d30 en est un, historique : WordNet 3.0 et WOLF, tout en `proposée`.

## 6. Les invariants

Ce sont les contrôles de K3. Chaque violation nomme sa règle.

### 6.1 Ce que la reproduction du pilote a montré

La reproduction des problèmes du pilote a été faite le 28/11. Le rapport est
`/home/user/donnees/audit_langages/robustesse/RAPPORT.md`, avec ses reproductions et `rejouer_robustesse.sh`. Elle
montre que **le pilote prouve la faisabilité, pas la robustesse** : son accord à l'octet entre Python et Prolog tient à
ce que les données réelles ne contiennent ni virgule dans un lemme, ni doublon, ni séparateur dans un champ.

- **INV7 ne comparait jamais les versions,** seulement le nom de la ressource.
- **INV8 ne vérifiait pas l'exhaustivité d'un vote :** un vote supprimé ou amputé passait.
- **Les empreintes étaient recopiées du manifeste,** jamais calculées sur le fichier lu.
- **Les séparateurs n'étaient pas échappés.** Une virgule produit un faux positif. Une tabulation ou un retour à la
  ligne dans un littéral donne un K corrompu avec un code de sortie nul. U+0085, U+2028 et CRLF font diverger les deux
  langages. Un littéral vide plante d'un côté et crée une entrée vide de l'autre.
- **La provenance ne passait pas dans les faits compilés :** ni la ligne ou le nœud lu, ni l'identifiant d'origine, ni
  le sélecteur, ni les entrées d'un vote.
- **Une ligne d'arité fausse était ignorée en silence** côté Prolog.
- **Les données mal formées passaient.** Un XML tronqué ou un UTF-8 invalide ne donnait qu'un avertissement, et le
  résultat dépendait de la locale. Un fichier vide et une ressource sans entrée donnaient un code nul.
- **Les doublons divergeaient :** Python écrasait la dernière occurrence sans trace, Prolog gardait deux faits.
- **M01** (la source inexistante) : l'attendu écrit à la main donne INV1 et INV7 ; les deux implémentations donnent en
  plus INV8, parce que le vote qui cite l'entrée orpheline n'a plus de famille. La cascade dépendait des données. Ce
  résultat défavorable est **gardé** : l'attendu du pilote n'est pas modifié. La règle du § 6.2 fixe celui des
  implémentations futures.

### 6.2 Les violations primaires et dérivées

**Une violation est primaire ou dérivée.**
- **Elle est primaire** quand l'objet en cause viole l'invariant par lui-même.
- **Elle est dérivée** quand l'invariant ne peut pas être évalué, ou échoue, parce qu'un objet dont il dépend viole déjà
  un invariant. C'est le cas d'une entrée sans source déclarée, d'un alignement vers un pivot inconnu, ou d'un vote qui
  cite une entrée orpheline.

**Les violations dérivées sont toujours rapportées,** quelles que soient les données : un vote qui cite une entrée
orpheline viole INV-V1, qu'il cite ou non d'autres entrées de la même famille. Chacune nomme la violation primaire dont
elle dérive. On ne supprime aucune violation, et la cascade ne dépend jamais des données.

Pour M01, l'attendu d'une implémentation conforme à la version 0.1 est donc : INV-R1 primaire, puis INV-A1 et INV-V1
dérivées de celle-ci.

**L'alignement vers un pivot inconnu** (précision du 29/11) :
- si la ressource pivot n'est pas déclarée, la violation primaire est INV-R1, sur la référence au pivot ; INV-A1 et INV-A2
  en dérivent ;
- si le pivot est déclaré mais que la cible n'existe pas dans sa version citée, INV-A2 est primaire.

**Les signalements de données** (précision du 29/11). INV-N1, INV-N2, INV-N3 et INV-ID3 décrivent les données sans
qu'aucun objet soit fautif : deux formes de même clé, une forme suspecte, un doublon de la ressource. Ils ont la nature
`signalement`, et non `primaire`.
- Ils sont toujours rapportés et comptés, dans le rapport et dans le manifeste.
- Ils ne donnent pas, à eux seuls, le code de sortie 1. Un K dont la seule anomalie est un signalement sort avec le code 0.
- C'est ce qui garde au code 1 son sens : sur des données réelles, les signalements sont attendus (« Lion » et « lion »), et
  un code toujours égal à 1 masquerait une vraie violation.

### 6.3 La sérialisation et la lecture

- **Le format d'échange de K** entre les opérations, et le module compilé, sont des **termes Prolog** écrits avec
  quotation (`writeq`, ou `format` avec `~q`) et relus par `read_term`. Aucun format à séparateurs textuels n'est
  canonique, ce qui ferme les ambiguïtés du rapport (§ 4 de celui-ci). Un export à séparateurs (TSV) pour la lecture
  humaine est permis. Il est dérivé, jamais relu comme source.
- **Chaque format d'entrée a un lecteur qui déclare son encodage et ses fins de ligne.** Le résultat ne dépend pas de la
  locale. U+0085, U+2028 et U+2029, à l'intérieur d'un champ, sont des caractères, pas des fins de ligne. Les lecteurs des
  formats à lignes acceptent LF et CRLF : un CR immédiatement suivi de LF appartient à la fin de ligne. Tout autre CR est un
  caractère de contrôle de la forme (INV-N3).
- **L'en-tête d'un fichier WOLF est obligatoire :** la première ligne est une ligne `# …` ; toute autre première ligne est une erreur
  de lecture INV-R3 (code 2) qui nomme le fichier, jamais une ligne perdue en silence.
- **Un caractère de contrôle dans une forme d'origine** (catégorie Unicode Cc : C0 hors des fins de ligne du format, DEL
  U+007F, ou C1) la rend
  `forme_suspecte` (INV-N3). La forme est gardée telle quelle, échappée par la quotation.
- **Une forme d'origine vide, ou faite seulement d'espaces,** est une violation primaire (INV-E2). Elle n'est jamais une
  entrée vide.
- **Les termes Prolog relus sont vérifiés.** Le lecteur d'un fichier de K n'accepte qu'une liste déclarée de foncteurs, avec
  leur arité et le type de leurs arguments. Il refuse toute directive, tout terme hors de la liste et tout opérateur non
  déclaré (code 2). Il lit avec `read_term` et des options sûres, sans `consult`.
- **Les écritures sont atomiques.** Une sortie s'écrit dans un fichier temporaire du même dossier, est relue et vérifiée,
  puis renommée. Une sortie à moitié écrite n'existe jamais sous son nom final.
- **L'empreinte de ce qui est effectivement utilisé.** Le manifeste d'un K construit contient l'empreinte de chaque
  fichier lu, celle de l'ensemble des jugements utilisés, celle de la configuration effective (règles de passage, règle
  du statut effectif, K nommé, options), et celle du code du constructeur.
- **Le traitement par flux a ses jointures et ses index.** Une jointure entre deux sources lues par flux (une traduction
  vers son sens, une entrée vers son alignement) se fait par des fichiers intermédiaires triés et une fusion triée, ou
  par un index disque déclaré. On ne charge pas le graphe. Chaque index a son empreinte et sa version.
- **Les nœuds RDF anonymes ne sont pas supprimés sans examen de leur rôle.** Un nœud anonyme qui porte une relation
  réifiée (`vartrans:lexicalRel`, un sens imbriqué) peut avoir un rôle sémantique. Pour chaque motif de nœud anonyme,
  le lecteur en déclare le rôle :
  - soit il le représente, avec un identifiant dérivé stable : l'empreinte de son contenu et de son nœud parent ;
  - soit il le rapporte comme hors de l'extraction, avec la raison et le décompte.

  Un motif non déclaré est une erreur.
- **Un K qui a une violation primaire n'est pas chargeable** (précision du 29/11). Le constructeur l'écrit, pour le
  diagnostic, avec le compte de ses violations dans le manifeste. Le chargeur du noyau le refuse, d'après `violations.pl`
  et d'après ce compte, qui doivent s'accorder. Les signalements n'empêchent pas le chargement.
- **Le chargeur recalcule la vue du noyau.** À partir des faits de qualification de `k.pl` (relations, jugements résolus,
  entrées et leurs formes d'origine), il recalcule, par le code même du compilateur :
  - les clés ;
  - les inventaires et les mots retenus (§ 7.1) ;
  - les appuis visibles et les alias.

  Une vue compilée qui en diffère est refusée (INV-C3). Cela protège les faits dérivés contre une altération à
  empreintes recalculées.
- **Les faits d'entrée de `k.pl` sont protégés autrement** (vérification finale du 29/11-02/12) :
  - les jugements de `k.pl` sont comparés, au chargement, à la chaîne d'historique, à l'état que nomme le manifeste. Un
    jugement absent de la chaîne, ou différent, est refusé (INV-J1) ;
  - les autres entrées (entrées, alignements, sens ouverts, pivots, familles, individus) ne sont protégées que par la
    cohérence des empreintes. Une altération recalculée n'est détectable qu'en reconstruisant depuis les ressources :
    `construire.pl --verifier <sortie> --config <configuration>` reconstruit dans un dossier temporaire et compare `k.pl` à l'octet. **C'est une
    limite déclarée** : l'empreinte n'est pas une authentification.
- **Le chargeur revérifie INV-C3.** Tout appui compilé doit citer une relation dont la qualification compilée permet cet
  appui (§ 3.4), ou un postulat complet du K nommé (INV-P1). L'empreinte n'est pas une authentification : elle protège
  contre une altération incohérente, pas contre une altération recalculée.
- **L'historique des jugements est vérifié avant d'être prolongé.** Le constructeur compare l'historique qu'il relit à
  l'empreinte qu'en donne le manifeste précédent. Une différence est une violation INV-J1, et la construction ne réécrit
  pas l'historique sans le jugement disparu.
- **L'historique vit hors du dossier de sortie** (contre-revue du 29/11, N7). La configuration du K nommé déclare un
  fichier d'historique, en ajout seul, avec une chaîne d'empreintes : chaque ajout cite l'empreinte de l'état précédent.
  - Vider ou changer le dossier de sortie ne le perd pas.
  - Un historique absent, alors que la configuration en déclare un, est une violation INV-J1.
  - **Toute configuration déclare son historique,** ou déclare explicitement qu'elle n'en a pas, avec la raison
    (`historique(aucun, Raison)`, réservé aux configurations d'essai). Sinon, c'est une violation INV-J1.
  - **La tête de la chaîne est ancrée dans le dépôt.** La configuration déclare `historique_ancre(N, Empreinte)`, le bloc
    connu le plus récent. Une chaîne qui ne contient pas ce bloc à ce rang est une violation INV-J1, même quand la sortie
    a été vidée : une troncature ou une réécriture se voit donc sans le manifeste précédent.
    - Après un ajout, la construction rapporte la nouvelle tête.
    - Un historique déclaré sans ancre n'est admis qu'à son initialisation, quand la chaîne est encore vide. Ensuite,
      c'est une violation INV-J1.
    - L'ancre se met à jour par un commit, et l'historique de git garde alors la suite des ancres.
  - Un jugement qu'on veut corriger ne s'efface pas : il reçoit une adjudication qui le cite (§ 3.3).
- **Le constructeur relit ce qu'il a écrit.** Avant de livrer, il vérifie l'aller-retour : la relecture redonne les mêmes
  termes.
- **Les codes de sortie sont distincts :**

  | code | sens |
  |---|---|
  | 0 | succès, sans violation |
  | 1 | des violations d'invariants primaires ou dérivées, rapportées ; les signalements seuls ne la donnent pas (§ 6.2) |
  | 2 | une entrée illisible ou mal formée |
  | 3 | une erreur interne |

  Une construction qui trouve son dossier de sortie verrouillé par une autre construction vivante s'arrête avec le code 3
  et le message `sortie_verrouillee`, sans rien écrire. Un verrou dont le processus n'existe plus est repris, et c'est
  rapporté.

### 6.4 Les règles

| règle | énoncé |
|---|---|
| INV-R1 | toute entrée a une ressource déclarée, avec sa version, sa licence et sa famille |
| INV-R2 | l'empreinte enregistrée est celle du fichier **effectivement lu**, calculée à la lecture sur les octets lus ; une empreinte déclarée qui diffère est une violation |
| INV-R3 | une erreur de syntaxe ou de décodage est une erreur de lecture (code 2), jamais un avertissement |
| INV-ID1 | `id_origine` est non vide |
| INV-ID2 | deux entrées de même identité ont le même contenu |
| INV-ID3 | un doublon exact de la ressource est compté et rapporté, jamais fusionné en silence. C'est un signalement (§ 6.2). Le compte est celui des occurrences au-delà de la première, par ressource et par fichier |
| INV-A1 | tout alignement cite sa méthode, la version de la ressource source et celle du pivot. Elles se comparent par **égalité exacte des chaînes** à celles des ressources déclarées : une version qui diffère d'un caractère est une violation primaire INV-A1 (la ressource, elle, est déclarée) |
| INV-A2 | la cible d'un alignement existe dans la version citée du pivot |
| INV-V1 | **un vote est un fait dérivé, qui se recalcule.** Pour chaque couple (clé de vote, concept), l'ensemble de ses entrées et de ses familles est recalculé à partir des entrées et des alignements. Le vote enregistré doit lui être égal : il doit exister, citer toutes ses entrées et toutes ses familles, et rien d'autre. Deux versions d'une même ressource forment une seule famille |
| INV-V2 | un vote ne donne jamais un statut autre que `proposée` |
| INV-Q1 | `attestée` et `rejetée` ont une source et une méthode de relecture nommées. Une source vide, anonyme ou une méthode `aucune` est une violation primaire, et le jugement n'est pas recevable : il ne fonde aucun statut (un terme de jugement mal typé reste une erreur de lecture, code 2). Deux jugements de même contenu sont une violation, qui nomme les deux |
| INV-Q2 | aucune relation d'origine `postulat_reference` ne porte un statut de qualification |
| INV-P1 | un postulat de référence n'est compilé que s'il est complet : déclaré, avec son énoncé, sa justification, sa version, ses cas et au moins un contre-exemple (§ 2.5), et cité par le K nommé. Un postulat incomplet est une violation primaire, et il n'est pas compilé |
| INV-J1 | l'historique des jugements est en ajout seul. Un jugement disparu entre deux constructions, ou un historique qui ne correspond plus à l'empreinte du manifeste précédent, est une violation primaire : le jugement disparu est reporté, jamais effacé. Un jugement qui vise une relation absente du K est une violation primaire ; il est gardé, sans effet. Une adjudication qui cite un jugement inconnu, ou placé après elle, est une violation primaire INV-J1 (code 1) ; la citation est sans effet |
| INV-N1 | une collision de clés est rapportée |
| INV-N2 | une collision qui change un vote est rapportée avec le vote. Elle change le vote dès qu'elle change ses entrées, même à l'intérieur d'une seule famille |
| INV-N3 | une forme suspecte est signalée et gardée |
| INV-C1 | tout fait compilé porte l'identifiant de sa provenance, que le manifeste résout jusqu'au fichier lu (avec son empreinte), à la ligne ou au nœud, et à l'`id_origine` ; un vote compilé cite ses entrées |
| INV-C2 | le lecteur du module compilé vérifie l'arité de chaque fait, et refuse un fait inattendu (code 2). Un terme de K est clos : le lecteur refuse tout terme qui contient une variable (erreur de schéma `non_clos`), car des types à unification de tête (méthode, origine, localisation, statut, booléen, espèce d'individus) réussiraient sur une variable (07/12, décision de l'orchestrateur) |
| INV-C3 | aucun fait n'est compilé comme appui si son statut effectif ne le permet pas (§ 3.4) |
| INV-E1 | un ensemble attendu non vide qui est vide est une violation primaire (code 1). Les ensembles attendus sont déclarés par ressource : ses entrées, ses alignements, les lignes d'un fichier. Un K dont aucune relation n'est attestée n'est pas un ensemble vide fautif : K0-d30, tout en `proposée`, doit pouvoir se construire |
| INV-E2 | une forme d'origine vide ou faite seulement d'espaces est une violation primaire |
| INV-L1 | la licence de chaque ressource est vérifiée avant tout archivage public d'un fichier qui en dérive. La commande prend `--diffusion interne` (par défaut) ou `--diffusion publique`. En diffusion publique, une ressource dont la licence déclarée ne permet pas de diffuser ce qui en dérive est une violation primaire, et rien n'est écrit sous le nom final |

**Les tests d'une implémentation** reprennent les reproductions du rapport comme tests de non-régression, avec les
attendus de cette spécification.

## 7. La première implémentation verticale

Elle est validée par la propriétaire le 29/11. **Une chaîne complète sur un ensemble limité, mais représentatif, avant
toute importation générale :**
1. **importer,** par flux, des extraits déclarés de quatre sources :
   - WordNet 3.0 : un sous-arbre, avec l'hyperonymie ;
   - WOLF : les lexicalisations françaises de ce sous-arbre ;
   - DBnary français : les entrées et les traductions de ces lemmes ;
   - l'AAT : une facette proche, dans son espace propre, avec `broader` comme hiérarchie documentaire ;
2. **transformer :** les clés, les alignements par pivot (proposés) et le vote ;
3. **valider :** tous les invariants du § 6, avec les mutants du rapport de robustesse comme tests ;
4. **qualifier :** quelques jugements écrits à la main (une attestation, un rejet, une contestation, puis son
   adjudication), et quelques postulats de référence avec leurs contre-exemples ;
5. **compiler :** un module de faits avec son manifeste et ses empreintes, une règle de passage (hyperonymie vers
   inclusion), et l'interface `K:sens/3`, `K:sous/2`, `K:inclus/2`, `K:cle_de_nom/2`, `K:alias/2`,
   `K:distincts_documentes/3`, `K:version/1` (`NOYAU.md`, § 2) ;
6. **consommer :** le noyau, par `codage.pl`, code des descriptions de test avec ce K et le distingue du K historique.
   Le test de bout en bout vérifie :
   - qu'une connaissance proposée ou contestée ne fonde qu'une hypothèse, visible dans la preuve ;
   - qu'une hiérarchie documentaire seule n'établit rien ;
   - qu'une égalité de clés ne crée aucun alias.

**La syntaxe des configurations** (`config/2`, `historique/2`, `historique_ancre/2`, `--initialiser-historique`, le verrou
`.verrou`) est celle de l'implémentation, documentée dans `oedipamaas/k/README.md`. La spécification fixe les règles,
pas la forme des termes de configuration.

### 7.1 Le mode intérimaire `attestees_seules` (précision du 29/11, en attente de la propriétaire)

L'interface K du noyau (`NOYAU.md`, § 2) ne porte pas encore d'hypothèse de connaissance. La verticale ne peut donc pas
donner au noyau une relation proposée ou contestée comme hypothèse (§ 3.4). En attendant l'extension de cette interface,
elle est compilée dans un mode intérimaire, **qui ne doit jamais rendre une conclusion plus forte que le § 3.4 ne le
permet.** La revue de sûreté du 29/11 a montré qu'il suffit pour cela de rendre les relations non attestées invisibles :
- un mot qui a un sens attesté et d'autres sens proposés devenait monosémique pour le noyau ;
- « un agneau » établissait l'animal sans hypothèse, et « pas d'agneau » l'écartait.

Les règles du mode sont les suivantes.
1. **Seules les relations attestées et non contestées** sont des appuis, sur des jugements recevables (INV-Q1).
2. **Un mot n'est visible du noyau que si tout son inventaire de sens est attesté.**
   - L'inventaire d'une clé de recherche **dans une langue** (NOYAU 0.4, E1 ; remplace « toutes langues confondues » de la
     version 0.3 de cette règle) est l'ensemble de ses lexicalisations, toutes ressources confondues, dans cette langue,
     hormis celles dont le statut effectif est `rejetée`. « chair » (fr, la viande) ne rend plus « chair » (en)
     polysémique, ni retenu. Le fait `sens(L, Cat, Mot, N)` est porté par une ou plusieurs relations ; son fondement est
     `attestee` si l'une l'atteste et qu'aucune n'est contestée ou rejetée (NOYAU 0.4, § 1.2) : un sens que WOLF atteste et que
     DBnary propose aussi, pour le même concept, est un seul fait attesté.
   - Si une seule est proposée ou contestée, la clé n'a aucun sens visible. Elle est compilée comme fait de qualification,
     avec ses sens attestés et non attestés, et comptée au rapport.
   - Un tel mot ne fonde rien, ni positif ni négatif : c'est plus faible que le § 3.4, où il fonderait une hypothèse.
   - **L'inventaire se calcule sur les ressources lues en entier, pas sur l'extrait** (précision du 29/11, après la
     contre-revue). Les sens d'une clé comprennent :
     - ses sens hors de l'extrait ;
     - toute entrée de la ressource qui porte cette clé sans lexicalisation vers un concept de K. C'est le cas d'une
       entrée DBnary sans sens aligné, ou d'un nom propre homographe. Une telle entrée compte comme un sens ouvert, non
       attesté ;
     - chaque sens d'une entrée compté pour lui-même, sans être réduit à une seule lexicalisation.
     - un sens dont la seule lexicalisation est rejetée reste un sens ouvert. Le rejet dit que l'alignement est faux,
       pas que le sens n'existe pas.

     Une clé dont l'un de ces sens n'est pas attesté est retenue.
   - **Il reste une limite, relative au lexique déclaré.** Un sens qu'aucune ressource lue ne connaît n'entre pas dans
     l'inventaire. Un mot monosémique dans K est donc une certitude relative aux ressources déclarées. C'est la limite déjà
     déclarée de D30 pour le K historique, et la version du K la porte.
3. **Les postulats complets du K nommé restent visibles** (INV-P1). Le § 3.4 les rend visibles dans le K complet aussi :
   ce n'est donc pas un renforcement.
   - **Sauf pour un postulat qui porte sur une clé retenue :** il est retenu avec elle. Sinon, le postulat porté par l'atome
     du mot deviendrait certain pendant que les sens de ce mot sont masqués (contre-revue du 29/11, N2).
4. **Un alias ou une distinction ne sont émis que pour une clé non ambiguë au-delà des individus de K.**
   - `K:alias/2` et `K:distincts_documentes/3` portent sur des clés (`NOYAU.md`, § 2), et non sur des identifiants
     d'individus.
   - Une clé qui est aussi celle d'un lemme ou d'un libellé de l'une des ressources importées n'émet rien. Elle est
     rapportée comme ambiguë, avec sa cause.
5. **La langue d'une lexicalisation est gardée, et l'inventaire est par langue** (NOYAU 0.4, E1 ; remplace « l'union de
   toutes les langues » de la version 0.3). `K:sens/4` a une langue. Le mot retenu est `mot_retenu_k(Langue, Cat, Cle, Att, Non)`.
   Le rapport compte, par langue, les (langue, clé) retenus et ceux que E1 libère de l'union des langues.
6. **Le manifeste et `K:version/1` portent le mode, le périmètre et l'usage.** Le mode est lu dans le manifeste, et un mode inconnu est
   refusé. L'usage vaut `usage(tests)` quand un jugement vient d'un relecteur d'essai : un tel K ne sert qu'aux tests.

### 7.2 Les deux modes de NOYAU 0.4, et l'exhaustivité (NOYAU_0_4.md, § 1)

Le mode `attestees_seules` ci-dessus est gardé tel quel (mode conservateur de référence), à l'inventaire par langue près.
Un second mode, **`complet`**, rend visibles toutes les relations non rejetées, chacune avec son fondement
(`K:fondement/2` : `attestee`, `postulat` ou `hypothese(Nature, Provenance, conditions(Langue, Perimetre))`).
- **Le rejet** n'est compilé que comme trace (`sans_appui_k/6`). Une relation contestée est visible, de nature
  `connaissance_contestee`, et cite les jugements qui se contredisent.
- **Les alias et les distinctions d'individus** non rejetés (Q-A1 (a), 19/12) sont compilés en `complet` (`alias_k/5`, `distincts_k/5`, `distinction_individus_k/5`), proposés ou contestés, avec leur
  fondement `hypothese(connaissance_non_attestee | connaissance_contestee, ...)` ; en `attestees_seules`, seuls les attestés et non contestés le sont. Un alias non certain entre deux individus certainement
  distincts est admis (INV-K5 ne porte que sur les alias certains). **Limite (G-3) :** `individu(Id, Source, Noms)` n'a pas de statut par nom : aucune désignation (`designe_k`) proposée ou contestée n'est
  constructible, toutes restent attestées ; une désignation non attestée demandera une extension du format de configuration, à décider avant la campagne B si elle en a besoin.
- **Un sens ouvert** (une entrée sans lexicalisation non rejetée, un sens hors de l'extrait) est le nœud `ouvert(Id)` : il
  est visible (`ouvert_k/6`), de fondement `connaissance_non_attestee`, sans aucun pas (`sous`, `inclus`), et compte dans l'inventaire.
- **Le fondement d'un fait porté par plusieurs relations** suit NOYAU_0_4.md, § 1.2. Un postulat complet du K nommé fonde son
  fait, sauf si une relation l'atteste.
- **L'exhaustivité** : `exhaustif(sens(L, Cat, Mot))` n'est compilé que d'une source déclarée : une relation d'espèce
  `exhaustivite` (langue, catégorie, clé, liste des sens déclarés ; les sens ouverts s'écrivent `ouvert(Id)`), jugée comme toute relation ;
  un postulat du K nommé de même forme ; ou une règle d'exhaustivité (`regle_exhaustivite/7`, par ressource et par langue)
  attestée, qualifiée comme la règle de passage. Jamais de l'importation d'une ressource. **Aucune n'est attestée dans les
  configurations livrées** : les K livrés n'ont aucun `exhaustif`.
- **Invariants** : INV-X1 (un exhaustif de fondement `attestee` n'a que des membres de fondement `attestee` ; un inventaire dont
  un membre est fondé par un postulat ne peut être déclaré exhaustif que par un postulat) ; INV-X2 (la liste déclarée égale
  l'inventaire compilé, sinon le fait n'est pas compilé et la violation est rapportée) ; INV-K1 (`fondement/2` total et
  fonctionnel sur les faits visibles) ; INV-K2 (`inclus ⇒ sous`) ; INV-K3 (aucun atome n'est à la fois un nœud et un mot qui a des
  sens : un postulat dont un atome est un mot qui a des sens est une violation).
- **L'interface** : `sens/4`, `concept/1`, `sous/2` (= `inclus/2` : la lexicalisation n'est plus un pas), `inclus/2`,
  `exhaustif/1`, `fondement/2`, `perimetre/1`, `version/1` ; `cle_de_nom/2`, `alias/2`, `distincts_documentes/3` inchangés en tranche 1.
- **L'adaptateur du K historique** (`oedipamaas/k/adaptateur_historique.pl`) rend la même interface sur WordNet et WOLF ; ses
  options `exhaustivite(convention_d30)` et `wolf(convention_d30)` (comparaison avec 0.3 seulement) sont affichées dans `K:version/1`.

**Les jugements d'essai** ne disent que ce qui est vrai des ressources. Pour obtenir un exemple positif, on atteste des
sens réels ; on ne rejette jamais un sens réel pour rendre un mot monosémique. Un rejet d'essai ne porte que sur une
lexicalisation fausse, avec la raison.

**Ce qui reste à la propriétaire :**
- garder ce mode, ou déclarer un renforcement ;
- étendre l'interface du noyau pour qu'elle porte les hypothèses de connaissance (§ 3.4 ; c'est l'extension `K:fondement/2`
  de NOYAU 0.4) ;
- porter les alias sur des identifiants d'individus plutôt que sur des clés.

## 8. Ce qui reste ouvert

1. ~~Les invariants du pilote~~ : traités au § 6 (28/11).
2. ~~La règle du statut effectif~~ : l'état contesté est validé le 29/11 (§ 3.3).
3. ~~La lecture du § 2.5~~ : validée le 29/11.
4. **Les périmètres :** leur vocabulaire (langue, domaine, contexte) reste à fixer sur les premiers cas réels.
5. **Le format concret du module compilé et de son manifeste.** Il suivra l'interface du noyau. La mesure du 28/11 sur
   DBnary et l'AAT complets (`/home/user/donnees/audit_langages/echelle/RAPPORT.md`) en fixe déjà les contraintes :
   - **le traitement par flux est la règle de K1.**
     - Sur DBnary français (21,8 M triplets), le chargement intégral prend 322 s pour un pic de 5,2 Go, et sa première
       requête 25 s. Le flux, extraction ciblée comprise, prend 150 s pour 315 Mo. Ces 150 s viennent surtout de
       l'écriture, qui n'est pas optimisée, et le flux reste à 14 Mo sur l'ontolex seul.
     - Charger DBnary français et anglais ensemble fait planter SWI-Prolog vers 11 Go, par une erreur fatale et non par
       une exception.
     - Le chargement intégral n'est donc permis que pour une source petite, et jamais comme moyen d'extraire ;
   - **la lecture doit être exacte, et elle l'est.** Le flux, les requêtes sur le magasin et un comptage indépendant
     donnent des enregistrements identiques à l'octet ;
   - **les lecteurs RDF de SWI-Prolog sont trop indulgents pour INV-R3.**
     - Un octet UTF-8 invalide n'y est qu'un avertissement, et le triplet corrompu est livré.
     - Le message ne nomme pas le fichier.
     - Le décompte des erreurs n'est pas homogène entre Turtle et N-Triples.

     Le lecteur de K1 doit donc intercepter tous les messages d'erreur et d'avertissement (`message_hook`), les
     rattacher au fichier, et faire échouer la lecture (code 2) ;
   - **DBnary ne contient aucun lien vers un synset.** Le seul lien vers l'anglais est la traduction. Un alignement de
     DBnary vers WordNet est donc toujours un alignement par pivot, de méthode `alignement_automatique`, et `proposée` ;
   - **l'AAT ne porte sa version dans aucun triplet.** Sa `version` (§ 2.1) est la date `Last-Modified` de l'archive
     téléchargée, avec l'empreinte des fichiers ;
   - **les doublons de triplets existent dans les sources** : 604 257 dans l'AAT. Ils sont comptés et rapportés
     (INV-ID3), jamais écartés en silence ;
   - **les entrées anonymes** (66 534 nœuds sans IRI dans DBnary, imbriqués dans des relations lexicales) n'ont pas
     d'`id_origine` stable. Elles sont comptées et rapportées comme hors de l'extraction, et non retenues avec des
     identifiants de nœud anonyme ;
   - **une date anormale** (`dcterms:modified` postérieure au téléchargement) est rapportée et gardée telle quelle.
6. **La couche de licence de K.** L'audit du 28/11 (`/home/user/donnees/audit_licences/RAPPORT.md`) a trouvé :
   - **Joconde :** le ministère et data.gouv.fr disent Licence ouverte Etalab, alors que 13 des 16 exports portent
     `dcterms:rights "CC-BY-SA"`. C'est un champ libre de l'outil d'export, sans version ni URL. La recommandation est de
     traiter ces 13 listes comme CC-BY-SA pour toute diffusion publique de données dérivées, et d'écrire au Service des
     musées de France ; la décision revient à la propriétaire ;
   - **WoNeF :** deux licences discordantes, CC BY-SA 3.0 FR et LGPL-LR. Elle est traitée comme CC BY-SA en attendant
     les auteurs ;
   - **DBnary :** CC BY-SA 4.0 ;
   - **l'AAT :** ODC-By 1.0 ;
   - **Iconclass :** CC0 ;
   - **WOLF :** CeCILL-C ;
   - **WordNet** et **VerbNet** : des licences permissives, avec une notice obligatoire.

   Un K compilé et diffusé hérite donc d'obligations de **partage à l'identique** dès qu'il contient des dérivés de
   DBnary, de WoNeF ou des listes Joconde (si CC-BY-SA s'applique). Le manifeste de K doit les porter (§ 5), et une
   diffusion publique les vérifie (INV-L1).
