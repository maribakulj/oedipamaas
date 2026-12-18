# Chantier R, phase R4a : propositions d'architecture, version 2 (après l'étude contradictoire)

Rôle : formal-architect. Cette version **remplace** `PROPOSITIONS.md` (v1), que je garde inchangé. Elle répond :

- aux 32 objections de `R4_contradiction/CONTRADICTION.md` ;
- à la vérification des références (`R4_architectures/REFERENCES_VERIFIEES.md`) ;
- aux deux faits confirmés par la vérification de la typologie.

Je n'ai rien modifié dans le dépôt, le worktree, le banc, l'étalon, la référence ni les mesures, et je n'ai rien lu de
scellé.

**Exécutions.** J'ai lancé avec `LANG=C.UTF-8 LC_ALL=C.UTF-8` et `ulimit -v 7300000` :

- les neuf contre-modèles de l'étude contradictoire : tous rendent ce qu'elle annonce ;
- mes esquisses v1 : inchangées ;
- `esquisses_v2.pl` (nouveau) :
  - D-R1, contrôlé pour chaque option de Q-R2 ;
  - B1, avec sa restriction nommée et un vérificateur indépendant, qui rejette le mutant de l'étude contradictoire ;
  - la relation figure/récit, désormais fonctionnelle sur les 16 couples de valeurs.

J'ai aussi revérifié trois faits dans les fichiers :

- `oedipamaas.pl:1319-1324` concatène « Titre. Description » ;
- `r_1_10` est bien `pos/affirme/represente` dans le graphe C2 de fils-prodigue-taverne-F6.en ;
- deux assertions `designation_individu` valent `vrai` en développement (mort-harold-F7, fr et en).

---

## 0. Changements de la v1 à la v2

| # | v1 | v2 | objections |
|---|---|---|---|
| 1 | NI présentée comme « la forme précise de NT » | NT = NI **et** NT-desc. NI ne couvre pas le récit que la description rapporte. NI stricte devient une **proposition**, soumise à la propriétaire (Q-R0) | O2, O4 |
| 2 | D garde le titre et la description dans une même analyse | **D0** : titre et sujet analysés à part, hors du processus de figure (S0). Le processus de figure ne reçoit que la description | O1, O8, O14, H1 |
| 3 | `texte` + `notice` laissé comme « risque résiduel » | D0 ferme ce chemin selon l'option choisie en Q-R2. D-R1 est contrôlé pour chaque option. X1 compte C4 sous la forme `texte` + `notice`, à tolérance nulle | O5, O25, O21, H2 |
| 4 | aucun traitement du récit rapporté dans une description | **lot D-r (NT-desc)** : la portée `source` est posée par une liste déclarée de marqueurs ; les tests sont S09, S12, S13 et X-desc ; le reste est déclaré hors garantie (Q-R13) | O2, H3 |
| 5 | § 2.3 : « théorème de découpage » appliqué au code | trois niveaux séparés : le théorème (spécification, ensembles réponses), un **lemme de pertinence** démontré pour l'exécution Prolog, et X0, qui fait foi. NI se réalise d'abord **par isolement de processus** (S3′). Conditions S0 à S6 | O3, références § 2 |
| 6 | R-PROJ « ne fait que baisser les statuts » | faux : un statut peut monter, de B à V, comme pour R-ANT. Tests P6 et P7 ajoutés. R-PROJ est **différé jusqu'à `ancrage/2`** : par modalité, il perd l'appariement juste projet↔projet, sans cible mesurée | O6, O7, O9 |
| 7 | D en un bloc | quatre lots mesurés à part : D0 (routage), D-r (récit rapporté), D-c (compilation des récits, chantier A), D-p (aspect, après `ancrage/2`) | O7 |
| 8 | sujet routé avec la modalité `titre` | le sujet n'entre plus dans le graphe figuré (S0). Il est lu dans `doc` comme déclaration (D6), sans modalité d'emprunt | O8 |
| 9 | A complet en premier | **A⁻ d'abord** : un canal des sujets déclarés, dans un processus séparé (c'est la D24 de PLAN_V1, non tranchée). `lettre` attend un lecteur de titres. `cmp` attend `ancrage/2` | alternative § 4 de l'étude, O12, H8 |
| 10 | statut `designe` sans hypothèse | statut le plus fort pour un titre : `designe_sous_hypothese(usage_conventionnel)`. `declare` seulement quand le sujet cite la référence de l'épisode. Liste d'exclusion des libellés défectueux | O10, H5, H7, Q-R15 |
| 11 | normalisation des titres non spécifiée | règles de normalisation déclarées, chacune avec un contre-exemple. X-norm sur un corpus de titres réels **hors banc**, figé avant, avec des témoins métaphoriques | O11, H6 |
| 12 | schéma anonyme « soutient la phase » | schémas tirés des seules requêtes `compilee`, rôles et `distinct` gardés. Statut de désignation porté dans l'enregistrement. Libellé « schéma anonyme de P satisfait » | O12, H10 |
| 13 | clôture des mentions sur les « jetons lus » | clôture sur la **chaîne** normalisée, jamais sur des lemmes. Question « mot ou référent » ajoutée (Q-R11, différée avec `lettre`) | O13 |
| 14 | `g7` de B comparé à lui-même ; restriction B1 implicite | hypothèse `h(candidats_restreints, recit_designe(Doc))` nommée ; les non-examinés sont listés ; un **vérificateur indépendant** recalcule l'ensemble sans la restriction. Le mutant est rejeté (`esquisses_v2.pl`) | O15, O16, O17 |
| 15 | C-ic : libellés d'Iconclass versés dans `recit` | nouveau monde **`iconographie(E)`** (convention de figuration attestée par Iconclass), distinct de `recit(E, V)`. Un fait n'entre dans `recit` que confronté au texte, et il est alors non attesté (C-txt) | O18, H12, Q-R14 |
| 16 | verdicts `accompli_*` dès maintenant | aucun verdict d'aspect avant `ancrage/2`. On rend `evenement_affirme_au_moment_figure` avec la valeur complète du noyau (Belnap, certification par signe, hypothèses) | O19, H9 |
| 17 | relation non fonctionnelle ; événement partagé entre variantes | relation fonctionnelle, avec une priorité déclarée. Identité d'événement par variante, avec une correspondance déclarée | O20, H13 |
| 18 | B+ dit « contraire à T2 » | corrigé : T2 ne vise que les documents sans description. B+ dépend de Q-R0 et Q-R8 | O4 |
| 19 | « aucune `designation_individu` vraie » | corrigé : 2 en développement (mort-harold-F7, la légende) | O22 |
| 20 | effets de D annoncés comme des gains | « contraire → 0 » est rapporté avec `compatible`. Les gains C4 dépendent de Q-R2. R-PROJ n'a aucun gain sur le banc | O22, O27 |
| 21 | X0, X1, X3, X6, X7 et X8 | critères corrigés, fixés avant exécution (§ 6). Ajouts : X0-titre, X-desc, X-norm, X-ic, X-proc, X8-ordre. Budget déterministe | O24 à O32 |
| 22 | 12 questions pour la propriétaire | 14 questions (§ 7), dont Q-R0, Q-R13, Q-R14, Q-R15 et Q-R2 (e) ; Q-R9 et Q-R12 retirées ; Q-R6 réduite ; une liste à part pour l'orchestrateur | O23, § 5.2 de l'étude |
| 23 | licences FrameNet « CC BY 3.0 », Perseus « BY-SA » | FrameNet 1.7 : « Attribution-Only », version non confirmée, **citation obligatoire**. Perseus : en plus, « offrir à Perseus toute modification ». Kowalski et Sergot (1986) : déductif, non abductif | références, lignes 4, 7, 15 |

