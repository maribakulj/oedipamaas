# Q-R5 : « un nom d'épisode ou une hyperonymie d'accomplissement ne fonde pas, à lui seul, l'accomplissement d'un événement »

Rôle : ingénieur Prolog (diagnostic et proposition). Date : 20/12. Code : `/home/user/oedipamaas`, branche `claude/project-thread-49r76j`, HEAD `32a8b298`.
Rien n'est commité ni modifié sur cette branche ; tout le travail est dans la copie `/home/user/wt-qr5` (branche locale `qr5`, non poussée).
Brouillons, sorties et scripts : `/home/user/brouillons/qr5/`. Données : étude E1 (`/home/user/donnees/etudes/chantier_r_2012/etudes_s9/E1/`, lue sans `cle_SCELLEE_E1.json`).
Moteur : base `/home/user/brouillons/r-tests/base` (copie en surcouche), `OEDIPAMAAS_INDEX_PERIME=accepter`, raisonneur noyau, budget 300000, même lot que E1 (81 documents : 66 du banc de développement, 15 sondes).

## 0. Synthèse

- **Causes.** Sur les 13 codes de E1 : 2 sont un *nom d'épisode* au sens strict (71C131 par « sacrifice », mot = type), 3 une *hyperonymie d'accomplissement* (31E1 par fall ⊑ die, deux fois ; 43C1131 par sacrifice ⊑ killing), 8 une *polysémie lexicale* (end, rest → death ; cadavre → mort ; sang → assassinat). Aucun ne passe par la normalisation des nominalisations (`normalisation.pl`, option `derivations(oui)`, inactive : 0 `conditionnel_par_derivation`). Les 13 sont des preuves acceptées par le vérificateur, au statut `conditionnel` ; 11 sur 13 reposent sur une hypothèse `lecture_sens` (`sens_suppose`), c'est-à-dire sur un sens choisi parmi d'autres, pas sur la couverture de tous les sens du mot.
- **Trois règles emboîtées**, toutes au même endroit : un plafond de statut sur les preuves d'un code, dans la couche `codage.pl` (à côté de R4 bis / `plafond_de_renforcement`), sans toucher au noyau 0.4 (`satisfaction.pl`), au vérificateur ni à l'oracle. Elles demandent un statut ou une raison nouvelle dans le protocole (voir § 5, décision) et une revue Opus (règle de statut).
  - **V1, hyperonymie d'accomplissement** : retire 3 codes (3 des 13). Perte sur codes `exact` ou `generalisation` : 0.
  - **V2, V1 + lecture supposée sur un atome d'accomplissement** : retire 28 codes (11 des 13 ; 17 autres, tous `hors_etalon` ou sans jugement). Perte `exact` / `generalisation` : 0.
  - **V3, V2 + nom d'épisode** (E1 classe (i) en entier) : retire 30 codes (13 des 13 ; 17 autres comme V2). Perte `exact` / `generalisation` : 0 sur le banc ; sur des témoins construits, V3 retire 71C131 pour « The sacrifice of Isaac by Abraham. » et 44G5111 pour « The murder of Abel by Cain. » (voir § 4.3).
