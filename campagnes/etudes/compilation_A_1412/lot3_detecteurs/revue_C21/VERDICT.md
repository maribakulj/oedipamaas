# Revue sémantique ciblée de C21 : « avec », « with » réduits au rôle `instrument` (lot 3, 16/12)

Rôle : auditeur sémantique (`semantic-auditor`). Rien n'est modifié : ni le dépôt, ni les worktrees, ni l'index, ni les
références. Aucun K Iconclass n'est chargé.

**Entrées, en lecture seule** (empreintes sha256, 16 premiers caractères) :
- `SPEC_LOT3_DETECTEURS.md` (309954d0…), § 2 C21 et § 5 ;
- `conventions_moteur_guide/ANALYSE.md` (cefbe87b…), § 1, § 5.1 à § 5.3, et sa méthode (`contre_modeles/cm.pl`) ;
- le guide v2.1 (`banc/guide_v2_1/GUIDE_ANNOTATION.md`, 37b1fc51…), § 3.5, § 3.6, § 5.6 ;
- `TYPOLOGIE.md` (§ 2 et § 3.5–3.6) ;
- `lot3_mesures/prepositions_lieu/lignes_compilee_lieu_instrument.tsv` (82a90254…) et `atomes.tsv` ;
- le code du commit 068e367, extrait par `git archive` du worktree `/home/user/oedipamaas-lot3-wt`. Le fichier
  `interpretation.pl` (c418b0df…) n'y est pas modifié. Les modifications du lot 3, non commitées, ne touchent pas
  `graphe_requete/4`.

## 0. Résultat en bref

| point | verdict |
|---|---|
| 1. Q_s ⊑ Φ pour « with » / « avec » réduits à `instrument` | **Non conforme.** Six contre-modèles exécutés couvrent les trois lectures que le guide donne à « with » : `co_agent` (§ 3.5), compagnon (§ 3.6) et `instrument` (§ 5.6). Pour chacun, la Q_s d'un libellé réel a sur le contre-modèle le même statut que sur le libellé lui-même (`etablie`, ou `etablie_sous_hypotheses`). Pourtant Φ est fausse dans la scène que décrit le texte. |
| 2. Activation de C21 | **À activer sur les 71 lignes.** Aucun sous-ensemble définissable sans K n'est exempt. Le critère de l'animé échoue dans les deux sens. **Doute** sur 5 lignes, des constructions absolues sur une partie du corps (§ 3) : rien n'y établit Q_s ⊑ Φ, mais aucun contre-modèle n'y isole la réduction. Je recommande de les garder sous C21 ; les options sont au § 3. |
| 3. Classement | **P7 par analogie : « relation généralisée »**, comme C20. S'y ajoute un **changement de rattachement** (de la figure à l'événement, comme H4) pour les lectures de compagnon et pour les constructions absolues. Une ligne, 49M52, porte en plus une déformation distincte (§ 4). |

## 1. Les contre-modèles exécutés

**Méthode.** C'est celle d'ANALYSE § 5.1, avec le lecteur réel au lieu d'un graphe écrit à la main.
- **Q_s** est le graphe que le lecteur (`interpretation.pl`, UDPipe 1, modèles UD 2.5) tire du libellé Iconclass. Il
  devient une requête par `requetes_iconclass:graphe_requete/4`.
- **G** est le graphe que le même lecteur écrit pour un texte. Ce texte décrit vraiment une scène où Φ est fausse.
- **Le noyau** est `satisfaction.pl`, avec un K jouet : `k_c21`, celui des tests (`connaissances_gen`, où tout mot est
  son propre concept), adapté en 0.4 pour fr et en.
  - Il ne change qu'une ligne : la clé d'un nom est la normalisation du moteur (`noms_propres:normaliser_nom/2`). Avec
    `upcase_atom/2`, « Lévite » donnait LÉVITE contre LEVITE dans Q_s.
  - Il ne contient aucune relation entre rôles ni entre prépositions.
- **Deux contrôles par contre-modèle :**
  - **la référence** : le libellé lui-même, lu comme un texte. Le contre-modèle atteint le même statut ;
  - **le témoin** : le même contenu sans « with » / « avec » devant X. Q_s n'y est pas établie, ce qui montre que le
    contre-modèle tient à la réduction.
- **Fichiers :** `contre_modeles/cm_c21.pl`, `contre_modeles/k_c21.pl` et `contre_modeles/cm_c21.out`. La sortie est
  celle de l'exécution, telle quelle.