---

## 1. Réponse aux objections

### 1.1 Les 32 objections

Légende : **A** acceptée ; **P** partiellement ; **R** réfutée.

| id | gravité | verdict | réponse et changement |
|---|---|---|---|
| O1 | bloquante | **A** | Le constat est vérifié : concaténation, puis `r_1_10` tirée du titre en `affirme/represente`, puis 34F et 41A1 qui passent à `incomplet` en C2. NI est fausse pour D v1 : mon graphe à la main supposait H1. Changements : S0 (§ 2.3) ; D0 (§ 3.1) ; X0-titre, qui écrit d'avance que ces deux écarts **doivent disparaître** sous S0 (§ 6) |
| O2 | bloquante | **A** | NI quantifie à D_fig fixé : elle ne voit pas un récit rapporté. Changements : NT = NI ∧ NT-desc (§ 2.1) ; lot D-r, avec portée `source` par marqueurs déclarés (§ 3.2) ; tests S09, S12, S13 ; X-desc ; Q-R13 pour le reste. La garantie ne vaut que pour les marqueurs déclarés, et je l'écris comme telle |
| O3 | à corriger | **A** | Le § 2.3 est réécrit (§ 2.2) : le théorème vaut pour la spécification seulement ; un lemme de pertinence pour l'exécution Prolog ; isolement de processus (S3′) ; S4 à S6. `cm_etat_global.pl` est juste : un état de session partagé peut faire dépendre Π_fig du lot. D'où S4 et X8-ordre |
| O4 | à corriger | **A** | NI stricte va plus loin que D15 (« candidat au mieux »), que T3 (indice admis) et que FONDEMENTS § 5 (requête évaluée sur D augmenté des explications). C'est donc une décision : Q-R0. § 0.3 et Q-R8 sont corrigés |
| O5 | bloquante | **A** | `cm_routage_D.pl` est exact : quatre violations de D-R1. D0 ferme le chemin selon Q-R2. `esquisses_v2.pl` donne, pour chaque option, les couples qui violent encore D-R1. Seul le **refus** tient D-R1 forte sur tous les genres. `non_ancre` la tient, sauf pour `inconnu`, qui est le genre par défaut du protocole et pose une sous-question. L'hypothèse de figuration ne tient que la forme faible. Si la propriétaire garde le statu quo, je **retire** les phrases v1 du § 0.2 et du § 9 (« D ferme 41D2651 ») |
| O6 | à corriger | **A** | `cm_rproj.pl` : B → V. Corrigé : R-PROJ change les **prémisses**, pas les conditions de certification (G6 tient pour cette raison). Tests P6 (contradictoire → satisfaite) et P7 (écartée → inconnue) ajoutés à la spécification |
| O7 | à corriger | **A** | Quatre lots mesurés à part. R-PROJ par modalité est différé : il n'a aucune cible mesurée sur le banc (les 2 `accomplissement_presume` de C1 viennent de la compilation), et il perd 71C1313 ↔ « prend le couteau pour tuer », un appariement juste. Il viendra avec `ancrage/2`, qui garde cet appariement |
| O8 | à corriger | **A** | Sous S0, le sujet n'entre jamais dans le graphe figuré : la question de sa modalité n'y a plus d'objet. Dans `doc`, il est une déclaration (D6) |
| O9 | mineure | **A** | Test exigé si une valeur nouvelle entre au domaine : le vérificateur et l'oracle la traitent exactement comme une modalité non `affirme`, en positif et en négatif. Différé avec R-PROJ |
| O10 | à corriger | **A** | Statut le plus fort pour un titre : `designe_sous_hypothese(usage_conventionnel)`, de nature `convention` (LANGAGE_REFERENCE, déf. 4). `declare` seulement si le sujet déclaré cite la référence (« Gn 22 ») : c'est alors une déclaration de l'œuvre (D6). Liste d'exclusion tirée du registre des défauts (95B(JOCASTA)…). Témoins métaphoriques dans X-norm. Q-R15 |
| O11 | à corriger | **A** | Normalisation déclarée (§ 4.1) : apostrophes U+2019 et U+02BC, article initial facultatif, date finale, ponctuation finale. Le complément d'agent et le génitif saxon passent par une **lecture** nommée, `h(designation_partielle, Regle)`, jamais par une égalité. Une sous-chaîne seule reste interdite (92I7118). Le compromis est écrit, et X-norm le mesure hors banc |
| O12 | à corriger | **A** | Schémas tirés des seules requêtes `compilee`, rôles et `distinct` gardés. Statut de la désignation dans l'enregistrement. Libellé « schéma anonyme de P satisfait ». `cmp` est différée (A⁻ d'abord) |
| O13 | à corriger | **A** | Clôture des mentions sur la sous-chaîne normalisée du texte, jamais sur les lemmes : une erreur du lecteur laisse N. « Mot ou référent » : Q-R11, différée avec `lettre` |
| O14 | à corriger | **A** | B dépend de S0. Test : aucune observation n'a un porteur de modalité `titre`, ou issu de l'analyse du titre |
| O15 | à corriger | **A** | Mon `g7` était vide : il comparait la sortie à son propre prédicat. Changements : hypothèse de restriction nommée ; non-examinés listés ; vérificateur indépendant qui ne lit que les données. Il rejette le mutant : `ensemble_different(attendu([e_crucifixion, e_erection_croix]), obtenu([e_crucifixion]))` |
| O16 | mineure | **A** | Le barème n'est pas fixé. CM3 v1 ne montre que la perte d'un filtre, pas une politique de B. Le barème est à fixer avant X6 (Q-R7) |
| O17 | mineure | **A** | CM3 (mutant écrit à la main) et CM4 (texte imprimé) sont des **illustrations**. Les réfutations exécutées sont CM1, CM5, CM6 et CM9 (v1), plus `esquisses_v2.pl` (D-R1, B1) |
| O18 | bloquante (C-ic) | **A** | Fait vérifié : 71C13131 dit « God or the hand of God restrains Abraham's hand », Gn 22,11-12 ne décrit aucune contention. Les faits d'Iconclass vont dans le monde `iconographie(E)`, attestés **comme conventions de figuration**. Ils n'entrent dans `recit(E, V)` qu'après confrontation au texte (C-txt, non attesté). X-ic, Q-R14 |
| O19 | à corriger | **A** | Aucun verdict d'aspect sans `ancrage/2`. Valeur rendue : `evenement_affirme_au_moment_figure`, avec Belnap, certification par signe et hypothèses (O-C2 refait dans `esquisses_v2.pl`). F, du côté figure, exige partout une réfutation **globale certifiée** |
| O20 | mineure | **A** | Relation fonctionnelle, avec une priorité déclarée (contradiction de la figure, puis du récit, puis absence, puis comparaison). Contrôle sur les 16 couples : oui. Identifiants d'événement par variante, avec `correspond_evenement(V1:Ev1, V2:Ev2, Prov)` |
| O21 | à corriger | **A** | La précision de F3 est citée : version 2, 38 % des éléments montrés par l'image (en 48 %, fr 22 %), 68 erreurs de « monde réel ». Q-R2 (a) seule **maintient une non-conformité** à `ASSERTIONS.md:31` pour `texte` + `notice`. L'option (e), le refus, est ajoutée |
| O22 | à corriger | **A** | Corrections du § 0 (lignes 19 et 20) |
| O23 | à corriger | **A** | § 7 |
| O24 | bloquante | **A** | X0 refait (§ 6) : titre et sujet variés ; référence sans les modules aval ; budget déterministe ; passage complet |
| O25 | bloquante | **A** | X1 compte C3 et C4 (`texte` + `notice`), à tolérance nulle, et indique d'avance le résultat attendu sous chaque option de Q-R2 |
| O26 | à corriger | **A** | Tout `exact` ou toute `generalisation` perdu compte comme une perte. La cause n'est qu'une étiquette mécanique, sans rejugement. Les doutes vont à l'adjudicateur, sans la sortie |
| O27 | à corriger | **A** | Spécification de l'appariement assertion ↔ monde figée avant l'implémentation, écrite par un autre agent. `compatible` est publié à côté de `contraire` |
| O28 | à corriger | **A** | `cm_seuils_wilson.pl` est exact. X3 devient secondaire, avec la source commune déclarée (Iconclass). La mesure de rétention passe à X-norm, avec n fixé d'avance pour qu'une table parfaite puisse passer le seuil |
| O29 | mineure | **A** | X5 est différé jusqu'à `ancrage/2`. La couverture sera rapportée |
| O30 | à corriger | **A** | B2 ne continue que si la **borne basse** dépasse un seuil fixé. Je recommande de ne pas lancer B2 (précédent F3) |
| O31 | à corriger | **A** | X7 : budget déterministe, titre varié, processus séparé |
| O32 | mineure | **A** | X8 sous budget déterministe, avec la relation fonctionnelle. J'ajoute X8-ordre (lot permuté) à cause de l'état de session (O3) |

