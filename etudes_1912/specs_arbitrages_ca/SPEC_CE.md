# Garde-fou C_E : conclusions certifiées grâce à un alias réfuté (QB5-1 (a), arbitrage du 20/12)

Statut : spécification de l'orchestrateur, 20/12. Source : décision de la propriétaire du 20/12, § 3 (registre, section XIV, tenue
par le fil d'intégration : n'y rien écrire ici). Étude d'appui : `docs/mesures/ETUDE_B5_F2L1_1912.md` (C_E, C_X, C_C, témoins).

## 1. Exigences de la décision (citées)

- E1. « Une conclusion dont la certification dépend d'un alias réfuté doit rester accessible, mais ne doit pas être exploitable pour
  la production de données d'entraînement fiables. Le motif, les relations concernées et leur provenance doivent rester visibles. »
- E2. « Ne pas affirmer que toutes les preuves sont contaminées si seule la première a été examinée. [...] qualification prudente de
  l'exploitabilité, en distinguant absence de preuve indépendante observée et preuve d'absence. »
- E3. « Traiter séparément l'application de C_E aux conclusions établies et son extension aux conclusions sous hypothèses. Ne pas
  extrapoler les garanties formelles. »
- E4. Contre-modèles du déblocage direct d'INC-6 : spécification, tests ciblés, générateur F8 ; corriger F2-P1 et les limites
  déclarées sans modifier rétroactivement les résultats antérieurs (voir `AMENDEMENT_CAMPAGNE_A_V2.md`).
- E5. Aucun changement du noyau (satisfaction, certification, INC-5, INC-6, B5, F-26) : C_E est une qualification de sortie.

## 2. Définitions

- **Alias réfuté de K** : un fait `alias(A, B)` visible dans K (K:alias/2) dont le fait n'est pas certain (fondement proposé ou
  contesté) et dont les extrémités sont certainement distinctes (`satisfaction:certainement_distincts(K, A, B, Src)`, aux alias
  certains près). Le témoin est `Src`, la source du `distincts/3` certain. Les alias certains ne sont jamais réfutés (INV-K5).
- **K⁻** : le module de K privé de ses alias réfutés, toutes autres connaissances identiques (même version, même mode, mêmes
  désignations, clôtures, distinctions, fondements). K⁻ est un module dérivé, en mémoire, qui délègue à K tout prédicat de
  l'interface K sauf `alias/2`, filtré. Si K n'a aucun alias réfuté, K⁻ n'est pas construit et la garde est sans effet ni coût.
