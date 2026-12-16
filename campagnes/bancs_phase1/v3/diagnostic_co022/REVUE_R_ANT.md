# Revue ciblée R-ANT (auditeur sémantique), 07/12

Objet : commit 5c6479c (branche claude/n04-anteriorite, worktree /home/user/oedipamaas-ant-wt), base 00d5d9b.
Spécification : DECISION_R_ANT.md (précisions 1 à 6, E7 corrigé (B)) ; LISEZMOI.md du même dossier.
Rôle : semantic-auditor. Aucun fichier du dépôt modifié. Le K Iconclass n'a pas été chargé : seuls des K fictifs (harnais
t_harnais) ont servi.

Scripts des contre-exemples (brouillon, non versionnés) :
/tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/semantic-auditor_r_ant/
`ce_noyau.pl` (graphes), `ce_lecteur.pl` (lecteur, analyses UD faites à la main), `ce_bout.pl` (lecteur puis noyau),
`ce_verif.pl` (vérificateur), `ce_oracle.py` (oracle, MODALITES étendu en mémoire seulement). Lancement :
`cd /home/user/oedipamaas-ant-wt && ulimit -v 4000000 && LANG=C.UTF-8 LC_ALL=C.UTF-8 swipl -g main -t halt <script>`
(ou `main3` pour ce_bout.pl, `main4` pour ce_verif.pl). Les cas minimaux sont aussi recopiés ci-dessous.

## Verdict

**Fusionnable après corrections, sous réserve d'une décision (escalade, point 1).**

| # | Point | Verdict | Gravité |
|---|---|---|---|
| 1 | Sûreté : « la règle ne fait que retirer des conclusions » | **à décider (escalade)** : faux au niveau du statut | haute (invariant) |
| 2a | Précision 3 (passif parfait sous after/après) | non conforme | moyenne (une conclusion est gardée) |
| 2b | Précision 4 / D6 (after + présent progressif fini) | non conforme | faible (côté sûr) |
| 2c | « had been V-ing » pris pour un passif parfait | non conforme | faible (une conclusion est gardée) |
| 2d | Coordination sous un seul marqueur | à décider (D1 contre E3) | moyenne |
| 2e | « Salome had danced. » lu comme propriété | à décider (hors du périmètre strict) | faible |
| 3 | mondes.pl:262 | conforme | — |
| 4 | E7 (B) | conforme ; la documentation n'est pas à jour | faible (documentation) |
| 5 | Oracle et validation des annotations | il faut étendre l'oracle (D3-b) ; l'annotation demande une décision | moyenne |
| 6 | Tests | 39 (+64) et 59 (+487) passent ; il manque des tests | — |

## 1. Sûreté : la règle ne retire pas seulement des conclusions (à décider, escalade)

Constat. Chaque appui (positif, négatif, rôle) exige `modalite(A, affirme)` (satisfaction.pl:185-186, verificateur.pl:536,
satisfaction_reference.pl:145). Passer d'`affirme` à `anterieur` ne fait donc que **retirer des appuis**, positifs comme
négatifs. Le statut, lui, n'est pas monotone en les appuis :
- une substitution n'est certifiable que si aucun de ses atomes n'a d'appui négatif (`candidats_d_atome`,
  satisfaction.pl:898 : `\+ appui(K, M, Ai, neg, _, _)`) ; `conteste/4` (satisfaction.pl:1027-1031) a le même effet ;
- `contradictoire` passe avant `ecartee` (satisfaction.pl:1087-1089).

Retirer un appui négatif peut donc **établir**, et retirer un appui positif peut **écarter**. Le noyau, l'interpréteur de
référence et l'oracle (MODALITES étendu en mémoire) donnent les mêmes résultats, et le vérificateur accepte la preuve.

Requête `et([evenement(v(e), dance), role(v(e), agent, v(x))])` ; K fictif : dance, sing, woman (un sens chacun,
inventaire exhaustif).

- **CE-A** (le texte : « The woman, not having danced, dances. »). Graphe : `entite(e1,woman)`,
  `evenement(v1,dance)` neg, `evenement(v2,dance)`, `role(v2,agent,e1)` (et la même chose avec `role(v1,agent,e1)`).
  - Sans R-ANT : `contradictoire`.
  - Avec `modalite(v1, anterieur)` : **`etablie`**.
  - Le chemin complet (lecteur, puis noyau) le reproduit.
  - Le vérificateur accepte la preuve sur le graphe R-ANT. Il rejette la même preuve sur le graphe sans R-ANT, pour la
    raison `pas_d_appui_negatif`.
- **CE-B** (le texte : « After the woman danced, she does not dance and she sings. »). Le lecteur donne : v_1_4 dance pos
  (subordonnée after), v_1_9 dance neg sans rôle, v_1_12 sing.
  - Sans R-ANT : `contradictoire`.
  - Avec R-ANT : **`ecartee`**. La substitution σ{e→sing} est réfutée par l'événement nié, que plus rien ne contredit.
  - Le même effet se produit sur un graphe avec des rôles explicites.

