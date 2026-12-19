# Arbitrages du 19/12 sur la campagne A : Q-A2, Q-A3, Q-A4 (spécification d'implémentation, orchestrateur)

Base : `main` après la fusion de #61 et #57 (853b607). Décisions de la propriétaire du 19/12 (citées) :
- « Q-A2 : option a. Restreindre formellement la propriété b2 au domaine où elle est valide. Une conclusion devenue plus forte
  uniquement par masquage d'une information incertaine pertinente ne doit pas être considérée comme fiable pour l'entraînement
  sans vérification complémentaire. »
- « Q-A3 : option a. Afficher les postulats nécessaires aux réfutations. »
- « Q-A4 : option a. Toute conclusion dépendant d'une clôture postulée doit rester accessible, mais être inexploitable pour la
  production de données d'entraînement fiables. »
Options d'origine : `SPEC_CAMPAGNE_A.md` § 8 (copie : `/home/user/donnees/arch/etudes_1712/campagne_a_1712/SPEC_CAMPAGNE_A.md`),
§ 1.4 (G-5, G-6), § 2.1 (AFF-1, AFF-3), § 2.3 (F3-X).

Composants critiques : `oedipamaas/socle/sortie_noyau.pl` (certification, exploitabilité), `satisfaction.pl` (noyau). **Aucune
conclusion, aucun statut, aucune preuve, aucun terme `refutation/3` ne change.** Le vérificateur, l'oracle (`tests/oracle/`),
l'interpréteur de référence (`satisfaction_reference.pl`, `semantique_reference/`) ne sont pas modifiés. Le différentiel noyau /
référence / O1 doit rester à 0 écart.

## 1. Q-A3 (a) : les postulats des réfutations