### 1.2 Hypothèses cachées (H1 à H16)

Toutes sont acceptées comme limites et traitées ainsi :

- H1 : S0 ;
- H2 : D0 et Q-R2 ;
- H3 : D-r et Q-R13 ;
- H4 : budget déterministe ;
- H5 et H7 : O10 ;
- H6 : O11 ;
- H8 : `lettre` différée ;
- H9 : O19 ;
- H10 : O12 ;
- H11 : déclarée pour B ;
- H12 : O18 ;
- H13 : O20 ;
- H14 et H15 : déclarées. Les références X4 à X6 sont des annotations d'agents d'une même famille ; F-21 n'est pas réalisée, et aucun résultat ne sera présenté comme validé par des humains ;
- H16 : S2.

### 1.3 Alternatives proposées

- **A⁻** : acceptée comme premier pas de A (§ 4.1). C'est la D24 de PLAN_V1, non tranchée et absente du registre ; je la cite désormais dans Q-R3 et Q-R4.
- **Refus des genres non descriptifs** : ajouté comme Q-R2 (e).
- **« Tout en post-traitement »** : je confirme la réfutation pour D.

### 1.4 Vérification des références

- Toutes les corrections sont acceptées. Le § 2.2 donne la référence complète de Lifschitz et Turner (ICLP 1994, MIT
  Press, p. 23-37), relevée par le chercheur sans lecture de l'article d'origine, et l'énoncé exact : tout ensemble
  réponse de P, restreint à U, est un ensemble réponse de b_U(P), unique si P est stratifié.
- Les conditions S4 à S6 du chercheur sont reprises.
- La S4 de l'étude contradictoire (K, index et compilateur figés) devient **S2 étendue**.

---

## 2. Garanties : énoncés et preuves (révisés)

### 2.1 NT, NI, NT-desc

