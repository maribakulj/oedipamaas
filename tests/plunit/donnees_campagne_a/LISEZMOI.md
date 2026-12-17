# KSA-1 : cas ciblés de la campagne A (lot A1)

Source : `SPEC_CAMPAGNE_A.md` (§ 2.5, § 3.1, § 3.2, § 7 ligne A1). Fichier : `ksa_cas.pl` (données seulement, chargeable
par `swipl -g halt ksa_cas.pl`). Les attendus sont écrits à la main d'après le contrat (`docs/NOYAU_0_4.md`,
`docs/POLITIQUE_PREFERENCE.md`, la spécification de campagne), **avant** toute exécution du noyau, de la référence ou de l'oracle.
Un attendu ne change jamais d'après une sortie : un désaccord est escaladé ; une correction justifiée par le texte du contrat
crée KSA-2 (l'ancienne version reste). Q-A1 (c) : couche I, constructeur inchangé.

## Effectifs (76 cas, § 3.1)

f1 : 8 · f2 : 6 · f3 : 8 · f4 : 8 · f5 : 6 · f6 : 6 · f7 : 8 · f8 : 12 · f9 : 8 · f10 : 6. Les 31 cas du § 2.5 sont repris sous leurs
identifiants (`ca_01` à `ca_08`, `ch_01` à `ch_03`, `ci_01`, `ci_02`, `cf_01` à `cf_06`, `cf3_01` à `cf3_04`, `cp_01`, `cp_02`,
`cf26_01` à `cf26_06`) ; les 45 autres s'appellent `f<famille>_<n>`. Rattachement : `ca_07`, `ca_08` en f10 ; `ca_02` en f1 ; `cf3_03` en f3 ;
`cf3_04` en f5 ; `cf3_01`, `cf3_02` en f8 ; `ca_03` à `ca_06`, `cp_01`, `cp_02` en f7.

## Format

- `ksa_k(Nom, Faits)`, `ksa_k_variante(Nom, Base, Retirer, Ajouter)` : un K de la couche I. Marques : `att(F, Ref)`, `post(Id, F, Ref)`,
  `prop(F, Ref)`, `cont(F, Ref)`, avec `F` parmi `designe(L,Cle,I)`, `alias(I1,I2)`, `distincts(I1,I2,Src)`, `exhaustif(designe(L,Cle))`
  (et, pour F7 et F9, `sens`, `sous`, `exhaustif(sens(…))`). `Ref` est un atome propre à l'espace du K ; la provenance complète est
  `ksa_prov(Ref, Prov)` (`prov(essai_campagne_a, relecteur(fixture_campagne_a), Ref)`) et, pour `cont`, `ksa_prov_conteste/2` (deux
  jugements `j(Ref,1)`, `j(Ref,2)`). Le module de K du lot A2 lit ces deux prédicats. Marques de K invalide : `sans_fondement(F)`,
  `multi_fondement(F, [Marque, Marque|_])`. Métadonnée : `conflit_declare(U, V, direct | chemin)` dans la liste des faits (U, V : l'arête d'alias
  non certaine réfutée ; `direct` = conflit direct isolé ; `chemin` = non isolé, § 2.2). Question : la spécification emploie parfois « direct non
  isolé » comme troisième catégorie (F2-M) ; ce fichier n'en a que deux, d'après la définition de § 2.2.
- `ksa_graphe/2`, `ksa_requete/2` : graphe et requête au format de `cas_0_4.pl`. `ksa_cas(Id, Famille, K, LT, LQ, Graphe, Requete, Attendus, Notes)`.
- `attendu(Cond, Statut, Hypotheses, Postulats, Details, Regles)`. `Cond` : `mode(M)` ou `modes([M1, M2])` (même attendu dans les deux
  modes), plus au besoin `k(Variante)`, `graphe(Nom)`, `inc(sans_inc6 | inc6_arete | inc6_couple)`, `politique(P)`. `Statut` : un statut du noyau, ou
  `erreur(Terme)` (forme `error(Terme, _)`). `Hypotheses` : liste triée, `sans_objet`, ou `non_vides`. Une hypothèse `connaissance(Fait, Ref)`
  se lit `connaissance(Fait, Prov(Ref), conditions(L, essai))`. `Postulats` : liste triée (`qualification.postulats`, AFF-1). `Details` :
  `refutation(documentaire(Src))`, `incompletude(N)`, `combinaison_nulle(…)`, `existence_certification(oui)`.
- `Regles` : codes résolus par `ksa_regle(Code, Document, Paragraphe)` (en bas du fichier). Chaque attendu en cite au moins un.
- `ksa_monde(Id, pi_tous | pi_vide, vrai | faux | contingent | vide)` : valeur sémantique attendue pour O2 (§ 2.0), quand elle se déduit à la main ;
  un cas `vide` est une vérité vide (S-3).
- `ksa_question_ouverte(q_a2, cf3_03, …)` ; `ksa_attend(q_a3, Id, …)` et `ksa_attend(q_a4, Id, [option(a|b|c|d, …)])` : attendus écrits à
  part, **à activer après décision, jamais désactivés** (affichage des postulats dans les réfutations ; exploitabilité sous usage `normal` forcé).

## Couche C (§ 3.2)

La section finale fixe la composition de `k_synthetique_a` (30 individus, 12 alias, 8 distinctions, 19 relations de clôture dont 2 non
conformes, 4 groupes d'homonymes, 2 clés lemmes à choisir par A6) et en déduit les attendus : `ksa_c_attendu/4` (comptes par mode :
`compiler_designe` 60, `compiler_alias` 8, `compiler_distincts` 6, non attestées 6, exhaustifs 17 en `complet` et 14 en `attestees_seules`,
non conformes 2, `cle_ambigue_k` 6, **conflits F-2 compilés 0 : zéro structurel (G-1, G-7)**, 3 conflits déclarés), les fondements des
clôtures (`ksa_c_fondement_attendu/4`, AFF-4), `usage(tests)` et non-exploitabilité (AFF-5), la vue attendue (`ksa_c_vue/3`) pour le contrôle croisé I/C.

## À relire (attendu écrit, avec une lecture ou une hypothèse) : `ksa_a_relire/2`

`f4_06` (liste complète des hypothèses) ; `ch_03` (clé de « Pâris » = `PARIS`, d'après la spécification) ; `cf3_04` (« sous toutes les variantes » contredit
MN2 : lu comme les variantes qui gardent INC-6 ; sans INC-6, `etablie`) ; `f10_03`, `f10_04` (forme `error(fondement_absent(F), _)`).

## Attendus non déductibles : `ksa_non_deductible/2`

1. `f4_07` : effet d'un `distincts` non certain sur une requête qui porte `distincts(x, y)` (hypothèse de connaissance, `distinction_supposee`, rien ?) :
   aucun attendu écrit pour cette requête ; la requête par nom seul est écrite (aucune règle ne lit un fait non certain, § 2.0).
2. `cf26_01` (et `cf26_04`, `cf26_05`, `f9_02`) : hypothèses exactes de la preuve rendue : non fixées ; attendu limité au statut, à la non-vacuité, aux
   postulats (`cf26_05` : `[p_aaa]` d'après le rangement du § 6.1 bis) et au compte d'incompletudes.
3. Couche C : le champ du manifeste qui « compte les deux sources » (AFF-4) n'est pas nommé ; la définition exacte du compteur
   `compiler_exhaustifs_designation` (faits compilés, tous fondements : 17 / 14, lecture retenue) ; en cas d'écart, escalade et non ajustement.

## Points d'attention

- Q-A2 : `cf3_03` garde le comportement actuel (INC-6 lit l'alias proposé en `complet`, `etablie` en `attestees_seules`), marqué question ouverte ;
  aucun attendu ne s'appuie sur (b2) ; `f3_06`, `f3_07` (texte avec négation) notent que (b2) ne s'y applique pas.
- Q-A3 : `cp_02` écrit le comportement constaté (réfutation identique au cas attesté) ; l'identification du postulat est dans `ksa_attend(q_a3, …)`.
- Q-A4 : les cas à postulat de clôture (`ca_03`, `f2_04`, `f7_01`, `cp_01`) et `f4_03` (postulat de `distincts` seul) ont des attendus d'exploitabilité par option.
- AFF-1 pour `f4_03` : la rédaction de B1 ne nomme pas le fait `distincts` (ambiguïté relevée par `test_tranche2_spec.pl`) ; l'attendu suit AFF-1 de la
  spécification de campagne, qui l'inclut.
- Les attendus des modes `attestees_seules` sont déduits de § 1.4 et § 6 (faits non certains invisibles, INV-K4 étendu) ; ils n'affirment pas (b2).
- Les noms, clés et individus de la couche C (`Pâris`, `lemme(N)`) : A6 choisit les deux lemmes de l'extrait de CI et change un NOM, jamais un attendu.