**R3-1 (contenu).** Pour chaque réfutation d'un code `suffisante_ecartee`, la sortie affiche les postulats des faits dont dépend
chaque contrainte `meme` réfutée **documentairement** : les identifiants P tels qu'un fait de fondement `postulat(P, _)` appartienne
à l'ensemble des faits de la distinction documentaire. Cet ensemble est celui de B1 : `faits_de_contrainte/4` de `sortie_noyau.pl`
appliqué à `documentaire(I1, I2, Src, Cles1, Cles2)` (clôtures des clés des noms admissibles de chaque classe, leurs `designe`,
témoins `distincts` certains aux alias certains près). Pour une réfutation de `meme` sur une même classe (« documentaire interne »,
`source_documentee_dans/4` : deux noms admissibles de la classe dont les désignations closes sont certainement distinctes), l'ensemble
est le même calcul appliqué aux deux clés et au couple qui fonde la réfutation (lire `documentee_dans/4` pour le témoin).
Les autres fondements (`auteur`, `cite(S)`, `texte`, négation d'un atome) n'ont aucun postulat (conformément à O1,
`raisons_negatives` de `tests/oracle/oracle_noyau_04.py`, qu'on ne modifie pas).

**R3-2 (forme, sans changement de version du protocole).** Le schéma 1.3 est fermé ; on n'ajoute pas de champ. Les postulats sont
ajoutés **à la liste `fondements`** de la réfutation, sous la forme de chaînes `"postulat(P)"` (P écrit comme `~w`), triées, après les
fondements du noyau, sans doublon. Même ajout dans `raisons_non_etablissement[code = refutation_locale].detail.refutations[].fondements`
(les deux listes doivent rester égales entre elles pour une même réfutation). Une réfutation sans postulat est écrite **à
l'identique** d'aujourd'hui (aucune sortie existante sans postulat de clôture ne change). Le validateur du protocole (`protocole.pl`)
n'a rien à changer (liste de chaînes non vide) ; vérifier qu'il accepte la forme.

**R3-3 (le calcul et son transport).** Le terme `refutation(S, substitution, Fondements)` du noyau est inchangé (option (b)
écartée). Le noyau garde, pour le dernier appel de `satisfaire/5` ou `satisfaire_lot/5`, les justifications documentaires de chaque
réfutation, sur le modèle de `preuves_interrompues/1` : un prédicat exporté (par exemple `justifications_des_refutations(-Liste)`,
Liste = `[Id-[S-Js]]`, Js : les `documentaire(I1, I2, Src, Cles1, Cles2)` et équivalents internes, avec la langue LT). `codage.pl`
les relève tout de suite après le lot des suffisantes (comme `noter_avant_interruption/2`) et les expose par notation ;
`sortie_noyau.pl` les lit (comme il lit déjà `codage:familles_justifiees/1`) et calcule les postulats par `faits_de_contrainte/4`.
Le calcul supplémentaire du noyau ne s'exécute que pour les réfutations (aucun coût sur les autres statuts) et n'est pas compté dans
le budget (comme la mise en forme des preuves).

**R3-4 (pas de repli silencieux).** Si une réfutation porte un fondement `documentaire(_)` et qu'aucune justification n'est relevée pour
elle alors qu'un module de K est donné, c'est une erreur (`domain_error`), jamais une liste de postulats vide. Avec un contexte de K sans
module (version seule, tests de traduction), le comportement actuel est gardé et le commentaire d'en-tête le dit. Si un test existant
construit à la main un code `suffisante_ecartee` à fondement documentaire avec un module de K, **escalade** : ne pas modifier le test.

**R3-5 (documentation).** En-tête de `sortie_noyau.pl` ; `docs/NOYAU_0_4.md` § 7 (qualification) ; `docs/INTEGRATION_NOYAU.md`
(fondements d'une réfutation) : la forme `postulat(P)`, sa source (B1), et la limite : seuls les postulats des distinctions
documentaires.

## 2. Q-A4 (a) : clôture postulée, inexploitable

**R4-1.** Un code est `exploitable: false`, `raison: "clôture postulée"`, si l'une de ses preuves emploie un fait de fondement
`postulat(_, _)` de la forme `exhaustif(_)` (clôture de désignation `exhaustif(designe(L, C))` **ou** clôture lexicale
`exhaustif(…)` d'un sens : « toute conclusion dépendant d'une clôture postulée »). « Emploie » : l'ensemble des faits déjà parcouru par
`postulats_de_preuve/3` (chemins cités, exhaustivités, faits des contraintes, B1). Les postulats d'une autre forme (inclusion
« tenir ⇒ avec », `distincts`, `alias`) ne changent rien à l'exploitabilité (cas `f4_03` : postulat de `distincts` seul → exploitable).
**R4-2 (ordre des raisons).** Dans `exploitabilite`, après « K d'essai » et « hypothèse non attestée », avant toute autre raison
(R2-3 compris). Le code reste rendu en entier : statut, preuves, `qualification.postulats` inchangés.
**R4-3 (cohérence).** Un code `etabli` à clôture postulée n'est jamais `certifie` en usage (USAGES_SORTIE : `certifie ⇔ exploitable`) :
vérifier que `usage_d_un_code` suit sans changement. Mettre à jour `docs/USAGES_SORTIE.md` et `docs/INTEGRATION_NOYAU.md` (liste des
raisons d'inexploitabilité). Aucun K livré n'a de clôture postulée (vérifié : seuls des postulats d'inclusion) : aucune sortie livrée
ne doit changer.

## 3. Q-A2 (a) : domaine de (b2) et masquage

**R2-1 (contrat).** `docs/NOYAU_0_4.md`, point 10 : (b2) est restreinte au domaine où elle vaut : « sur un texte sans négation **et un K
sans alias non certain** visible en `complet` ». Écrire le contre-modèle F3-X / CF3-03 (cas AMNON sans `distincts`) et la cause (INC-6
lit les alias quelconques : une connaissance incertaine ajoutée peut retirer une preuve), comme la différence légitime du cas 119.
**R2-2 (tests).** Tout test qui affirme (b2) en général (`tests/plunit/test_noyau_04_audit.pl`, `pb_pas_plus_fort/4` ;
`tests/test_oracle_tranche2.py` l. ~807 ; `test_tranche2_spec.pl` l. ~611 et ~1250) : vérifier s'il peut porter sur un K avec un alias
non certain ; si oui, le restreindre explicitement au domaine (garde nommée et commentée « Q-A2 (a), 19/12 »), sans changer aucun
attendu ; si non, ajouter seulement le commentaire de domaine. Le cas `cf3_03` (`tests/plunit/donnees_campagne_a/ksa_cas.pl`) passe de
« question ouverte » à « différence légitime (Q-A2 (a)) » : son attendu ne change pas.
**R2-3 (fiabilité sous masquage).** Le mode `attestees_seules` masque les connaissances incertaines ; il peut rendre une conclusion plus
forte que `complet` (cas 119 en lexical, CF3-03 en individus). On ne sait pas décider, dans la sortie, si le masquage a été
« pertinent » pour un code donné sans recalculer en `complet`. Règle conservatrice retenue : **un code tiré d'un K en mode
`attestees_seules` est `exploitable: false`, raison « K en mode attestees_seules : information incertaine masquée (vérification en mode
complet requise) »**. La vérification complémentaire est le calcul sur la vue `complet`. Ordre : après R4-2. Le mode se lit par
`K:mode/1` si le module le définit (K compilés : `connaissances_k:mode/1`), sinon dans la version de K (`mode(attestees_seules)` dans
`K:version/1`) ; un K qui ne déclare aucun mode (adaptateur historique, format 0.3) ne masque rien de déclaré : pas de restriction.
Le K de production (`k_iconclass_0_4`) est en `complet` : aucun effet. Le K de CI est d'usage `tests` (raison « K d'essai », prioritaire) :
aucun effet sur les références du flux. Documenter dans `docs/USAGES_SORTIE.md`, `docs/INTEGRATION_NOYAU.md`, `docs/NOYAU_0_4.md`.

## 4. Tests (écrits par un autre agent que l'implémenteur, d'après cette spécification)

- Les attendus abstraits de #61 : `ksa_attend(q_a3, cp_02, [ecartes_identifie_postulats([p_clot_david, p_clot_goliath])])` ; `ksa_attend(q_a4,
  Id, [option(a, …)])` pour `ca_03`, `f2_04`, `f7_01`, `cp_01`, `f4_03` (KCtx d'usage `normal` forcé, comme le prévoit le LISEZMOI).
  Un test plunit nouveau les exécute pour l'option (a) retenue, en mode `complet` ; pour `attestees_seules`, la raison attendue est R4 avant R2-3.
- CF-05 sans l'alias, clôtures attestées : `fondements` inchangés (aucune chaîne `postulat(…)`) ; avec clôtures postulées : les deux postulats.
- Égalité ecartes / raison `refutation_locale` ; documentaire interne avec clôture postulée ; R3-4 (erreur nommée).
- R2-3 : un code `etabli` exploitable sous un K `complet` d'usage normal devient inexploitable sous la même vue en `attestees_seules`, avec
  la raison exacte ; un K sans mode déclaré : inchangé.
- Non-régression : suites plunit et pytest concernées (sortie, protocole, usages, tranche 2, campagne A, F-27, commande en flux) ; différentiel.