- **NI** (inchangée dans sa forme) : Π_fig(D_fig, D_titre, D_sujet, N, T ; K) = Π_fig(D_fig, ∅, ∅, ∅, ∅ ; K). Π_fig
  comprend les codes, les statuts, les preuves, l'empreinte du graphe et la complétude, **sous budget déterministe**.
  Sous un délai d'horloge, seule la NI-statuts du passage complet est vérifiable : je l'écris comme une garantie
  affaiblie.
- **NT-desc** : aucune assertion `affirme`/`represente` du graphe figuré n'a son passage dans la portée d'un marqueur
  de récit rapporté de la liste déclarée M (§ 3.2). La garantie est **relative à M**. Un récit rapporté sans marqueur
  reste un risque déclaré (Q-R13).
- **NT** (consigne de la propriétaire) ⊇ NI ∧ NT-desc. Je ne prétends pas que NI ∧ NT-desc ⊢ NT : le récit non marqué
  reste ouvert.
- **NI stricte est une proposition**, non un invariant acquis (Q-R0). Si la propriétaire retient la lettre de D15
  (« candidat au mieux ») ou FONDEMENTS § 5, la variante **NI-statuts** devient la garantie. Les apports du titre, de
  N ou de `abd` iraient alors dans un sous-canal marqué de `sortie_fig`, avec trois limites : statut ≤ `candidat`,
  aucune certification positive, et `sortie_fig` stricte toujours calculable à part.

### 2.2 Trois niveaux de justification

1. **La spécification.** Le système idéalisé est décrit comme un programme logique normal stratifié, avec une règle
   par flux de monde. Énoncé exact, d'après Lifschitz et Turner (1994), repris par Ben-Eliyahu-Zohary,
   arXiv:2109.08284 ; l'article d'origine n'est pas relu. Si U est un ensemble de découpage, tout ensemble réponse A
   de P vérifie que A ∩ U est un ensemble réponse de b_U(P). Si P est stratifié, cet ensemble réponse est unique
   (modèle parfait). La spécification garantit donc NI sur les **faits** de U. Elle ne dit rien du code.
2. **L'exécution, par le lemme de pertinence (à prouver ; sans référence citée).**
   - *Énoncé.* Soit U un ensemble de prédicats et P, P′ deux programmes Prolog. On suppose cinq hypothèses :
     - (h1) U est **clos par appel** : toute clause d'un prédicat de U n'appelle, directement, sous `\+`,
       `findall/setof/forall` ou par un méta-appel résolu statiquement, que des prédicats de U ou des prédéfinis ;
     - (h2) les prédéfinis appelés depuis U ne lisent aucun état écrit hors de U (S4) ;
     - (h3) aucune limite d'horloge : le budget est compté en appuis ou en inférences de U (S3′) ;
     - (h4) les drapeaux et les déclarations globales sont identiques (S5) ;
     - (h5) P et P′ ont les mêmes clauses, dans le même ordre, pour tout prédicat de U.

     Alors, pour tout but G sur U, l'exécution de G par la machine de Prolog (coupures comprises) est la même dans P et
     P′ : mêmes réponses dans le même ordre, mêmes échecs, mêmes exceptions, même non-terminaison.
   - *Preuve (esquisse).* Par récurrence sur le nombre n de pas de la machine abstraite, dont l'état est la pile des
     buts et des points de choix. On maintient un invariant : tout but de la pile porte sur U ou sur un prédéfini. Il
     vaut au départ, et (h1) le conserve. Il y a trois cas de pas :
     - un appel sur U : mêmes clauses candidates, dans le même ordre (h5), donc même état suivant ;
     - un prédéfini : son résultat est fonction de ses arguments, d'un état que seul U écrit (h2) et d'un budget compté
       par U (h3), tous identiques par récurrence ;
     - `\+`, `findall` ou la coupure : des opérations sur la même pile.

     Les suites d'états coïncident, infinies comprises. □

     Ce lemme ne demande ni stratification ni sémantique déclarative. Il tombe dès qu'une hypothèse tombe : l'état de
     session (cm_etat_global, h2) ou le délai d'horloge (h3).
3. **La vérification qui fait foi : X0 et X-proc** (§ 6), sur le code réel. La forme recommandée évite d'avoir à
   établir (h1) et (h2) sur le code actuel. Le **processus de figure ne reçoit que la description**, et NI se réduit
   alors à deux propriétés vérifiables :
   - (i) la projection de l'entrée vers ce processus retire `titre` et `sujet` : un test unitaire le vérifie ;
   - (ii) le processus est déterministe sur des entrées identiques, à l'octet (I9, X8).

### 2.3 Conditions S0 à S6