- **C_E(p)**, pour une preuve p rendue par le noyau pour un code `etabli` : le vérificateur accepte p sous K et la rejette sous K⁻
  avec pour seule raison `incompatibilites` (INC-5 ou INC-6). C'est le critère de l'étude B5, rejoué par le vérificateur
  indépendant (aucune quatrième écriture d'INC-5/INC-6).

## 3. Périmètre de la garde (lot 1 : conclusions établies sans hypothèse)

La garde s'applique aux codes de statut `etabli` dont les hypothèses sont vides (Hs = []). Pour chaque preuve p du code rendue dans
la sortie, on dispose de deux verdicts : V(p) sous K (existant) et V⁻(p) sous K⁻ (nouveau), chacun parmi accepte, rejete(Raisons),
non_verifie.

Qualification du code (dans cet ordre) :

1. K sans alias réfuté : aucun effet.
2. Il existe une preuve p rendue avec V⁻(p) = accepte : **preuve indépendante observée**, le code garde son exploitabilité calculée
   par les autres règles.
3. Toutes les preuves rendues ont V⁻ = rejete, chacune avec la seule raison `incompatibilites` : **inexploitable**, raison
   « alias réfuté : aucune des N preuves rendues ne tient sans les alias réfutés (preuve indépendante non observée ; énumération
   des preuves non exhaustive : son absence n'est pas établie) ; alias réfutés : R ». N est le nombre de preuves rendues.
4. Une preuve rendue a V⁻ = rejete pour une autre raison que `incompatibilites` seule : **inexploitable**, raison « alias réfuté :
   rejet sans les alias réfutés pour un autre motif (M) ; alias réfutés : R ». Ce cas n'est pas attendu (une preuve établie
   n'emploie un alias non certain que dans une lecture d'INC-5/6) ; il n'est ni une erreur levée (le document garde ses codes),
   ni un repli silencieux : il est nommé et les tests vérifient qu'il ne se produit pas sur les jeux connus.
5. Sinon (au moins une preuve sans V⁻, ou V⁻ = non_verifie, par exemple échéance passée, ou aucun verdict K⁻ fourni par
   l'appelant alors que K a des alias réfutés) : **inexploitable**, raison prudente « alias réfuté : vérification sans les alias
   réfutés incomplète (k sur N preuves examinées) ; alias réfutés : R ».

Le cas 3 n'affirme jamais que toutes les preuves possibles sont contaminées : il dit que parmi les preuves rendues, aucune
indépendante n'a été observée. Aucune « preuve d'absence » n'est produite dans ce lot : établir l'absence demanderait de rejouer
la satisfaction complète sous K⁻ (hors périmètre ; possible plus tard comme diagnostic, QB5-2).

R, la liste des alias réfutés **pertinents** : ceux dont le retrait fait tomber au moins une preuve (en pratique : tous les alias
réfutés de K dont une extrémité est dans une composante d'alias quelconques d'un candidat d'une preuve du code ; à défaut de pouvoir
le restreindre, tous les alias réfutés de K, triés). Chaque élément est rendu comme
`alias(A,B) [fondement F] réfuté par distincts(A',B',Src) [fondement F']`, F et F' étant les fondements de K (provenance comprise).
La liste est triée, sans troncature (décision de l’orchestrateur du 20/12 après revue : la relation en cause doit toujours être visible). Format textuel uniquement : **aucun champ
nouveau dans le protocole 1.3** (la raison est déjà une chaîne libre ; même choix que `postulat(P)`).

Ordre des raisons dans `exploitabilite` : K d'essai ; hypothèse non attestée ; **alias réfuté (C_E)** ; clôture postulée ;
masquage ; compilation partielle ; code incomplet ; document incomplet. C_E passe avant la clôture postulée pour rester visible
avec les K à clôtures postulées (convention d30, K Iconclass actuel).

## 4. Lot 2 : conclusions sous hypothèses (traitées séparément, E3)

Les codes à hypothèses (Hs ≠ [], `etablie_sous_hypotheses`, conditionnels) sont déjà inexploitables (« hypothèse non attestée »,
« conditionnel ») ; la garde ne change ni leur exploitabilité ni leur raison. Les garanties de l'étude B5 (C_E est correct et
complet pour la limite F2-L1 parmi les conclusions établies) **ne sont pas étendues** à ce lot : sous hypothèses, une preuve peut
être rejetée sous K⁻ parce qu'une hypothèse mentionne l'alias retiré, ce qui n'est pas une dépendance au sens de C_E. Le lot 2
est un **diagnostic** seulement : l'outil QB5-2 (§ 6) compte, pour ces conclusions, V⁻ et les raisons de rejet, sans en tirer de
qualification. Rien de ce lot n'entre dans la sortie de production.

## 5. Implémentation (contrat)

- Nouveau module Prolog `oedipamaas/socle/alias_refutes.pl` :
  - `alias_refutes(+K, -Rs)` : Rs = liste triée de `refute(alias(A,B), FondA, distincts(X,Y,Src), FondD)`.
  - `k_sans_alias_refutes(+K, -Kmoins)` : construit (ou retrouve, mémoïsé par K et par l'empreinte de Rs) le module dérivé K⁻.
    Kmoins délègue chaque prédicat défini de K (sauf `alias/2`) ; `alias/2` y est K:alias/2 moins les alias réfutés. Le module
    doit être indiscernable de K pour le vérificateur hors de `alias/2` (mêmes `predicate_property(_, defined)` sur l'interface).
  - `texte_alias_refutes(+Rs, -Texte)` : le rendu de R (§ 3).
  - `qualification_alias_refutes(+K, +Preuves, +VerdictsMoins, -Q)` : Q = aucun | independante_observee | depend(N, Texte) |
    autre_motif(Texte) | incomplet(K, N, Texte), selon § 3 (les verdicts K⁻ sont `Empreinte-accepte|rejete(Raisons)|non_verifie`,
    empreinte variant_sha1 de la preuve, comme les verdicts existants).
- La commande (`oedipamaas.pl`) : quand le vérificateur accepte une preuve sous K (enveloppe `noter_verdict`) et que K a des alias
  réfutés, elle appelle `verificateur:verifier(Kmoins, G, Q, LQ, P, V)` et note V⁻(P) (accepte, ou rejete avec les raisons de
  `rejete(Raisons)`). Cet appel ne doit pas repasser par l'enveloppe ni écraser le verdict sous K. Il obéit à l'échéance comme les
  autres : passé l'échéance on ne le commence pas (V⁻ = non_verifie). Un appel commencé n'est jamais interrompu.
- `sortie_noyau.pl` : `reglage(B, D, E, Vs, VsMoins)` accepté en plus des formes existantes (les formes /3 et /4 valent
  VsMoins = []). `exploitabilite/12` = /11 + l'argument de qualification C_E ; /11 délègue avec `aucun`. Les formes /7, /9, /11
  gardent leur comportement exact.
- Risques à vérifier et à documenter dans le rapport : mémoïsation du vérificateur (`vider_memo_graphes`, mémo par graphe) ou de la
  satisfaction indexée par la version de K, alors que K⁻ a la même version ; tout cache de ce type doit distinguer K⁻ de K.
- Interdits : modifier satisfaction.pl, verificateur.pl, codage.pl (le noyau) ; modifier un attendu existant d'après une sortie ;
  désactiver un test ; toucher aux références scellées ; ajouter un champ au protocole.
- Documentation : `docs/USAGES_SORTIE.md` (nouvelle raison, ses trois formes, ce qu'elle n'affirme pas), `docs/NOYAU_0_4.md` § 6
  (la limite INC-6 du 19/12 est désormais gardée en sortie par C_E pour les conclusions établies sans hypothèse ; la limite
  « chemin réfuté sans arête réfutée » n'est pas couverte, K = K⁻), `docs/INTEGRATION_NOYAU.md`. Renvoyer au registre, section XIV,
  sans y écrire.

## 6. QB5-2 : outil de diagnostic (aucun changement de noyau)

Porter le prototype `critere_b5.pl` (C_E, C_X borné à k ≤ 16, C_C) en outil de mesure hors production, sous
`outils/diagnostic_b5/` (Prolog), avec une commande qui prend un K compilé (module ou fichier `k.pl`) et un lot de documents, et
rend par conclusion : statut sous K, sous K⁻, C_E, C_X (ou « au-delà de la borne »), C_C, lot (1 établie sans hypothèse, 2 sous
hypothèses), INC-6 par arête. C_X et INC-6 par arête restent des diagnostics. L'outil sera lancé sur le K réel de la campagne B
quand il existera ; en attendant il est testé sur les témoins de l'étude et sur le K KSA-3 `complet`.

## 7. Critères d'acceptation

- A1. Témoins (noyau réel, K de test en mémoire) :
  - `inc6_direct` : code établi sous K ; sortie : inexploitable, raison C_E forme « aucune des N preuves rendues », R contient
    `alias(i_p,i_q)` et `distincts(i_p,i_q,src)` avec leurs fondements.
  - `f2_l1`, `inc6_chemin`, `inc6_direct_non_vide`, `l1_trois` : même traitement s'ils sont établis sans hypothèse sous K (sinon :
    pas d'effet de la garde, constaté et rapporté).
  - `direct_isole`, `temoin_neutre`, `temoin_amnon`, `chemin_sans_arete` : aucun effet de la garde (raison inchangée).
- A2. Témoin à preuve indépendante : un K où le code a deux preuves rendues, l'une par l'alias réfuté, l'autre indépendante :
  exploitabilité inchangée (si le noyau ne rend qu'une preuve, le constater et ne pas fabriquer le cas).
- A3. Qualification prudente : verdicts K⁻ absents ou `non_verifie` sur un K à alias réfutés → raison « vérification sans les
  alias réfutés incomplète », jamais « aucune des N preuves ».
- A4. Non-régression : sur un K sans alias réfuté, la sortie JSON est identique octet pour octet à celle d'avant (jeu KSA-3
  `attestees_seules`, les K de test existants) ; toutes les suites plunit et Python passent (aux 4 suites près qui demandent la
  base absente de ce conteneur, passées par la CI).
- A5. Sur KSA-3 `complet` : compter les codes touchés ; les 4 renforcements de `EFFETS_QA1_1912.md` restés sous hypothèses ne sont
  pas touchés (lot 2) ; toute autre conclusion touchée est rapportée cas par cas.