Lecture. Ces deux conclusions sont plausibles : l'antériorité lève une contradiction qui n'était que temporelle. Mais
elles contredisent deux énoncés de la décision :
- l'en-tête : « la règle ne fait que retirer des conclusions » ;
- E2 : « jamais `ecartee` », qui ne vaut que pour un texte sans négation. Le générateur de test_anteriorite_spec.pl
  (`graphe_aleatoire`) ne produit d'ailleurs aucune négation.

La précision 1 dit vrai pour l'événement nié et marqué : il ne fonde aucune négation. Elle omet l'effet de ce retrait
sur la certification.

Options (décision de l'orchestrateur) :
- (a) Accepter. L'invariant devient : « R-ANT ne retire que des appuis ; un `contradictoire` dont un côté n'était qu'un
  événement antérieur peut devenir `etablie` ou `ecartee` ». On l'inscrit au bilan et on ajoute CE-A et CE-B comme tests.
- (b) Ne marquer que les événements de polarité `pos`. Cela supprime CE-A, pas CE-B.
- (c) Supprimer CE-B aussi. Cela demande soit de toucher au noyau (exclu par D3-b), soit de renoncer à R-ANT sur les
  événements positifs.

La correction de mondes.pl ouvre le même canal sous REFONTE : un événement qui passe de `represente` à une autre portée
perd ses appuis.

Pas d'autre chemin trouvé. Les règles d'absence ne regardent pas la modalité des événements :
- `nue/2` ;
- `predicative/2` ;
- `nombre`, `distincts`, D30 (`existence_supposee`) et D31 : sur des entités ;
- les négations nues : sur des entités.

R-ANT ne touche à aucune entité (E5 vérifié). codage.pl, sortie_noyau.pl et normalisation.pl sont génériques.

projection.pl (l'outil outils/vertical/projeter.pl seulement, hors moteur) a le même défaut. Avec « Having danced, she
does not dance », l'unité `mot(dance)` y passait de `vrai` à `nie` (`contredit`), car `etat/3` lit `contredit/2`, qui
ignore la modalité : c'est le défaut connu de la précision 1. Gravité faible.

## 2. Le lecteur (interpretation.pl:551-584)

Conformes (exécutés) : having, had, ayant, avait, eut, « après avoir », « après que + a dansé », after + prétérit ou
gérondif ; le parfait présent, le futur et être + participe ne sont pas marqués ; E3, E4 (possible, ancien, may have),
E5, E6 ; la polarité est conservée (précision 1) ; tous les genres.

- **2a. Non conforme à la précision 3.** interpretation.pl:563 pose `\+ passif_parfait(Ts, T)` avant les deux branches,
  donc aussi avant la branche after/après. Exemples :
  - « After the nail had been drawn by Nicodemus, Joseph lowers the body » : drawn reste `pos-affirme` ;
  - « After having been beaten, Joseph lowers the body » : `pos-affirme`.

  Attendu : `anterieur`. L'événement reste un appui. (Sans complément d'agent, « after the nail had been drawn » donne
  une propriété, pas un événement, et R-ANT ne s'applique pas.) Correction : réserver l'exclusion du passif parfait à la
  première branche.
- **2b. Non conforme à la précision 4.** interpretation.pl:568-569 ne teste que les traits de T, pas ceux de son
  auxiliaire fini. Exemples :
  - « After Salome is dancing before Herod, … » : `anterieur`, alors que la précision 4 attend `affirme` ;
  - « After the woman is holding the child, … » : `anterieur`.

  Le cas analogue du passif présent est à décider (même logique que D6) : « After the nail is drawn by Nicodemus » et
  « Après que le clou est retiré par Nicodème » donnent `anterieur`. Le défaut est du côté sûr.
- **2c.** interpretation.pl:583 : `passif_parfait` prend pour passif tout enfant de forme « been »/« été ». « After
  Salome had been dancing before Herod » (actif, plus-que-parfait progressif) reste `affirme` ; sous after, le spec
  attend `anterieur`.
- **2d. À décider.** Coordination sous un seul marqueur. Le second conjoint reste `affirme` :
  - « Salome, having danced and sung, receives the head » : sung ;
  - « Après avoir dansé et chanté, Salomé reçoit la tête » : chanté ;
  - « After Nicodemus drew the nail and lowered the body, Joseph weeps » : lowered.

  En UD, le conjoint dépend du premier verbe. E3 (« pas d'héritage aux dépendants ») interdit donc à la lettre une
  propagation que D1 (a) semble vouloir.

  Options : (i) laisser ainsi (côté non sûr) ; (ii) propager par `conj` au conjoint qui n'a ni auxiliaire, ni marque,
  ni sujet propre. Le choix (ii) précise E3.
- **2e. À décider, hors du périmètre strict.** « Salome had danced. » et « Salomé avait dansé. » (participe racine sans
  complément) sont lus `propriete(q, Salome, dance)` `affirme`. Ce n'est pas un événement, donc R-ANT ne s'applique pas,
  bien que le marqueur soit explicite. La lecture est antérieure à R-ANT (« should have danced » donne aussi une
  propriété `affirme`).
- Remarque (côté sûr, conforme à la lettre de D1) : « doit avoir dansé » (infinitif passé, `devoir` absent des verbes
  modaux) donne `anterieur`.

## 3. mondes.pl:262 : conforme

L'ancienne forme, `memberchk(V-MV, VMs), V == A`, unifiait V avec la clé de la première paire : seul le premier
événement était requalifié, et les autres retombaient à `represente` (`entites_de` rend [] pour un événement). La
nouvelle forme, `memberchk(A-MV, VMs)`, cherche avec A lié, donc la paire de cet événement (les clés sont uniques :
findall sur `evenement/3`). `mondes/5` n'est appelé que par `ancrer/6` (interpretation.pl:866-868), c'est-à-dire avec
`OEDIPAMAAS_REFONTE=1`, un genre autre que `description` et un ancrage autre que v1. La correction n'a donc aucun effet
hors REFONTE.

Sous REFONTE, elle ne fait que passer des événements de `represente` à `histoire`, `oeuvre`, … (par exemple tout
événement au passé : `monde_proposition`, mondes.pl:150), avec le canal non monotone du point 1.

## 4. E7 (B) : conforme

- `raison/5` (requetes_iconclass.pl:281-282) donne bien `construction_modale(anterieur)`. Exécuté sur le libellé
  « … having slain the dog » : conditions `[type(dog), evenement(slay), role(patient)]`, raisons
  `[construction_modale(anterieur)]`.
- Le statut est alors **`non_prise_en_charge`** (requetes_iconclass.pl:59-60), pas `partielle`. codage.pl:97 et :184
  ne retiennent que `compilee` et `partielle` : la définition ne sert donc à rien. C'est sûr.
- `condition/4` ne lit aucun qualificatif. Aucun `anterieur` n'entre dans une condition (le test e7 de la spec le
  vérifie).
- Écart de documentation : docs/ASSERTIONS.md:70-72 dit encore « Point ouvert (E7) … Décision de l'orchestrateur
  attendue ». Il faut y écrire la décision (B) et l'effet réel (`non_prise_en_charge`, perte de couverture assumée).

## 5. Oracle et validation des annotations

- tests/oracle/oracle_noyau.py:57 (`MODALITES`, repris par oracle_noyau_04.py par `O.MODALITES`) n'a pas `anterieur`.
  `valider()` (oracle_noyau.py:149) **rejette** tout graphe qui en contient : `construire_graphe` lève
  `ValueError([('qualificatif','v1')])` (exécuté). Le noyau, lui, l'accepte : les deux divergent sur la validité du
  graphe.
- Le traitement des modalités est déjà générique : seule compte l'égalité `q.modalite == "affirme"` (oracle_noyau.py:201).
  Il suffit d'ajouter `"anterieur"` au tuple, ce que demande D3-b (« la validation des assertions »), pas une sortie du
  moteur. Avec cet ajout fait en mémoire, l'oracle donne exactement CE-A (contradictoire → etablie) et CE-B
  (contradictoire → ecartee), comme le noyau.
- Effet de bord à prévoir : les générateurs tirent dans `MODALITES[1:]` (oracle_noyau.py:1299, oracle_noyau_04.py:1734).
  Les suites aléatoires de graine fixe changent, ce qu'il faut noter au journal.
- outils/graphes/valider_annotations.py:13 et docs/BANC_GRAPHES.md:113 (le vocabulaire des annotateurs) : savoir si
  les annotateurs ont le droit d'employer `anterieur` est une décision sur la référence d'annotation (ANNOTATION_REFERENCE),
  pas une correction. À formuler.

## 6. Tests

Exécutés :
- test_anteriorite.pl : 39 (+64) passent ;
- test_anteriorite_spec.pl : 59 (+487) passent ;
- test_assertions et test_surete_lecteur passent aussi.

Rien n'indique un attendu ajusté au code. La liste du LISEZMOI § 6 et les attendus coïncident.

En revanche, le fichier de spécification précède les précisions et E7 (B). Il manque :
1. CE-A et CE-B au niveau du noyau (négation et `anterieur`), avec l'attendu fixé par la décision du point 1. Le
   générateur doit aussi tirer des négations.
2. Précision 3, en et fr : « after the nail had been drawn by N », « after having been beaten », « après que le clou
   avait été retiré par N » → `anterieur`.
3. Précision 4 : « after Salome is dancing before Herod » → `affirme`. Le passif présent sous after, selon la décision.
4. « after Salome had been dancing » → `anterieur`.
5. Coordination (2d), selon la décision.
6. E7 (B) : un libellé au parfait est `non_prise_en_charge` avec `construction_modale(anterieur)`, et codage ne le
   retient pas.
7. Précision 5 : sous REFONTE, en cartel, un événement au passé marqué porte `modalite anterieur` et
   `portee histoire` ensemble.
8. L'oracle : un graphe avec `anterieur` est valide, et le test différentiel couvre cette valeur.