| | ligne (lecture de Φ, guide v2.1) | libellé → Q_s (atome en cause) | texte du contre-modèle | référence | contre-modèle | témoin |
|---|---|---|---|---|---|---|
| CM1 | 71H1441 en, `co_agent` (§ 3.5) | « David speaks with Goliath » → `role(speak, instrument, Goliath)` | « David speaks with Saul, with Goliath in the background. » | `etablie_sous_hypotheses` | **`etablie_sous_hypotheses`** | `inconnue` |
| CM2 | 71C112 fr, `co_agent` (§ 3.5) | « Abraham dialoguant avec Dieu » → `role(dialoguer, instrument, Dieu)` | « Abraham dialoguant avec un ange, avec Dieu dans les nuées » | `etablie_sous_hypotheses` | **`etablie_sous_hypotheses`** | `inconnue` |
| CM3 | 71F452 fr, compagnon (§ 3.6) | « le prêtre Lévite part avec les Danites » → `role(partir, instrument, Danites)` | « Le prêtre Lévite part sans eux, avec les Danites endormis dans la maison. » | `etablie_sous_hypotheses` | **`etablie_sous_hypotheses`** | `inconnue` |
| CM4 | 94B162 en, compagnon (§ 3.6) | « Theseus marches with an army against Creon » → `role(march, instrument, army)` | « Theseus marches with an army against Creon watching him from the walls. » | `etablie_sous_hypotheses` | **`etablie_sous_hypotheses`** | `inconnue` |
| CM5 | 96A3431 en, `instrument` (§ 5.6) | « Mithra stabs a bull with a dagger » (la principale du libellé) → `role(stab, instrument, dagger)` | « Mithra stabs a bull with a sword, with a dagger in his belt. » | `etablie` | **`etablie`** | `inconnue` |
| CM6 | 45B413 fr, `instrument` (§ 5.6) | « saluer avec le drapeau » → `role(saluer, instrument, drapeau)` | « saluer avec la main, avec le drapeau à terre » | `etablie` | **`etablie`** | `inconnue` |

**Pourquoi Φ est fausse dans chaque scène.** Le texte est vrai de la scène, et le contenu qui exclut Φ y est explicite.
- **CM1.** David parle à Saül ; Goliath, au fond, ne prend pas part à la parole.
- **CM2.** L'interlocuteur est l'ange ; Dieu est dans les nuées.
- **CM3.** Le prêtre part « sans eux » ; les Danites dorment dans la maison et ne l'accompagnent pas.
- **CM4.** L'armée regarde Thésée depuis les murs ; elle ne marche pas avec lui.
- **CM5.** Mithra frappe avec l'épée ; le poignard reste à la ceinture.
- **CM6.** On salue de la main ; le drapeau est à terre.

**Le lecteur.** Il lit le second complément en « with » / « avec » comme `obl` du verbe, d'où `role(V, instrument, X)`
(`role_syntaxique/6`, l. 412–418). Ce complément est une construction absolue : X, plus un lieu ou un prédicat.

**Les hypothèses.** La seule hypothèse des preuves `etablie_sous_hypotheses` est
`distinction_supposee` entre deux noms propres. C'est l'atome `distincts` de Q_s. Elle est la même sur la référence ;
elle ne tient pas à « with ».

**La correspondance avec l'index.** Les positions des variables de Q_s sont celles d'`atomes.tsv` pour CM1, CM2, CM3,
CM4 et CM6 :
- CM1, 71H1441 en : `v_1_2`, `e_1_4` ;
- CM2, 71C112 fr : `v_1_2`, `e_1_4` ;
- CM3, 71F452 fr : `v_1_4`, `e_1_7` ;
- CM4, 94B162 en : `v_1_2`, `e_1_5` ;
- CM6, 45B413 fr : `v_1_1`, `e_1_4`.

Pour CM5, la lecture brute du libellé entier rattache « with a dagger » au taureau (`relation`). L'index, qui part de la
lecture corrigée, a `role(v_1_9, instrument, e_1_14)`. Je prends donc la principale, dont l'atome en cause est le même.

**Le comparateur du noyau** (fin de `cm_c21.out`) confronte Q_s à chaque forme de Φ que le guide écrit :

| Φ comparée à Q_s | verdict |
|---|---|
| `co_agent` | hors du langage (`role_inconnu(co_agent)`) |
| sa q_ref, où le guide écrit `agent` (limite L5) | `incomparables` |
| `relation(figure, with, X)` (§ 3.6) | `incomparables` |
| `instrument` (§ 5.6) | `equivalentes` |