| cond. | énoncé | vérification | décidable ? |
|---|---|---|---|
| **S0** | titre et sujet sont analysés hors du processus de figure ; aucune analyse ni échéance n'est commune avec la description | test de la projection d'entrée ; X0-titre | oui (test) + mesure |
| **S1** | N n'est pas une espèce de K ; aucun fait de N, de T ou de `iconographie` n'est lu par `K:fondement`, `K:sens`, `K:inclus` ni `incompatible` | `prolog_xref` sur les imports ; `signature_de_k/2` et empreintes de K identiques, N chargé ou non | oui |
| **S2** | K, l'index des requêtes, les requêtes compilées et le compilateur des libellés sont **figés par empreinte** entre D et D+A⁻/B/C. Aucun enrichissement de K pour servir `lettre`, `doc` ou C-ic | empreintes (`requetes_index.qlf`, `controler_index_requetes/1`, K) | oui |
| **S3′** | les couches aval tournent dans un **processus distinct**, sur la sortie de figure déjà sérialisée, avec leur budget | architecture et test X-proc ; X7 | oui (structure) + mesure |
| **S4** | aucun état global (`assert`, `retract`, `nb_setval`, tables) écrit hors de U et lu par U. Sous S3′, cela se réduit à l'état de session **entre documents** du processus de figure, qui existe déjà : la sortie peut dépendre du lot | X8-ordre (lot permuté) ; écart à remonter s'il existe | mesure |
| **S5** | graphe d'appel extrait du code (`library(prolog_xref)`, avec les `meta_predicate`). Les appels non résolus sont **listés et font échouer le contrôle**. Drapeaux et expansions identiques | outil | oui |
| **S6** | aucune règle non sûre dans U (négation d'un but non clos) ; `occurs_check` documenté | `prolog_xref` + revue | oui |

---

## 3. Architecture D, révisée en quatre lots

### 3.1 Lot D0 : la sûreté réelle (préalable à toute autre mesure)

- **S0.** Le processus de figure reçoit `{id, description | texte, langue, genre, options}`, rien d'autre. Le titre et
  le sujet vont au processus documentaire (A⁻). Effet écrit d'avance : sur 16e54e6 + D0, C2 ≡ C1 sur `sortie_fig`.
  Les écarts connus (`r_1_10` de fils-prodigue-taverne-F6.en, 34F et 41A1 de mort-harold-F7.fr) doivent disparaître.
  Le mode actuel « titre analysé avec la modalité `titre` » perd son seul usage, qui n'appuyait rien (D15). Le
  `test_bout_en_bout.pl:54-56` (chemin historique) est relu avec Q-R1.
- **Chemin `texte` + genre non descriptif.** Il est fermé selon Q-R2. Pour chaque option (`esquisses_v2.pl`, § 1) :

  | option de Q-R2 | D-R1 forte (rien d'appuyable hors description) | D-R1 faible (rien sans hypothèse) | X1 sur C4 (`texte` + `notice`) |
  |---|---|---|---|
  | (d) statu quo | violée : cartel, notice, savant, inconnu, titre | violée | échoue (attendu : 2 033 codes, dont 41D2651 `candidat`) |
  | (b) `non_ancre` | violée pour `inconnu` seulement | violée pour `inconnu` | 0 attendu |
  | (c) hypothèse de figuration | violée : cartel, notice, savant, inconnu | tenue, sauf `inconnu` | échoue au sens de T2 (codes conditionnels sans description) |
  | (e) refus | tenue | tenue | 0 (erreur structurée) |

  `inconnu` est le genre par défaut du protocole. Le refuser change la commande publique ; le lire comme une
  description garde la responsabilité de l'appelant. C'est la sous-question Q-R2 (i)/(ii).
- **Tests E3** (inchangés). **Instrument** : budget déterministe pour X0, X7 et X8 ; filtre (ii) sans les `incomplet`
  sans preuve (décision de protocole, orchestrateur).

### 3.2 Lot D-r : le récit rapporté dans une description (NT-desc ; O2)

- **Représentation.** Une liste M de marqueurs de cadre, déclarée et versionnée, chacun avec un contre-exemple :
  - « selon X », « d'après X », « according to X » ;
  - « dans l'histoire / le récit (de X) », « in the (biblical) story », « la légende veut que », « the legend tells » ;
  - « X raconte que », « as told in X ».

  Dans la portée syntaxique du marqueur (la tête gouvernée et ses dépendants `xcomp`, `ccomp`, `advcl`, plus les
  conjoints sans sujet propre), les assertions prennent `portee(A, source)` et `enonciateur(A, cite(X))`, ou
  `cite(recit_non_nomme)`. Un référent introduit **seulement** dans cette portée a lui aussi la portée `source`. Il
  n'est donc pas présent dans `fig` (RS 1). Un référent qui a une coréférence figurée garde sa portée.
- **Effet** : ces assertions forment le monde `recit_rapporte(Doc)`, ce que le document dit du récit. Elles
  n'appuient rien en figure, puisque `qualifie/5` exige `represente`, sans changement du noyau. Elles pourront servir
  aux comparaisons de C comme une source faible, citée, jamais attestée.
- **Garantie** : NT-desc relative à M (§ 2.1). Il y a deux cas limites, et je les écris :
  - « Selon la Genèse, l'homme figuré est Abraham » perd l'identification. C'est conservateur : on obtient N.
  - Un récit non marqué (« Abraham, à qui Dieu a ordonné de sacrifier son fils, lève le couteau ») reste lu en
    figure ; R-ANT n'y couvre que l'antérieur explicite. C'est un risque déclaré, soumis à Q-R13.
- **Tests** : S09, S12 et S13 de l'audit ; X-desc. Sous 16e54e6, la réalisation existante est l'option
  `OEDIPAMAAS_SURETE=citations` (« selon X » → `cite(X)`), avec `qualifie/5` qui accepte tout énonciateur (audit
  R1A, E2). Il faut donc la portée `source`, et non le seul énonciateur.

### 3.3 Lot D-c : compilation des libellés de récit (chantier A)

Spécification inchangée : `recit` n'est jamais compilé en `nom` ; la disjonction réduite à un nom hérité est retirée
(F-28.Q2). Elle est implémentée et mesurée dans le chantier A, avec le défaut des 61 codes « individu + attribut ». Ses
effets sont mesurés à part (X1 et X2 du lot).

### 3.4 Lot D-p : l'aspect (R-PROJ), après `ancrage/2`

R-PROJ par modalité est **différé**. Il n'a aucune cible mesurée sur le banc, et il perd des appariements justes. Avec
`ancrage/2` dans les assertions **et** dans les requêtes, « prend le couteau pour tuer » ↔ 71C1313 reste satisfait
(projet ↔ projet), et l'accompli ne l'est plus. Les invariants à tester, écrits d'avance, sont P1 à P5 (v1), plus :

- P6 : contradictoire → satisfaite, sur un exemple de forme R-ANT ;
- P7 : écartée → inconnue ;
- O9 : domaine du vérificateur et de l'oracle.

C'est une extension du langage du noyau. Sa cible est déjà écrite (ASSERTIONS.md, LANGAGE_REFERENCE D3 du 29/11).
L'orchestrateur la conduit, avec une revue Opus.

---

## 4. Architecture A, réduite d'abord à A⁻

### 4.1 A⁻ : le canal des sujets déclarés (processus séparé, Prolog)

- **Entrées** : titre et sujet, comme déclarations, dans le monde `doc`. Sortie : `sortie_sujet`.
- **Statuts**, du plus fort au plus faible :
  - `declare(reference(R))` : le sujet cite la référence de l'épisode, par exemple « Gn 22 » ;
  - `designe_sous_hypothese(usage_conventionnel)` : forme normalisée trouvée dans la table, attestée par lecture ;
  - `designe_sous_hypothese(usage_conventionnel, connaissance_non_attestee)` : alignement automatique ;
  - `designe_sous_hypothese(usage_conventionnel, designation_partielle(Regle))` ;
  - `ambigu([…])` : toutes les désignations gardées ;
  - `non_resolu`.

  Aucun de ces statuts n'est sur l'échelle de la figure. Ils ne valent pas données d'entraînement de figure (Q-R4).
- **Normalisation déclarée** :
  - casse ;
  - apostrophes U+2019 et U+02BC → U+0027 ;
  - article initial facultatif ;
  - suppression d'une date finale (« , vers 1603 », « , c. 1603 ») et de la ponctuation finale ;
  - parenthèse de référence retirée.

  Le complément d'agent (« par Abraham ») et le génitif saxon ne sont **pas** normalisés : ils passent par
  `designation_partielle(Regle)`, une hypothèse nommée. Une sous-chaîne seule reste interdite (contre-exemple
  92I7118). Chaque règle a un contre-exemple.
- **Table** : Iconclass (L1) et Wikidata figé (CC0). Liste d'exclusion des libellés défectueux, tirée du registre des
  défauts de ressource. La table ne se construit jamais en lisant le banc.
- **NI** : par isolement de processus (S3′).
- **D24 de PLAN_V1** (« statut désigné par le titre ») : A⁻ en est la réalisation proposée. La propriétaire ne l'a pas
  tranchée (Q-R3, Q-R4).

### 4.2 A complet (plus tard)

- `lettre` attend un lecteur de titres (H8 : 7 assertions `compositionnel` compatibles sur 58). La clôture des
  mentions se fait sur la chaîne (O13).
- `cmp` attend `ancrage/2` et des schémas `compilee` (O12).
- Q-R5 (le nom d'épisode dans une description) dépend de Q-R0. Ses options (b) et (c) **violent NI stricte** :
  `cm_ni_graphe_realiste.pl` donne `qr5b : [tab-fig, tab-sortie_fig]` et `qr5c : [tab-sortie_fig]`.

---

## 5. Architectures B et C, révisées

### 5.1 B (B1 seulement, en expérience)

- B dépend de S0, et le test O14 vérifie qu'aucune observation ne vient du titre.
- La restriction est nommée : `h(candidats_restreints, recit_designe(Doc))`. Les non-examinés sont listés, ce qui en
  fait des non-examinés, et non des exclus (G7).
- Un **vérificateur indépendant** recalcule l'ensemble admissible à partir des seules données, et exige :
  - rendus ∪ non-examinés = admissibles ;
  - la restriction nommée, dès que la liste des non-examinés n'est pas vide.

  Démonstration : `esquisses_v2.pl` accepte B1 v2 et rejette le mutant de l'étude contradictoire.
- Le barème de coûts est fixé avant X6 (Q-R7).
- B2 n'est pas recommandé. B+ relève de Q-R0 et Q-R8.

### 5.2 C : trois mondes distincts

| monde | contenu | qualification |
|---|---|---|
| `iconographie(E)` | conventions de figuration d'un épisode, lues dans les libellés d'Iconclass (« God or the hand of God restrains… ») | `attestee(lecture, iconclass)` **comme convention de l'image**, jamais comme fait du récit |
| `recit(E, V)` | faits internes au récit, par variante, confrontés au texte, avec la localisation | `redigee(proposee)` ; `connaissance_non_attestee` par décision (F-1 : pas de relecteur humain) |
| `recit_rapporte(Doc)` | ce que la description ou la notice dit du récit (lot D-r) | `cite(X)` ; jamais attesté |

- Aucune règle ne fait passer un fait d'un monde à l'autre.
- La comparaison figure ↔ `iconographie` et la comparaison figure ↔ `recit` sont deux enregistrements distincts.
- Il n'y a pas de verdict d'aspect avant `ancrage/2` (O19). La relation est fonctionnelle (O20).
- X-ic mesure combien de faits d'Iconclass le texte ne porte pas. 71C13131 contre Gn 22,11-12 en est le premier
  exemple.

---

## 6. Expériences : critères corrigés, fixés avant toute exécution (partie de développement seulement)

Les règles communes valent pour toutes les expériences :

- code et base figés ;
- **budget déterministe** (300 000 appuis, délai d'horloge désactivé), plus un passage complet ;
- lot et ordre fixés ;
- tables, listes de marqueurs, normalisation et barèmes figés par empreinte **avant** la première exécution, et
  jamais construits en lisant le banc ;
- graines fixées dans le protocole avant exécution.

| id | mesure | critère fixé d'avance |
|---|---|---|
| **X0-titre** | `sortie_fig` sur 64 lignes (codes, statuts, preuves, empreinte du graphe, `complet`), sous les variantes suivantes : sans titre (C1) ; titre d'origine (C2) ; titres permutés entre lignes (dérangement fixé) ; titre d'une autre langue ; sujet d'origine, permuté ou vide | **0 différence** avec C1 sous D0. Sous 16e54e6 (sans S0), les écarts attendus sont `r_1_10` (fils-prodigue-taverne-F6.en) et 34F, 41A1 (mort-harold-F7.fr) : ils **doivent** disparaître. Tout autre écart, ou le maintien de l'un d'eux, rejette D0 |
| **X0** | même chose, avec N, la table et `iconographie` vidés, permutés ou mutés (contradictions injectées) ; la référence est un binaire **sans** les modules aval | 0 différence |
| **X-proc** | la projection d'entrée vers le processus de figure | test unitaire : aucun champ autre que `id`, `description`/`texte`, `langue`, `genre`, `options` |
| **X1** | codes ≥ conditionnel de `sortie_fig` en C3 (`texte` + `titre`), **C4 (`texte` + `notice`)**, C4′ (champ `sujet`), C5, C7, C8 (`texte` + `cartel`/`savant` avec le sujet) | **0** dans chaque configuration que l'option retenue de Q-R2 déclare fermée (tableau du § 3.1). Pour `inconnu` sous Q-R2 (i), C8-inconnu est déclaré description et sort du critère, ce qui est dit d'avance. Sous (d), l'échec de X1 en C4 est attendu, et D0 n'est pas atteint |
| **X-desc** | S09, S12, S13 + un jeu de phrases à récit rapporté **écrit et figé avant**, sans le banc, dont des phrases sans marqueur | **0** assertion `affirme`/`represente` dans la portée d'un marqueur de M ; les phrases sans marqueur sont comptées et publiées comme hors garantie, sans seuil |
| **X1-lots** | X1 et X2 pour chaque lot (D0, D-r, D-c, D-p) | rapportés à part (VIII du registre : abstention, connaissances, compilation) |
| **X2** | précision et rappel de figure, options A, B, C | tout `exact` ou toute `generalisation` perdu = une perte ; étiquette de cause mécanique ; doutes à l'adjudicateur, sans la sortie ; A⁻, B, C ≡ D (conséquence de X0) |
| **X-norm** | A⁻ sur un corpus de titres réels **hors banc** : extrait Wikidata figé (œuvres à `P921` vers un élément de récit muni de `P1256`), n ≥ 200 tiré par une graine fixée, plus ≥ 20 témoins métaphoriques écrits avant | **0** `declare` ou désignation sans l'hypothèse `usage_conventionnel` sur un témoin ; précision contre `P921` (bruité, déclaré) avec Wilson ; n choisi pour qu'une table parfaite passe le seuil fixé par la propriétaire (Q-R4) ; source commune (Iconclass) déclarée |
| **X3** | A⁻ contre `codes_sujet` (45 entrées) | secondaire : rapporté sans seuil ; accord de l'étalon (0,57) et source commune déclarés |
| **X4** | D1 à D6 sur les 644 assertions ; appariement spécifié et figé par un autre agent avant l'implémentation | `contraire` = 0 pour designation_individu, designation_recit et recit ; `compatible` publié à côté |
| **X-ic** | chaque fait de `iconographie` confronté au texte source | proportion des faits sans appui textuel publiée (alimente Q-R14) ; aucun seuil |
| **X5** | accomplissement (après `ancrage/2`) | sûreté comme en v1, et couverture rapportée |
| **X6** | B1, vérificateur indépendant ; B2 en option | B1 : statuts ≤ conditionnel ; vérificateur accepté sur 64/64. B2 (déconseillé) : arrêt sauf si la **borne basse** de Wilson ≥ 0,5 à n = 30 fixé |
| **X7** | NI sous budget contraint (50 000), titre varié, processus séparé | complétude de `sortie_fig` identique |
| **X8, X8-ordre** | double exécution ; lot permuté | identité à l'octet. Sous X8-ordre, un écart est **remonté** (état de session, S4) sans être corrigé dans cette étude |

---

## 7. Décisions pour la propriétaire (liste complète, v2)

| id | question | options | conséquences |
|---|---|---|---|
| **Q-R0** | La NI stricte est-elle l'invariant du chantier ? | (a) oui : aucun titre, sujet, récit ni identification n'influe sur `sortie_fig` ; (b) NI-statuts : un sous-canal marqué, statut ≤ `candidat`, sans certification positive, `sortie_fig` stricte toujours rendue à part ; (c) la lettre de D15 et de FONDEMENTS § 5 | (a) restreint D15 (« candidat au mieux »), T3 (indice) et FONDEMENTS § 5, et ferme B+ et Q-R5 (b)/(c). (b) les garde, sous marque. (c) rouvre le transfert conditionnel |
| **Q-R1** | Le sens de `genre: "titre"` (E1) | (a) déclaration de titre, routée vers `doc` (S0) ; (b) genre sans effet, documenté ; (c) refus | (a)/(c) : 0 transfert C3 ; (b) : C3 hors contrat, `test_bout_en_bout.pl:54-56` à relire |
| **Q-R2** | Les genres non descriptifs sur le chemin de figure (E2, E-a) | (a) champ `sujet` seul ; (b) `non_ancre` par défaut ; (c) hypothèse explicite de figuration ; (d) statu quo documenté ; **(e) refus** (erreur structurée) ; sous-question `inconnu` : (i) lu comme description, (ii) refusé | Tableau du § 3.1. F3 : version 2 sur les notices, rappel 0,897 mais précision 38 % ; version 1, rappel 0,485. (a) seule maintient une non-conformité à `ASSERTIONS.md:31`. (c) viole T2. (e) coûte les notices. (ii) change la commande publique |
| **Q-R3** | Les canaux de sortie (réalisation de la D24 de PLAN_V1, non tranchée) | (a) figure seule ; (b) + `sujets` (A⁻) ; (c) + `comparaisons` (après `ancrage/2`) ; (d) + `identifications` (B) | Chaque canal a son vocabulaire et sa version de protocole. La mesure de figure ne lit que `sortie_fig` |
| **Q-R4** | Usage des codes de sujet, et seuil de rétention | (a) diagnostic seulement ; (b) données documentaires, jamais données de figure ; (c) seuil de rétention (borne basse de Wilson sur X-norm) à fixer | Objectif V1 (entraînement). Une désignation juste peut viser une autre scène que l'image (F6) |
| **Q-R5** | Le nom d'épisode **dans une description** (`paires.pl:132`) | (a) compositionnel (statu quo) ; (b) désignation par l'auteur, prémisse de l'ombrelle ; (c) deux lectures en supervaluation | (b) et (c) violent NI stricte (lecture de la table) et demandent Q-R0 (b) ou (c). (b) demande aussi de relire E5 de l'étalon. (a) garde l'accomplissement présumé (F-31 : génitif ≠ rôle) |
| **Q-R6** | Construire N (C-txt) ? | (a) non ; (b) oui, sur une liste d'épisodes figée sans le banc ; sources : LSG, KJV (L4), Douay-Rheims (L7), Perseus (L5 : BY-SA **et** « offrir les modifications »), Légende dorée (L6, L7), Rodwell (à vérifier), Theographic (L8) | Non attestée par décision (F-1, F-21). Le partage à l'identique peut se propager à N |
| **Q-R7** | L'abduction d'identification | (a) couche hors noyau ; (b) natures ajoutées à NOYAU 0.4 § 2 ; barème des coûts ; B2 permis ou non | (b) est une modification du noyau (oracle, vérificateur, revue de sûreté) ; B2 fait courir le risque F3 |
| **Q-R8** | B+ : codes de figure conditionnels sous identification, sur un document **décrit** | (a) interdits ; (b) sous-canal marqué (Q-R0 (b)) ; (c) dans le canal de figure | (c) est contraire à Q-R0 (a). T2 n'est **pas** en cause (correction de la v1) |
| **Q-R10** | La désignation peut-elle ordonner la présentation des codes de figure ? | (a) jamais ; (b) option déclarée et réversible | (b) viole NI stricte (`qr10b : [doc-sortie_fig]`) : dépend de Q-R0 |
| **Q-R11** (différée) | La clôture des mentions dans `lettre` : mention d'un mot ou d'un référent (« chérubin » mentionne-t-il un ange ?) | (a) mot (sous-chaîne) ; (b) référent (par K) | À poser quand `lettre` sera envisagé. Le postulat lui-même relève du cadre de D5 du 29/11 |
| **Q-R13** | Le récit rapporté dans une description ou une notice (seconde moitié d'E2) | (a) portée `source` par marqueurs déclarés, le reste hors garantie déclarée ; (b) (a) + `non_ancre` pour le passé narratif sans ancrage visuel ; (c) hors garantie (statu quo) | (a) : NT-desc relative à M. (b) : coût de rappel à mesurer (F3). (c) est contraire à la consigne du 17/12, et je l'écris |
| **Q-R14** | La nature des faits tirés d'Iconclass | (a) monde `iconographie(E)` (convention de figuration attestée), jamais `recit` ; (b) faits confrontés au texte, versés dans `recit` comme non attestés ; (c) aucun | (a) recommandée : 71C13131 contre Gn 22,11-12 |
| **Q-R15** | Le statut le plus fort d'une désignation par le titre | (a) `designe_sous_hypothese(usage_conventionnel)` ; `declare` seulement sur une référence explicite du sujet ; (b) `designe` pour une forme exacte attestée ; (c) aucune désignation par le titre seul | (b) range un choix d'usage (convention contre métaphore) sous la déduction (O10, G2) |

**Retirées de la liste de la propriétaire :**

- **Q-R9** : l'option (b) est exclue par la règle de conservation des natures, et l'option (a) en découle. Les
  postulats d'unicité relèvent de D5 du 29/11 (orchestrateur).
- **Q-R12** : R-PROJ et `ancrage/2` relèvent du cadre existant (D3 du 29/11 ; ASSERTIONS : « la cible reste
  `ancrage/2` » ; E7 option B). Orchestrateur, avec revue Opus.
- **Q-R6** perd la question « qui relit » : F-1 du 17/12 y a répondu (pas de relecteur humain).

**Pour l'orchestrateur, et non pour la propriétaire :**

- **Q-R16** : isolement par processus et réalisation de S0 à S6 ;
- le budget déterministe des mesures ;
- le filtre (ii) (escalade c) ;
- `ancrage/2` puis R-PROJ ;
- les postulats d'unicité (D5) ;
- la spécification de l'appariement X4, confiée à un autre agent ;
- les jeux figés de X-desc et X-norm.

---

## 8. Ordre recommandé (v2)

1. **Instrument** : budget déterministe ; filtre (ii).
2. **D0** (S0 ; chemin non descriptif selon Q-R1 et Q-R2 ; tests E3 ; X0-titre ; X1 avec C4-notice), puis **D-r**
   (Q-R13 ; X-desc). Ce sont les deux garanties de la propriétaire, et D0 conditionne toute autre mesure.
3. Les chantiers **A, B/C et #67** continuent, sans attendre. **D-c** se fait dans le chantier A.
4. **A⁻**, après Q-R3, Q-R4 et Q-R15, avec X-norm hors banc.
5. **`ancrage/2`**, puis **D-p** (R-PROJ), puis `cmp` (A) et X5.
6. **`iconographie(E)`**, après Q-R14 (X-ic) ; **C-txt** après Q-R6.
7. **B1** en dernier, avec le vérificateur indépendant. B2 non recommandé. B+ selon Q-R0 et Q-R8.

## 9. Tableau comparatif (v2)

| | D0 + D-r | A⁻ | A complet | B1 | C (`iconographie`, `recit`) |
|---|---|---|---|---|---|
| ce qui est fermé ou ajouté | titre et sujet hors de la figure ; chemin notice ; récit rapporté marqué | sujets déclarés et désignations sous hypothèse | + `lettre`, + `cmp` | identifications conditionnelles | conventions et récits par variante |
| NI réalisée par | S0 + projection d'entrée + déterminisme | processus séparé | processus séparé | processus séparé + vérificateur indépendant | processus séparé ; S1 |
| NT-desc | oui, relative à M | — | — | — | — |
| dépend de | Q-R1, Q-R2, Q-R13 | D0, Q-R3, Q-R4, Q-R15 | A⁻, lecteur de titres, `ancrage/2`, Q-R5, Q-R11 | A⁻, Q-R7, Q-R8, Q-R0 | A⁻, `ancrage/2`, Q-R6, Q-R14 |
| effet sur le canal de figure | C3/C4 → 0 selon l'option ; C2 ≡ C1 | aucun | aucun | aucun | aucun |
| risque principal | `inconnu` ; récit non marqué | normalisation, usages métaphoriques | requêtes partielles | inutilité (H11), F3 | nature des faits (O18), coût, licences SA |

## 10. Limites

- Le lemme de pertinence est esquissé, non mécanisé. Il ne sert qu'en l'absence d'isolement de processus, que je
  recommande justement pour ne pas en dépendre.
- L'article de Lifschitz et Turner n'a été lu ni par moi ni par le chercheur. L'énoncé vient de deux reprises
  concordantes.
- NT-desc est relative à une liste de marqueurs. Sa complétude n'est pas démontrable.
- X8-ordre peut révéler une dépendance au lot qui existe déjà dans le moteur, hors du chantier R. Elle serait à
  remonter, pas à corriger ici.
- Les références de X4 à X6 sont des annotations d'agents d'une même famille. La contre-annotation humaine (F-21) n'est
  pas faite.