- **Recommandation : V1 seule maintenant, sous un nom de raison explicite ; V2 comme option expérimentale, désactivée par défaut, à la manière de E2 ; pas V3.** V3 retire la lecture compositionnelle du nom d'épisode lui-même, ce qui contredit (a) du Q-R5 (« lecture compositionnelle provisoire ») et le canal exploratoire de Q-R0 (b) ; et 71C131 n'infère aucun accomplissement (le code *est* l'épisode). § 5 donne les risques et la décision qui reste à prendre.
- **Deux faits que l'orchestrateur doit voir.** (1) Les deux codes que l'étalon de développement interdit pour `accomplissement_presume` (73D662, 73D68 sur B059) ne sont atteints par aucune variante : leur preuve ne passe par aucun accomplissement lexical (type `croix`, type `événement`), c'est une sous-spécification de compilation de classes, hors Q-R5. (2) CHANTIER_R § 4.3 écrit que cette correction « demande l'aspect (`ancrage/2`) et vient avec lui, sans quoi elle retirerait des appariements justes sans cible mesurée » : les témoins du § 4.3 confirment le risque pour V2 et V3 (appariements légitimes perdus : « The assassination of Caesar » → 44G5111, « Caïn tue Abel » → 31E1, « La décapitation de saint Jean Baptiste » → 44G34) ; seule V1 évite cette perte sur les témoins, sauf 43C1131 via murder ⊑ killing (§ 4.3).

## 1. Où passe la preuve (fichier:ligne, HEAD `32a8b298`)

Chaîne commune aux 13 codes (aucune ligne n'est propre à un code) :

| étape | où | rôle |
|---|---|---|
| le libellé Iconclass devient un atome `type(v(E), N)` (nom) ou `evenement(v(V), P)` (verbe, gérondif ramené au verbe) | `requetes_iconclass.pl:446` (nom → `type`), `:452` (verbe → `evenement`), `:261` (`compiler_` de type `scene`) ; gérondif : `analyse_corrigee.pl` (F1) | un nom d'épisode du libellé (« sacrifice », « murder », « death ») devient un *type* d'entité ; « dying » devient l'événement `die` |
| le nom du texte satisfait le `type` (toute entité nominale, sans condition d'aspect) | `satisfaction.pl:812` (`appui_core … type(R,T) … pos`), `:852` (événement, `evenement(V,Pr)`) | l'entité « sacrifice » vaut un type `sacrifice` de la requête ; la portée `represente` ne distingue pas un nom d'événement d'un nom de chose |
| lien lexical mot → type : R1 (couverture : tous les sens du mot atteignent le type) ou R2 (lecture supposée : un chemin par sens, `chemin(W,Ch)`) | `satisfaction.pl:694-707` (`liens_pos_calcul`, R2 à `:705`), chemin canonique `:458`, pas d'hyperonymie `:446` (`pas_k … K:sous`) | R2 produit l'hypothèse `lecture_sens`, `sens_suppose(O,W,T)` (`satisfaction.pl:1403`) |
| `K:sous/2` = `hyp/2` et `ins/2` de WordNet | `connaissances_commun.pl:29` ; `k/adaptateur_historique.pl:84` ; données `wordnet.pl` (`hyp(202620213,200358431)` l. 300964, `hyp(100227595,100219012)` l. 213625, `hyp(100221178,100220522)` l. 213585, `hyp(113962765,113962498)` l. 280735) | l'hyperonymie ; les sens français sont ceux de WOLF (`ressources.pl` : `wolf(100221178,'sang')` l. 22399, `wolf(115123362,'cadavre')` l. 119403 et `'mort'` l. 119404) |
| le vérificateur recalcule le lien et exige, pour R2, l'hypothèse `lecture_sens` | `verificateur.pl:360` (`lien_lexical_valide`), `:415` (`hyp_requise`) | les 13 preuves sont `accepte` ; la valeur du statut est `conditionnel` |
| le statut du code | `codage.pl:256` (`suffisante_du_code`), `:400` (`statut_plafonne`), `:411` (`plafond_de_renforcement`), `:427` (`etablie_sous_hypotheses → conditionnel`) | aucune règle ne regarde la nature du type (accomplissement ou non) |

La requête compilée est dans la base (`requetes_index.pl`, générée) : une règle de compilation changerait l'index (reconstruction « quelques minutes » ; base périmée ici), pas seulement `requetes_iconclass.pl`.

## 2. Les 13 codes et leur cause

Dernière colonne : la règle qui retire le code. Atome : le jugement porteur ; chaîne : synsets WordNet 3.0 (S0 → … → Sn), 1 seul élément = sens du mot = nœud du type.

| # | document (langue) | code | atome du jugement | mot du texte, chaîne, lien | cause | retiré par |
|---|---|---|---|---|---|---|
| 1 | sonde S02 (fr) | 71C131 | `type(e_1_2, sacrifice)` | « sacrifice », [100130846] ; couverture (5 sens), `mot_egal_type` | **nom d'épisode** : le mot est le type. Aucun accomplissement n'est inféré : 71C131 *est* « le sacrifice d'Isaac » (requête `type + nom ISAAC + nom ABRAHAM`, compilation partielle). Ce que la mesure de E1 nomme présomption est ici la lecture compositionnelle elle-même | V3 |
| 2 | sonde S03 (en) | 71C131 | idem | idem | idem | V3 |
| 3 | sonde S03 (en) | 43C1131 | `type(e_1_2, kill)` (libellé « the kill (~ hunting) ») | « sacrifice », [100227595 (ritual killing), 100219012 (killing/kill)] ; `chemin`, `sens_suppose(e_1_2,sacrifice,kill)` | **hyperonymie d'accomplissement** nominale, avec polysémie : le 4e sens de « sacrifice » est un hyponyme de « kill » ; le libellé est de plus un homonyme de chasse (`~ hunting`) | V1, V2, V3 |
| 4 | B030 (en) | 31E1 | `evenement(v_1_1, die)` (libellé « dying », gérondif → verbe) | « fall » (« have fallen to the ground »), [202620213 (fall, 7e sens : mourir au combat), 200358431 (die)] ; `chemin`, `sens_suppose(v_3_6,fall,die)` | **hyperonymie d'accomplissement** verbale + polysémie | V1, V2, V3 |
| 5 | B058 (en) | 31E1 | idem | « fall », même chaîne | idem | V1, V2, V3 |
| 6 | B032 (en) | 11L541411 | `type(e_1_1, death)` (libellé « Death (as one of the Four Last Things) ») | « end » (« at one end of the table »), [114562960 (end/destruction/death)] ; `chemin`, `sens_suppose(e_3_3,end,death)` | **polysémie lexicale** : un sens de « end » est « death » (même synset) ; chaîne d'un seul nœud | V2, V3 |
| 7 | B032 (en) | 31F27 | idem | idem | idem | V2, V3 |
| 8 | B062 (en) | 11L541411 | `type(e_1_1, death)` | « rest » (« the rest of the rope »), [113962765 (rest/eternal rest), 113962498 (death)] ; `sens_suppose(e_1_24,rest,death)` | **polysémie lexicale** (sens « eternal rest » de « rest »), un pas d'hyperonymie qui n'est pas dans la liste d'accomplissement de E1 | V2, V3 |
| 9 | B062 (en) | 31F27 | idem | idem | idem | V2, V3 |
| 10 | B051 (fr) | 42D4 | `type(e_1_3, mort)` (libellé « after the death of one of the married couple ») | « cadavre », [115123362] ; `sens_suppose(e_2_31,cadavre,mort)` | **polysémie lexicale / synonymie WOLF** : « cadavre » et « mort » sont deux lemmes du même synset (« les morts »), alors que le libellé dit la mort (événement) | V2, V3 |
| 11 | B009 (fr) | 44G5111 | `type(e_1_1, assassinat)` (libellé « murder ») | « sang », [100221178 (bloodshed/gore), 100220522 (murder/slaying/execution)] ; `sens_suppose(e_2_20,sang,assassinat)` | **polysémie lexicale** : WOLF range « sang » dans le synset bloodshed, hyponyme de murder | V2, V3 |
| 12 | B041 (fr) | 44G5111 | idem | idem | idem | V2, V3 |
| 13 | B061 (fr) | 44G5111 | idem | idem | idem | V2, V3 |

Comptes par cause : nom d'épisode 2 ; hyperonymie d'accomplissement 3 ; polysémie lexicale 8. **Nominalisation : 0** comme cause. Les règles E1/E2 de `normalisation.pl:168` (événement → nom d'action) et `:178` (nom d'action → événement) existent mais n'agissent qu'avec l'option `derivations(oui)` (statut `conditionnel_par_derivation`) : aucun code de la sortie n'a ce statut. Le seul rôle d'une nominalisation est dans le libellé : un gérondif (« dying ») redevient verbe, et un nom (« sacrifice », « murder », « death ») reste un `type` ; le `type` (catégorie `n`) et l'`evenement` (catégorie `v`) ne se rejoignent jamais sans dérivation, ce qui explique pourquoi un nom d'épisode du texte ne satisfait que des `type`.

Trois remarques sur la mesure E1 :
1. Les codes 6 à 13 (8 sur 13) sont signalés par la classe (i) de E1 mais **ne sont pas des noms d'épisode** : le mot du texte n'est pas un nom d'événement (« end », « rest », « sang », « cadavre »). Ce qui est présumé est un *sens* du mot. Le moteur dit déjà qu'il suppose ce sens (`hyp(lecture_sens, sens_suppose(…))` dans chaque preuve) ; ce qui manque est que le sens supposé mène à un accomplissement.
2. 11 des 13 reposent sur R2 (`chemin`) ; seuls 71C131 ×2 reposent sur R1 (couverture).
3. Même chaîne, autres requêtes : les mêmes liens (end → death, sang → exécution, cadavre → mort, rest → death) soutiennent 14 autres codes de requêtes de type `classe` (31G3, 94F8, 94G, 44G321, 31E51, 31F), que la classe (i) de E1 ne voit pas parce qu'elle est limitée aux requêtes `scene` / `recit`. V2 les retire (§ 4).

## 3. Les règles

Toutes agissent sur la **preuve** d'un code déjà acceptée par le vérificateur. Elles sont écrites dans `oedipamaas/socle/presomption.pl` (nouveau module, copie de travail seulement) et branchées dans `codage:suffisante_du_code/8` (`codage.pl:256`), derrière la variable d'environnement `QR5_VARIANTE` (`v0`, absente = comportement d'avant, octet à octet : la base reproduit exactement les 13 430 statuts de la sortie E1). Un code dont **toutes** les preuves sont présomptives passe de `conditionnel` (ou `candidat`, `etablissable`, `etabli`) à `non_certifie` avec un détail vide. Une preuve est présomptive si **un** de ses jugements `j(_, Atome, appui(_,_,_,Lien))` l'est. Les listes fermées (synsets et lemmes d'accomplissement, noms d'épisode) sont celles de E1 (`LISTES.md`, gelées avant mesure, sha256 `95f28595…`), recopiées telles quelles dans le module ; aucune n'a été ajustée d'après les sorties.

- **V1, hyperonymie d'accomplissement.** Jugement sur `evenement(_,T)` ou `type(_,T)` dont le lien lexical a une chaîne de deux nœuds ou plus, qui finit sur un synset d'accomplissement (kill, die, murder, execute, destroy, defeat…) et dont le premier sens S0 n'est pas lui-même un synset d'accomplissement. L'exemption de S0 garde « murder ⊑ kill » (le mot affirme déjà l'accomplissement) ; elle n'a aucun effet sur le banc.
- **V2 = V1 + lecture supposée.** Jugement sur un atome d'accomplissement (type T dans les listes de lemmes d'accomplissement de E1 : die, kill, death, mort, assassinat…) dont le lien est `chemin(W,Ch)` (R2 : un sens supposé parmi d'autres) et non une couverture (R1 : tous les sens du mot mènent au type). Principe : un accomplissement ne repose pas sur un choix de sens.
- **V3 = V2 + nom d'épisode.** Jugement `type(_,N)` dont N est un nom d'épisode d'accomplissement de la liste de E1 (sacrifice, death, murder, assassinat, mort…), d'une requête de genre `scene` ou `recit`, quel que soit le lien (`mot_egal_type` compris). C'est exactement la classe (i) de E1.

| | lieu | touche le noyau 0.4 | touche le vérificateur | touche l'oracle | autre |
|---|---|---|---|---|---|
| V1, V2, V3 | `codage.pl`, couche « statut » (voisine de R4 bis, F-28) ; module `presomption.pl` | non : `satisfaction.pl` inchangé ; le noyau rend les mêmes preuves | non : les preuves sont toujours `accepte` ; le plafond est posé après | non (`tests/oracle/` compare `satisfaire`, pas le statut du code) | **protocole** : `statuts_noyau` (`protocole.pl:107`), `raison_fournie` (`sortie_noyau.pl`), `usage_d_un_code` (`sortie_noyau.pl:574`) ; `outils/bancs/mesurer_moteur.pl:159` et `outils/croise/croiser.pl:105` appellent `statut_plafonne/11` : la règle devrait y entrer pour que les outils et la commande restent d'accord |

Une règle de statut est un élément de certification (CLAUDE.md : « certification ») ; par prudence, la revue Opus ciblée s'applique. Ce que la copie fait avec `non_certifie` n'est qu'une marque de mesure : `non_certifie` a déjà un sens (le noyau n'a pas pu certifier) ; une vraie mise en œuvre demande un statut ou une raison de non-établissement nommée (par exemple `accomplissement_non_affirme`), donc un amendement de protocole (vocabulaire fermé) : décision.

Variantes écartées, avec la raison :
- **Au lecteur.** Marquer `non_ancre` (portée) une entité nom d'épisode (mécanisme de E2, `interpretation.pl`, `pn_ancrer`) donnerait l'effet de la composante « nom d'épisode » de V3, plus large (elle retirerait aussi les rôles et relations portés par l'entité) ; et ne verrait pas les 8 cas de polysémie (« end », « sang » ne sont pas des noms d'épisode). Même coût conceptuel que V3. Non implémentée.
- **À la compilation.** Marquer `type(e, sacrifice)` comme désignation exige un nouvel atome ou une nouvelle annotation du noyau, donc du vérificateur et de l'oracle (option (a) de E1) ; et la base compilée serait à reconstruire. Plus lourd, sans mesure possible sans nouvel atome.
- **Dans K.** Couper les arêtes `hyp` vers les synsets d'accomplissement retirerait aussi les chaînes légitimes (« murder » → kill) et agit sur tous les atomes, pas seulement ceux d'accomplissement. Non implémentée.
- **Hypothèse nommée** (option (c) de E1 : `accomplissement_presume` comme nature d'hypothèse). Conceptuellement la plus propre (aucun code retiré, la preuve reste, l'hypothèse est dite) mais touche `natures_hypotheses_1_1` (`protocole.pl:125`), `nature_dictee` et `forme_contenu` du vérificateur (`verificateur.pl:129, 249`) : noyau et vérificateur, donc décision conceptuelle et revue Opus. Non implémentée.

## 4. Effets mesurés

### 4.1 Banc R de développement et sondes (même lot que E1, 81 documents)

Base reproduite : 13 430 statuts, 13 383 codes ≥ conditionnel, identiques à la sortie de E1 (`sorties/base.jsonl`, comparaison automatique). Fichiers : `/home/user/brouillons/qr5/sorties/{base,v1,v2,v3}.jsonl`, `cmp_v{1,2,3}.json` (comparaison détaillée), `scripts/comparer.py`, `lancer.sh`.

| variante | codes ≥ conditionnel | retirés | dont des 13 | autres retirés | ajoutés | pertes `exact` / `generalisation` (258 codes) | retirés `hors_etalon` / sans jugement | documents en erreur |
|---|---|---|---|---|---|---|---|---|
| base | 13 383 | | | | | | | 0 |
| V1 | 13 380 | 3 | 3 | 0 | 0 | **0** | 2 / 1 | 0 |
| V2 | 13 355 | 28 | 11 | 17 | 0 | **0** | 23 / 5 | 0 |
| V3 | 13 353 | 30 | 13 | 17 | 0 | **0** | 23 / 7 | 0 |

- V1 : banc 2 (B030, B058), sonde 1 (S03). V2 : 25 sur le banc (13 en français, 12 en anglais) et 3 sur les sondes ; 13 documents touchés. V3 : 25 sur le banc, 5 sur les sondes (S02 et S03 : 71C131).
- Les 17 autres retirés de V2 sont tous `hors_etalon` ou sans jugement. Ce sont, pour 14 d'entre eux, les mêmes liens que les 13 sur des requêtes de type `classe` (44G321 par « sang », 31G3, 94F8, 94G par « end » et « rest », 31E51, 31F et 94G par « cadavre ») ; et 3 autres : 31E1 par « faire » (B005, `mourir`) et par « tuer » (S08), 45I7 par « kill » (S07, `defeat`).
- Aucun code ajouté, aucun changement de statut autre que ≥ conditionnel → `non_certifie`. Le statut des autres codes est inchangé.
- Les deux codes que l'étalon interdit pour `accomplissement_presume` (73D662, 73D68, B059) ne sont retirés par aucune variante : leur preuve ne contient aucun accomplissement lexical (type `croix` ; type `événement` par une chaîne de 5 nœuds depuis « force », « aide », « bois », « pleur »).
- Intervalle : 0 perte sur 258 codes `exact` ou `generalisation` donne une borne supérieure d'environ 1,4 % à 95 % (règle des trois). Le banc ne contient aucun nom d'épisode légitime en position de type (aucun texte ne dit « meurtre », « sacrifice », « mort » comme nom de scène) : il ne mesure donc pas le coût de V3. Le § 4.3 le fait sur des témoins.
- Coût : non mesuré (les quatre lancements ont tourné en parallèle ; le plafond ne fait que parcourir les jugements de preuves déjà calculées).

### 4.2 Suites plunit

Les 110 fichiers `tests/plunit/test_*.pl` ont été lancés **sans modification**, un processus par fichier (comme `tests/test_plunit.py`), sous **V3** (la plus large), avec la base de développement (copie de `/home/user/brouillons/r-tests/base`), `OEDIPAMAAS_INDEX_PERIME=accepter`, `OEDIPAMAAS_UDPIPE` et `OEDIPAMAAS_MODELES` de l'environnement. Sorties : `plunit_v3/` (une par fichier, `RESUME.txt`). 98 fichiers passent. 12 sortent en échec :

| fichier | échecs | avec la variante inactive (`v0`) | sur une copie intacte de HEAD | cause |
|---|---|---|---|---|
| `test_c24_parenthese_gabarit_spec.pl` | 13 | idem | idem | liste figée `C24_candidats.tsv` absente (le test dit qu'il échoue exprès) |
| `test_k_iconclass.pl` | 1 | idem | idem | `/home/user/donnees/k/iconclass_04/graines/graines.pl` absent |
| `test_k_verticale.pl` | erreur de mise en place | idem | idem | K `attestees_seules` absent |
| `test_index_fraicheur.pl` | 1 | idem | idem | la base servie est périmée (dérogation) : le test d'une chaîne à jour échoue |
| `test_inv_nec_base.pl` | 2 | idem | idem | index périmé (`inv_nec_ligne_sans_qn`) |
| `test_lot3_detecteurs_spec.pl` | 19 | idem | idem | lignes de l'index périmé |
| `test_preference.pl` | 4 | idem | idem | non examiné au-delà de l'identité des comptes |
| `test_preference_spec.pl` | 3 | idem | idem | idem |
| `test_sujets_impl.pl` | 1 | idem | idem | idem |
| `test_sujets_acceptation.pl` | 1 | idem | idem | idem |
| `test_usages.pl` | 1 (`la_sortie_1_2_privee_des_champs_ajoutes_est_la_sortie_1_1`) | idem | non lancé | idem |
| **`test_d_r_recit.pl`** | **1** : `d_r_r3_commande:r3_sortie_identique` | **passe** (18 tests) | non lancé (identique à v0) | **causé par la variante** |

Onze fichiers échouent donc de la même façon (mêmes comptes) avec ou sans le plafond, et sur HEAD intact pour dix d'entre eux : ce sont des échecs d'environnement ou de base périmée, pas des effets de Q-R5 (je ne les ai pas diagnostiqués plus avant). **Le seul test d'acceptation que le plafond casse est `r3_sortie_identique`** (`tests/plunit/test_d_r_recit.pl:354`) : il compare, champ par champ, la sortie de la commande sur `donnees_d_r/r3.entree.jsonl` à une référence figée avant le lot D-r (`r3.attendu_e0935dc.pl`). Le champ `codes` change :

| variante | documents en écart | codes en cause |
|---|---|---|
| V1 | nm9 (« Jonah was swallowed by a whale. ») | 45I7 et 45L41 par « swallow » ⊑ demolish ⊑ defeat (chaîne 201083769 → 201083373 → 201108148) |
| V2, V3 | nm4 (« David tue Goliath. »), nm8 (« Cain killed Abel. »), nm9 | 31E1 (tuer → mourir), 45I7 (kill → defeat), 45I7 et 45L41 |

Ces codes n'ont pas de sens pour ces phrases (45I7 « defeat after the battle », 45L41 « demolish of conquered city »), mais la référence est gelée, et « les références ne se modifient jamais d'après les sorties du moteur » : **un plafond actif par défaut casse ce test** ; seule une décision (re-figer la référence, avec justification) ou une mise en œuvre derrière une option, désactivée par défaut, le laisse passer. Les autres fichiers n'ont été lancés qu'avec V3 : V1 et V2 retirent un sous-ensemble des codes de V3, mais un test qui passe avec V3 n'est pas démontré passer avec V1 ou V2 (seul `test_d_r_recit.pl` a été lancé sous les trois). `test_presomption.pl` (brouillon, 12 tests : déterminisme, exemption de S0, un jugement sain sauve la preuve seulement si toutes les preuves du code ne sont pas présomptives) passe.

### 4.3 Témoins construits (illustratif, hors banc : 16 textes, `temoins.jsonl`, `sorties/tem_v{0..3}.jsonl`)

Ces textes ne sont pas un jugement de banc ; ils servent à voir ce que chaque règle coûte sur des phrases où le nom d'épisode ou le verbe d'accomplissement est employé légitimement. « Retirés » : codes ≥ conditionnel présents en V0 et absents de la variante.

| texte | V1 | V2 | V3 |
|---|---|---|---|
| « The murder of Abel by Cain. » | 43C1131 (murder ⊑ killing ⊑ kill, couverture) | idem | + **44G5111** (murder) |
| « Le meurtre d'Abel par Caïn. » | – | 44G321 (meurtre → exécution) | + **44G5111** |
| « The sacrifice of Isaac by Abraham. » | 43C1131 | idem | + **71C131** |
| « Le sacrifice d'Isaac par Abraham. » | – | – | **71C131** |
| « The death of Socrates. » | 43C1131 | idem | + 11L541411, 31F27 (death) |
| « La mort de Socrate. » | – | – | – |
| « Cain kills Abel with a club. » | – | **45I7** (kill → defeat, sens supposé) | idem |
| « Caïn tue Abel avec une massue. » | – | **31E1** (tuer → mourir, sens supposé) | idem |
| « Judith murders Holofernes in his tent. » | 43C1131 | idem | + 44G5111 |
| « The assassination of Caesar. » / « L'assassinat de César. » | 43C1131 / – | + **44G5111** / 44G321 | + 44G5111 (fr) |
| « The execution of Charles I. » | 43C1131 | + 44G5111 | + 44G34 |
| « La décapitation de saint Jean Baptiste. » | – | **44G34** (décapitation → peine de mort) | idem |
| trois descriptions de scène (Abraham et Isaac, l'homme mort) | – | – | – |
| (r3) « Jonah was swallowed by a whale. » | 45I7, 45L41 (swallow ⊑ demolish ⊑ defeat) | idem | idem |
| (r3) « David tue Goliath. » / « Cain killed Abel. » | – / – | 31E1 / 45I7 | idem |

Lecture : V1 retire peu de types de code sur ces textes (43C1131 et, pour « swallow », 45I7 et 45L41 ; 43C1131, « the kill ~ hunting », par le nom d'un meurtre ou d'un sacrifice : une hyperonymie de nom qui n'affirme pas l'accomplissement d'une chasse ; c'est précisément la cible). V2 retire en plus des appariements justes : « assassination » → 44G5111, « tue » → mourir, « décapitation » → peine de mort, parce que le mot a plusieurs sens et que R2 en suppose un seul ; ce n'est pas du bruit mais la règle « un accomplissement ne repose pas sur un choix de sens » appliquée à des mots dont tous les sens ne mènent pas au type. V3 retire 71C131 et 44G5111 des noms d'épisode eux-mêmes.

## 5. Recommandation et risques

**Recommandation.**
1. **V1, sous un statut ou une raison nommée, derrière une option désactivée par défaut au premier jalon** (le test d'acceptation `r3_sortie_identique` casse sinon, § 4.2). Cible exacte du Q-R5 (« hyperonymie d'accomplissement ne fonde pas l'accomplissement »), 3 codes de 13 383, 0 perte jugée, sur témoins elle ne retire que « the kill ~ hunting » (43C1131) et, pour « swallow », 45I7 et 45L41 (defeat, demolish : des codes sans rapport avec la phrase). C'est la seule variante défendable sans l'aspect.
2. **V2 comme option expérimentale désactivée par défaut**, à la manière de E2 (`--experience`, sortie identique à l'octet sans elle), pour mesurer la polysémie : elle retire 11 des 13 et, sur le banc, rien de jugé ; mais elle retire des appariements justes dès que le mot du texte est lui-même un nom ou un verbe d'accomplissement polysémique.
3. **Pas V3** : retirer le nom d'épisode lui-même fait perdre la lecture compositionnelle (Q-R5 (a)) et 71C131 pour le titre-type, sans accomplissement à retirer ; ce que décide Q-R5 pour la *désignation* est renvoyé à une étude séparée, dans le canal exploratoire (Q-R0 (b)).
4. **Ne pas compter 71C131 ×2 comme une présomption.** Le code n'infère aucun accomplissement. Si l'orchestrateur veut quand même qu'un nom d'épisode ne vale que sous hypothèse, c'est l'option (c) de E1 (hypothèse nommée) : elle garde le code et dit l'hypothèse, au prix du noyau et du vérificateur.

**Risques.**
- *Test d'acceptation.* Actif par défaut, tout plafond (V1 comprise) casse `d_r_r3_commande:r3_sortie_identique` (§ 4.2) ; il faut soit une option désactivée par défaut (sortie identique à l'octet sans elle, comme E2), soit la décision de re-figer cette référence, que ni un agent ni une sortie du moteur ne peut prendre.
- *Statut.* `non_certifie` est un marqueur de mesure, pas un statut correct. Une vraie mise en œuvre change le protocole (vocabulaire fermé), `statut_plafonne/11` (arité) et ses deux appelants hors commande (`mesurer_moteur.pl`, `croiser.pl`), et leurs tests ; la règle de statut doit recevoir la revue Opus.
- *Listes.* Les listes de E1 sont courtes et en deux langues (14 synsets de verbes, 7 de noms, 31 (en) + 26 (fr) noms d'épisode, 11 (en) + 14 (fr) verbes). Une famille absente (« noyade », « pendaison », « hang », « strangle ») n'est pas vue. Elles ont été écrites avant la mesure, mais sur le même banc que celui où on les évalue : une borne de 0 perte sur 258 n'est pas une preuve de généralité.
- *Retrait ≠ correction.* Retirer le code ne dit pas le texte : le moteur ne saura toujours pas qu'une chute (« fall ») est une chute et non une mort. L'aspect (`ancrage/2`) est la correction que CHANTIER_R § 4.3 réserve.
- *Principe de R2.* V2 sanctionne R2, c'est-à-dire presque tout ce que le moteur dit sous hypothèse de sens ; limitée à des atomes d'accomplissement, elle reste étroite, mais la liste des atomes détermine tout.
- *Aspect.* Aucune variante ne distingue « Abraham sacrifie Isaac » de « le sacrifice d'Isaac » : le texte du moteur ne lit pas l'aspect du nom.
- *Le jugement de E1.* Deux annotateurs (même famille de modèles, pas d'humain) disent qu'aucun des 13 textes n'affirme l'accomplissement. Pour les 8 cas de polysémie, la question n'est pas l'accomplissement mais le sens ; leur retrait relève d'une règle de polysémie (V2) et non d'une règle d'accomplissement.

**Décisions qui restent** : (0) V1 par défaut (re-figer `r3.attendu_e0935dc.pl` avec justification) ou en option ; (1) le nom du statut ou de la raison (`accomplissement_non_affirme`) et son entrée dans le protocole ; (2) V1 par défaut ou derrière une option ; V2 en option ; (3) le sort de 71C131 (compositionnel ou sous hypothèse) ; (4) si l'orchestrateur veut les listes de E1 comme ressource du moteur, qui les valide (elles sont une ressource lexicale, pas un résultat).

## 6. Reproduction

- Copie : `/home/user/wt-qr5` (branche locale `qr5`, rien de commité). Fichiers modifiés : `oedipamaas/socle/codage.pl` (3 lignes : `use_module(presomption, [])`, le troisième champ de `requete_compilee` lié à `Gq`, l'appel au plafond), nouveau `oedipamaas/socle/presomption.pl`. Patch : `/home/user/brouillons/qr5/qr5.patch`.
- Lancement : `QR5_VARIANTE=v1|v2|v3 /home/user/brouillons/qr5/lancer.sh NOM /home/user/wt-qr5 [ENTREES]` (même commande que `E1/scripts/lancer.sh`). Comparaison : `python3 -I scripts/comparer.py base.jsonl variante.jsonl`.
- Test du module (brouillon, non versionné) : `/home/user/brouillons/qr5/test_presomption.pl` (12 tests, passent).
- Chaînes des 13 : `raisons13.pl` (sortie : quelle règle retire quel code).