L'équivalence avec la forme `instrument` est syntaxique : c'est la même écriture. Elle n'empêche pas CM5 et CM6. Dans
S_noyau, `instrument` ne signifie pas « l'instrument ». Le lecteur l'écrit pour **tout** complément en « avec » / « with »
d'un verbe ; sa dénotation effective est « complément en with de l'événement ». τ envoie `co_agent`, la relation de
compagnon, `instrument` et la construction absolue sur le même atome : τ n'est pas injective sur ce que Φ distingue.
Donc τ(Φ) ⋢ Φ, et la règle de sûreté (ANALYSE § 1) n'est pas satisfaite. C'est la même structure que
« devant » / « derrière » ; ici, les lectures confondues sont celles d'une seule préposition.

## 2. Verdict sur l'activation

**C21 est à activer sur les 71 lignes** : 41 en, 30 fr, soit 52 notations. `classement_71.tsv` donne, ligne par ligne,
la lecture du guide et le contre-modèle qui s'applique. Ce classement est mon jugement, non une mesure :

| lecture du guide | lignes | contre-modèle |
|---|---|---|
| `co_agent` (§ 3.5) | 31 | exécutés : CM1, CM2 |
| compagnon (§ 3.6) | 2 | exécutés : CM3, CM4 |
| `instrument` (§ 5.6) | 21 | exécutés : CM5, CM6 |
| ambiguë | 5 | selon la lecture (voir ci-dessous) |
| autre | 7 | motif seul (voir ci-dessous) |
| absolue, sur une partie du corps | 5 | aucun : le doute du § 3 |

- **Les lignes ambiguës** : 34A41 et 34A42 en / fr (instrument ou compagnon), 71G11431 fr (`co_agent` ou compagnon).
  Chaque lecture admissible a son contre-modèle. Par supervaluation, Q_s ⊑ Φ doit valoir pour chacune.
- **Les lignes « autre »** : un thème (47E241), une matière (73E232), un co-thème (73F2254), une locution (71A7121 en /
  fr), un attribut (47H462), et 49M52. Le même motif s'y applique (un second « with X » circonstanciel sur le même
  verbe), mais il n'est pas exécuté ligne par ligne.

**Pourquoi aucun sous-ensemble n'est exempt.**
1. **Le motif est général.** Pour tout verbe V et tout complément X, un texte « A V … with Y, with X + lieu ou
   prédicat » fait écrire au lecteur `role(V, instrument, X)`, et la scène peut contredire n'importe quelle lecture de
   Φ. La construction ne dépend ni du verbe ni du nom.
2. **Le critère de l'animé échoue dans les deux sens.**
   - Des compléments animés tombent sous des contre-modèles : Goliath, Dieu, les Danites, l'armée.
   - Des animés peuvent être des instruments : « earning money with bear » (34A41).
   - Des inanimés peuvent être des compagnons : guide § 3.6, « Christ with craftsman's tools ».
   - L'exemption d'un sous-ensemble défini par l'animé ne serait donc pas sûre.
3. **Connaître la lecture ne servirait pas non plus.** Distinguer les lectures demande des cadres de verbes (K). Et
   même connue, chaque lecture a son contre-modèle : une exemption « par lecture » serait fausse aussi.

**Remarque sur l'exception de C21.** Elle exempte un atome si Q_s garde `relation(_, with, X)` sur X lui-même. Elle ne
touche aujourd'hui aucune ligne `compilee` : pour 71E133, « with Moses » est gardé et « with a sacrifice » est perdu, et
la raison est bien émise. Mais elle ne vérifie pas le rattachement de la relation (la figure, ou une autre tête). À
surveiller si une ligne y tombe ; ce n'est pas un écart aujourd'hui.

## 3. Le doute : cinq constructions absolues sur une partie du corps (à décider)

Les lignes :
- 26C6 en et fr, « blowing with rounded cheeks » ;
- 31A2361 en, « with uplifted upper part of the body » ;
- 31A2365 en et fr, « with hands under / derrière the head ».

Ce que montre la revue :
- **Aucun contre-modèle n'y isole la réduction.** Les autres sens de « with » (`co_agent`, instrument) ne sont pas
  plausibles avec ces noms et ces verbes. Et le guide (§ 3.6, `lex:with`) ne sépare pas « ce que la figure a » de « ce
  qui l'accompagne ».
- **Un contre-modèle passe par le possesseur implicite** : « lying on the back with the hands of an angel under the
  head ». Il tient à la perte du lien entre la partie du corps et la figure (type P3), non à la préposition.
- **Q_s ⊑ Φ n'y est pas établie pour autant.**
  - Q_s n'a pas de figure.
  - Elle remplace la relation de la figure par un rôle de l'événement.
  - L'équivalence demande le postulat d'ANALYSE § 5.2 pour un événement statique : le complément de l'événement est
    celui de son porteur. C'est un postulat, non une règle écrite.
  - Prise à la lettre (« les mains sont l'instrument de la position couchée »), Q_s est même une déformation.

Options :
- **(A) Garder ces 5 lignes sous C21.** C'est ma recommandation : la ligne ne peut pas être `compilee` sans le postulat,
  et le détecteur dit vrai (la préposition est effacée). Le coût est de 5 lignes.
- **(B) Les exempter par une condition écrite, sans K :**
  - X est dans une liste fermée de noms de parties du corps ;
  - X porte son propre prédicat (`amod`, `nmod`, `acl`) ;
  - et le postulat de rattachement statique est admis par décision.

  Cela demande une décision (le postulat) et une liste à attester. Je ne la recommande pas dans ce lot.

## 4. Classement typologique

- **Lecture opérationnelle**, celle de S_noyau, où `instrument` dénote « complément en with de l'événement » :
  - la préposition et son sens sont effacés, et Φ ⊑ Q_s, au rattachement près : **P7 par analogie, effet A** ;
  - c'est la classe « relation généralisée » que la spécification propose pour TYPOLOGIE (§ 4), la même que C20.
- **Lectures de compagnon (§ 3.6) et constructions absolues** : la relation de la figure devient un rôle de
  l'événement. C'est un **changement de rattachement**, comme H4.
  - Exécuté : `incomparables` contre `relation(figure, with, X)`.
  - Sans postulat, aucune inclusion : **D**.
- **Lecture littérale du nom de rôle** (`instrument` = l'instrument) : pour les lignes `co_agent` et compagnon, c'est un
  **rôle substitué**, une déformation (D) que TYPOLOGIE ne nomme pas (la plus proche est P5).
  - Je ne retiens pas cette lecture : le même lecteur écrit le texte et le libellé, et S_noyau fixe le sens de l'atome
    par sa production.
  - Mais elle montre que le nom `instrument` est trompeur. Le graphe d'un texte comme CM5 affirme « le poignard est
    l'instrument », ce que le texte ne dit pas.
- **49M52** « book with clasps » : C21 y émet à bon droit, mais la perte principale est ailleurs. « book » est lu comme
  un verbe (`v_1_1`), ce qui est une déformation distincte, non examinée ici.

## 5. Constats pour l'orchestrateur (non tranchés)

1. **Garder la préposition ne suffit pas pour « with ».**
   - La direction F-33 (« garder la préposition ») ne suffirait pas pour les lectures `co_agent` et `instrument`. Les
     textes de CM1, CM2, CM5 et CM6 contiennent littéralement « with X ». Une Q_s qui garderait `relation(_, with, X)`,
     ou un rôle `with`, y serait aussi établie, alors que Φ est fausse.
   - Pour « with », la perte est celle du **sens** de la préposition (`co_agent`, compagnon, instrument, absolu), non
     seulement celle du mot. Pour le lieu, garder « devant » suffit à le séparer de « derrière ».
   - À porter au dossier de F-33 : la récupération de ces lignes demande un sens, ou le rattachement à la figure (guide
     § 3.6), et non le seul mot.
2. **Le nom `instrument` est trompeur pour le graphe d'un texte** (§ 4). C'est un point du lecteur, hors du lot 3. Les
   détecteurs C20 et C21 ne le corrigent pas, puisqu'ils ne touchent que le statut des requêtes.

## 6. Limites

- **Q_s est approchée.** Q_s est calculée par `graphe_requete/4` sur la lecture brute du libellé, non par
  `compiler/3`. Elle n'a donc ni lecture corrigée, ni héritage, ni C1 à C19.
  - L'atome en cause est le même que dans l'index pour CM1 à CM4 et CM6 (positions vérifiées dans `atomes.tsv`).
  - Pour CM5, c'est la principale du libellé.
  - Des atomes que la compilation complète ajouterait (noms hérités) ne changeraient pas le contre-modèle s'ils sont
    vrais de la scène. Je ne l'ai pas exécuté avec l'index, que je n'ai pas lu.
- **Le K jouet.** Il ne dit rien des sens. Un K réel pourrait rendre `etablie_sous_hypotheses` là où le jouet rend
  `etablie`, mais il n'a aucune relation entre `instrument` et un autre rôle : la réduction reste.
- **Les contre-modèles dépendent de l'analyse d'UDPipe.** Il faut que l'analyseur rattache le second « with » au verbe.
  Il suffit d'un texte qui le fait ; plusieurs essais rattachent autrement et ne sont pas retenus. Les brouillons sont
  dans `/home/user/scratch/semantic-auditor_c21/`.
