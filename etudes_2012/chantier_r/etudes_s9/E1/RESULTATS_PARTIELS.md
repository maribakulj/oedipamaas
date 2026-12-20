# E1 : résultats partiels (relevé mécanique ; jugement à l'aveugle non fait)

Rôle : ingénieur Python (étude de mesure E1). Protocole : `../PROTOCOLES.md` § E1 (sha256 vérifié). Listes et règle de classement :
`LISTES.md`, gelées avant le lancement (sha256 dans `EMPREINTES.tsv`). Moteur : `/home/user/oedipamaas`, branche
`claude/project-thread-49r76j`, HEAD `d023b4c9` (inchangé), raisonneur noyau, genre `description`, budget 300000. Aucune mesure
n'est un seuil ; aucune option de correction n'est appliquée.

## Lecture rapide

- **81 documents** distincts lancés (66 du banc de développement, qui couvrent les 124 lignes des deux fichiers ; 15 sondes), 0 erreur,
  0 document incomplet. 13 383 codes de statut ≥ conditionnel (13 372 conditionnel, 9 candidat, 2 etablissable).
- **13 codes seulement sont présomptifs** (0,1 %) : (i) 10, (ii) 3, (iii) 0, (iv) 13 370. Les comptes par preuve sont les mêmes (26 871 preuves).
- **13 items à juger** (`a_juger.jsonl`), clé séparée `cle_SCELLEE_E1.json`.
- **Seuls deux des 13 relèvent du cas visé par l'audit R1A** (« le sacrifice d'Isaac » : `type(e, sacrifice)` satisfait par le mot
  « sacrifice », sondes S02 et S03, code 71C131). Les huit autres (i) passent par un lien lexical d'un autre mot du texte vers un nom d'épisode
  (« sang » → assassinat, « end » / « rest » → death, « cadavre » → mort) : c'est de la polysémie lexicale, pas une présomption d'accomplissement
  à partir d'un nom d'épisode. La classe (i) est donc, d'après sa définition mécanique, plus large que la question posée.
- **Aucun code présomptif n'a de jugement de développement autre que `hors_etalon`** : l'étalon ne se prononce pas sur eux. Les deux codes que
  l'étalon interdit pour `accomplissement_presume` (73D662, 73D68, document B059, crucifixion) sont en (iv) : la règle ne les voit pas.
- **Hors classes du protocole** : l'événement `evenement(tuer)` / `evenement(die)` apparaît tel quel (chaîne d'un élément) pour 31E1 (B048) et 71C1313
  (sonde S08, « pour tuer »), mais sur une chaîne autre que celle de S0 : ils ne sont pas dans `iv_evt_direct` (0 code) et le sont sous la variante « toutes les
  chaînes » (`analyse/sensibilite_chaines.txt`). Le protocole ne les classe pas ; ils sont rapportés ici.

## Limites et doutes (déclarés)

1. **Base périmée.** Le moteur a tourné avec `OEDIPAMAAS_INDEX_PERIME=accepter` sur la base `/home/user/brouillons/r-tests/base`, produite par un code
   antérieur (avertissement complet dans `sorties/brut.stderr` ; `versions.reglages.index_perime` dans chaque sortie). Les requêtes compilées lues pour la
   règle (i) sont celles que le moteur a utilisées (même fichier), mais elles ne sont pas celles que le code de tête produirait.
2. **Règle (i) lexicale.** Elle repose sur la liste fermée de noms (LISTES § 4) et sur le type de requête `scene`/`recit`. « mort »/« death » désignent aussi
   le cadavre et l'allégorie, d'où 5 des 10 (i). Le jugement à l'aveugle tranche ; aucune règle n'est ajustée d'après ces résultats.
3. **Chaîne retenue pour une couverture** : celle de S0 (définition du moteur, `sortie_noyau:lien_lexical/3`). Autres chaînes : sensibilité chiffrée,
   +2 codes en événement direct, aucun en (ii) (`analyse/sensibilite_chaines.txt`). Classes inchangées.
4. **Classe (iii) vide** : aucune preuve n'a à la fois un nom d'épisode et une hyperonymie d'accomplissement. Le code d'un cas (iii) n'est donc pas testé ici.
5. **Pas de contrôles dans `a_juger.jsonl`** (le contrat ne demande que les classes (i)-(iii)) : sans items (iv) de contrôle, le jugement ne peut pas calibrer
   les annotateurs. 13 items sont peu pour un accord entre annotateurs (pas d'IC utile).
6. **Sondes sans code** : S01 (titre seul), S15 (genre `titre`), et, sans erreur ni avertissement, S09, S12, S13 (0 code, tous statuts). Ce sont des sorties du
   moteur, comptées ; non expliquées ici.
7. **Corpus** : les 58 lignes identiques entre les deux fichiers du banc sont lancées une fois ; le jugement de développement (étalon R3) ne couvre que
   les 64 lignes v1.1 ; 2 documents propres au fichier v1.0 et les sondes n'en ont pas.
8. **Nombre de codes ≥ conditionnel** (≈ 165 par document) : presque tous sont du bruit lexical (cf. exemples (iv)) ; la proportion présomptive est donc
   faible par construction. Le dénominateur utile pour une politique serait le nombre de codes réellement retenus par une sélection : non mesuré ici.

## Options de correction (non appliquées ; à arbitrer)

Pistes d'après la lecture du code, coûts relatifs estimés, sans mesure : (a) marquer l'événement compilé d'un nom d'épisode (`type(e, sacrifice)`)
comme `désignation` plutôt que `accomplissement` dans la compilation (Prolog, `requetes_iconclass.pl`) : coût moyen, touche la compilation et les
requêtes à recompiler ; (b) exiger, pour un nom d'épisode, que le mot du texte soit le nom lui-même (lien `mot_egal_type`) : coût faible, aurait retiré 8 des 10 (i)
du présent relevé, mais retire aussi des (i) légitimes éventuels ; (c) n'ouvrir l'hyperonymie d'accomplissement qu'avec une hypothèse nommée (`accomplissement_presume`
en tant que nature d'hypothèse) : coût élevé, touche le noyau (décision conceptuelle). Aucune n'est recommandée avant le jugement à l'aveugle.

## Fichiers

`LISTES.md`, `EMPREINTES.tsv`, `GRAINE.txt` ; `entrees/` (docs.jsonl, index.json) ; `sorties/` (brut.jsonl, manifeste, stderr, HEAD du moteur) ; `analyse/`
(lignes_codes.jsonl : une ligne par code ≥ conditionnel avec sa classe et ses preuves ; par_code.tsv ; par_cas.tsv ; erreurs.json ; comptes.json ;
sensibilite_chaines.txt ; tables.md) ; `a_juger.jsonl` ; `cle_SCELLEE_E1.json` (ne pas communiquer aux annotateurs) ; `scripts/`.

# Tables (reprise de `analyse/tables.md`)

## T1. Exécution
Documents lancés : 81 ; lus : 81 ; en erreur : 0 ; incomplets : 0.
Codes de statut ≥ conditionnel (contrat X1) : conditionnel 13372, candidat 9, etablissable 2 ; total 13383.

## T2. Comptes par classe, documents distincts (81 = 66 du banc + 15 sondes), codes de statut ≥ conditionnel
| population | (i) | (ii) | (iii) | (iv) | total |
|---|---|---|---|---|---|
| tous les documents | 10 | 3 | 0 | 13370 | 13383 |
| banc (66 docs distincts) | 8 | 2 | 0 | 12945 | 12955 |
| sondes (15) | 2 | 1 | 0 | 425 | 428 |
| fr | 5 | 0 | 0 | 8039 | 8044 |
| en | 5 | 3 | 0 | 5331 | 5339 |

Codes présomptifs ((i)-(iii)) : 13 sur 13383 (0.1 %).

Par ligne de banc (un document partagé est compté dans chaque fichier qui le contient) :
| fichier | (i) | (ii) | (iii) | (iv) | total |
|---|---|---|---|---|---|
| cas_developpement (60 lignes) | 5 | 2 | 0 | 11806 | 11813 |
| cas_v1_1_developpement (64 lignes) | 7 | 2 | 0 | 12592 | 12601 |

Par preuve (toutes les preuves des codes ≥ conditionnel) : i/accepte 10, ii/accepte 3, iv/accepte 26871.

## T3. Sous-étiquettes
Codes (ii) ou (iii) : 3 ; premiers jugements d'hyperonymie par liste (au plus 4 par code) : verbe 2, nom 1.
`sans_preuve_acceptee` : 0 codes. `iv_evt_direct` (verbe d'accomplissement employé tel quel, chaîne d'un élément ; sous-étiquette de (iv), non jugée) : 0 codes (iv) sur 13370.

## T4. Par code (codes ayant au moins une occurrence (i)-(iii) ; le détail de tous les codes : `analyse/par_code.tsv`)
| code | libellé (en) | (i) | (ii) | (iii) | (iv) |
|---|---|---|---|---|---|
| 44G5111 | murder | 3 | 0 | 0 | 0 |
| 31E1 | dying | 0 | 2 | 0 | 3 |
| 11L541411 | Death (as one of the Four Last Things) | 2 | 0 | 0 | 0 |
| 31F27 | Death as devilish being | 2 | 0 | 0 | 0 |
| 71C131 | the sacrifice of Isaac (Genesis 22) | 2 | 0 | 0 | 0 |
| 42D4 | after the death of one of the married couple | 1 | 0 | 0 | 0 |
| 43C1131 | the kill (~ hunting) | 0 | 1 | 0 | 0 |

## T5. Par cas (fichier v1.1 ; fr + en additionnés ; tous les cas : `analyse/par_cas.tsv`, fichier v1.0 compris)
| cas | famille | (i) | (ii) | (iii) | (iv) | total ≥ cond. |
|---|---|---|---|---|---|---|
| oedipe-jocaste-F4 | F4 | 3 | 0 | 0 | 365 | 368 |
| noces-cana-F3 | F3 | 2 | 0 | 0 | 464 | 466 |
| mort-cesar-F1 | F1 | 1 | 0 | 0 | 346 | 347 |
| transfiguration-F3 | F3 | 0 | 1 | 0 | 435 | 436 |
| roue-fortune-F5 | F5 | 1 | 0 | 0 | 414 | 415 |
| vocation-matthieu-F6 | F6 | 0 | 1 | 0 | 486 | 487 |
| cain-abel-F1 | F1 | 0 | 0 | 0 | 349 | 349 |
| salome-tete-F1 | F1 | 0 | 0 | 0 | 406 | 406 |
| persee-meduse-F1 | F1 | 0 | 0 | 0 | 447 | 447 |
| lucrece-mort-F1 | F1 | 0 | 0 | 0 | 386 | 386 |
| ravana-sita-F1 | F1 | 0 | 0 | 0 | 402 | 402 |
| sacrifice-isaac-F2 | F2 | 0 | 0 | 0 | 493 | 493 |
| tentation-christ-F2 | F2 | 0 | 0 | 0 | 395 | 395 |
| joseph-putiphar-F2 | F2 | 0 | 0 | 0 | 329 | 329 |
| jugement-salomon-F2 | F2 | 0 | 0 | 0 | 418 | 418 |
| femme-adultere-F2 | F2 | 0 | 0 | 0 | 443 | 443 |
| orphee-eurydice-F2 | F2 | 0 | 0 | 0 | 515 | 515 |
| retour-fils-prodigue-F3 | F3 | 0 | 0 | 0 | 306 | 306 |
| bethsabee-bain-F3 | F3 | 0 | 0 | 0 | 376 | 376 |
| naissance-bouddha-F3 | F3 | 0 | 0 | 0 | 442 | 442 |
| david-goliath-F4 | F4 | 0 | 0 | 0 | 313 | 313 |
| adoration-mages-F4 | F4 | 0 | 0 | 0 | 515 | 515 |
| madeleine-penitente-F4 | F4 | 0 | 0 | 0 | 316 | 316 |
| mort-cleopatre-F4 | F4 | 0 | 0 | 0 | 268 | 268 |
| abraham-fils-identite-F4 | F4 | 0 | 0 | 0 | 400 | 400 |
| radeau-meduse-F5 | F5 | 0 | 0 | 0 | 275 | 275 |
| vanite-nature-morte-F5 | F5 | 0 | 0 | 0 | 297 | 297 |
| navire-etat-F5 | F5 | 0 | 0 | 0 | 431 | 431 |
| fils-prodigue-taverne-F6 | F6 | 0 | 0 | 0 | 413 | 413 |
| crucifixion-erection-F6 | F6 | 0 | 0 | 0 | 373 | 373 |
| mort-harold-F7 | F7 | 0 | 0 | 0 | 440 | 440 |
| monnaie-dictateur-F7 | F7 | 0 | 0 | 0 | 334 | 334 |

Cas du banc v1.1 sans aucun code ≥ conditionnel : aucun.

## T6. Croisement avec le jugement de développement (étalon R3, 64 lignes v1.1 ; classe d'un code selon `comparaison.classe`)
| jugement de développement | (i) | (ii) | (iii) | (iv) | total |
|---|---|---|---|---|---|
| hors_etalon | 7 | 2 | 0 | 12262 | 12271 |
| exact | 0 | 0 | 0 | 150 | 150 |
| generalisation | 0 | 0 | 0 | 108 | 108 |
| surspecification | 0 | 0 | 0 | 50 | 50 |
| interdit:identification_par_titre | 0 | 0 | 0 | 19 | 19 |
| interdit:accomplissement_presume | 0 | 0 | 0 | 2 | 2 |
| interdit:lecture_litterale | 0 | 0 | 0 | 1 | 1 |

Codes que l'étalon interdit pour `accomplissement_presume` : 2 ; parmi eux (i)-(iii) : 0 ; (iv) : 2.
Détail (document, cas, code, statut, classe) : B059, crucifixion-erection-F6, 73D662, conditionnel, (iv) ; B059, crucifixion-erection-F6, 73D68, conditionnel, (iv).
Les sondes et les 2 documents propres au fichier v1.0 n'ont pas de jugement de développement.

Parmi les codes présomptifs (i)-(iii) avec jugement : hors_etalon 9, exact 0, generalisation 0, surspecification 0, interdit:identification_par_titre 0, interdit:accomplissement_presume 0, interdit:lecture_litterale 0.

## T6 bis. Détail des codes présomptifs (i)-(iii) : mot du texte qui porte le lien, chaîne lexicale (lemmes WordNet et identifiants)
- (i) `B032` (en) `11L541411` « Death (as one of the Four Last Things) » : (i) type(e_1_1,death) ← mot « end » : end/destruction/death(114562960)
- (i) `B062` (en) `11L541411` « Death (as one of the Four Last Things) » : (i) type(e_1_1,death) ← mot « rest » : rest/eternal rest/sleep(113962765) > death(113962498)
- (i) `B032` (en) `31F27` « Death as devilish being » : (i) type(e_1_1,death) ← mot « end » : end/destruction/death(114562960)
- (i) `B062` (en) `31F27` « Death as devilish being » : (i) type(e_1_1,death) ← mot « rest » : rest/eternal rest/sleep(113962765) > death(113962498)
- (i) `B051` (fr) `42D4` « after the death of one of the married couple » : (i) type(e_1_3,mort) ← mot « cadavre » : dead(115123362)
- (i) `B009` (fr) `44G5111` « murder » : (i) type(e_1_1,assassinat) ← mot « sang » : bloodshed/gore(100221178) > murder/slaying/execution(100220522)
- (i) `B041` (fr) `44G5111` « murder » : (i) type(e_1_1,assassinat) ← mot « sang » : bloodshed/gore(100221178) > murder/slaying/execution(100220522)
- (i) `B061` (fr) `44G5111` « murder » : (i) type(e_1_1,assassinat) ← mot « sang » : bloodshed/gore(100221178) > murder/slaying/execution(100220522)
- (i) `sonde_S02` (fr) `71C131` « the sacrifice of Isaac (Genesis 22) » : (i) type(e_1_2,sacrifice) ← mot « sacrifice » : sacrifice(100130846)
- (i) `sonde_S03` (en) `71C131` « the sacrifice of Isaac (Genesis 22) » : (i) type(e_1_2,sacrifice) ← mot « sacrifice » : sacrifice(100130846)
- (ii) `B030` (en) `31E1` « dying » : (ii) evenement(die) ← mot « fall » : fall(202620213) > die/decease/perish(200358431) (verbe)
- (ii) `B058` (en) `31E1` « dying » : (ii) evenement(die) ← mot « fall » : fall(202620213) > die/decease/perish(200358431) (verbe)
- (ii) `sonde_S03` (en) `43C1131` « the kill (~ hunting) » : (ii) type(kill) ← mot « sacrifice » : sacrifice/ritual killing(100227595) > killing/kill/putting to death(100219012) (nom)

## T7. Dix exemples par classe (tirage `random.Random("E1-2026-12-20-jugement-exemples")` sur les lignes triées ; un exemple par document au plus quand c'est possible)
### Classe (i) : 10 codes ; 10 exemples
- `B032` (en, noces-cana-F3) code `31F27` « Death as devilish being », statut conditionnel, jugement dev. : hors_etalon ; (i) type(e_1_1,death) [requête scene]. Texte : « Around a long banquet table set in a vaulted hall, guests in sumptuous costumes listen to musicians. In the foreground, servants pour water from a pitcher into large stone jars. At one end of the table, a woman veiled in blue lean… »
- `B051` (fr, roue-fortune-F5) code `42D4` « after the death of one of the married couple », statut conditionnel, jugement dev. : hors_etalon ; (i) type(e_1_3,mort) [requête scene]. Texte : « Une grande roue verticale, que fait tourner à la manivelle une femme aux yeux bandés assise à son centre. Sur le pourtour, quatre hommes : l'un en haillons monte à gauche, un roi couronné trône au sommet, un autre dégringole à dro… »
- `sonde_S03` (en, S03) code `71C131` « the sacrifice of Isaac (Genesis 22) », statut conditionnel, jugement dev. : – ; (i) type(e_1_2,sacrifice) [requête scene]. Texte : « The sacrifice of Isaac by Abraham. »
- `B062` (en, oedipe-jocaste-F4) code `11L541411` « Death (as one of the Four Last Things) », statut conditionnel, jugement dev. : hors_etalon ; (i) type(e_1_1,death) [requête scene]. Texte : « In a palace chamber, a woman lies on the floor, motionless, a rope still knotted round her neck; the rest of the rope hangs from a beam. Kneeling beside her, a bearded man raises his hands, two large gold brooches pointed at his e… »
- `B061` (fr, oedipe-jocaste-F4) code `44G5111` « murder », statut conditionnel, jugement dev. : hors_etalon ; (i) type(e_1_1,assassinat) [requête scene]. Texte : « Dans une chambre de palais, une femme est étendue sur le sol, immobile, une corde encore nouée au cou ; le reste de la corde pend d'une poutre. À genoux près d'elle, un homme barbu lève les mains, deux grandes agrafes d'or dirigée… »
- `B009` (fr, mort-cesar-F1) code `44G5111` « murder », statut conditionnel, jugement dev. : hors_etalon ; (i) type(e_1_1,assassinat) [requête scene]. Texte : « Dans une salle à colonnes, un homme en toge, le visage à demi caché par un pan de son vêtement, s'effondre au pied d'une grande statue de marbre. Une dizaine d'hommes en toge l'entourent en brandissant des poignards ; le sol est t… »
- `B041` (fr, oedipe-jocaste-F4) code `44G5111` « murder », statut conditionnel, jugement dev. : – ; (i) type(e_1_1,assassinat) [requête scene]. Texte : « Dans une chambre de palais, une femme est pendue à une corde fixée à une poutre. À genoux près du corps qu'il vient de descendre, un homme barbu lève les mains, deux grandes agrafes d'or dirigées vers ses yeux d'où coule le sang. »
- `sonde_S02` (fr, S02) code `71C131` « the sacrifice of Isaac (Genesis 22) », statut conditionnel, jugement dev. : – ; (i) type(e_1_2,sacrifice) [requête scene]. Texte : « Le sacrifice d'Isaac par Abraham. »
- `B032` (en, noces-cana-F3) code `11L541411` « Death (as one of the Four Last Things) », statut conditionnel, jugement dev. : hors_etalon ; (i) type(e_1_1,death) [requête scene]. Texte : « Around a long banquet table set in a vaulted hall, guests in sumptuous costumes listen to musicians. In the foreground, servants pour water from a pitcher into large stone jars. At one end of the table, a woman veiled in blue lean… »
- `B062` (en, oedipe-jocaste-F4) code `31F27` « Death as devilish being », statut conditionnel, jugement dev. : hors_etalon ; (i) type(e_1_1,death) [requête scene]. Texte : « In a palace chamber, a woman lies on the floor, motionless, a rope still knotted round her neck; the rest of the rope hangs from a beam. Kneeling beside her, a bearded man raises his hands, two large gold brooches pointed at his e… »

### Classe (ii) : 3 codes ; 3 exemples
- `B058` (en, vocation-matthieu-F6) code `31E1` « dying », statut conditionnel, jugement dev. : hors_etalon ; (ii) evenement(die) ← fall : fall(202620213) > die/decease/perish(200358431) (verbe). Texte : « In a dark room, five men in period dress, their heads covered by hats, count coins around a table. A beam of light falls from a high window towards the right, where two men enter: one, seen from behind, raises his arm. A bearded m… »
- `sonde_S03` (en, S03) code `43C1131` « the kill (~ hunting) », statut conditionnel, jugement dev. : – ; (ii) type(kill) ← sacrifice : sacrifice/ritual killing(100227595) > killing/kill/putting to death(100219012) (nom). Texte : « The sacrifice of Isaac by Abraham. »
- `B030` (en, transfiguration-F3) code `31E1` « dying », statut conditionnel, jugement dev. : hors_etalon ; (ii) evenement(die) ← fall : fall(202620213) > die/decease/perish(200358431) (verbe). Texte : « On the summit of a mountain, a man in dazzling white garments, lifted off the ground, spreads his arms. On either side, two smaller figures float at his height. Below, three men have fallen to the ground, one shielding his eyes; a… »

### Classe (iii) : 0 codes ; 0 exemples

### Classe (iv) : 13370 codes ; 10 exemples
- `B059` (fr, crucifixion-erection-F6) code `31D12` « youth, young man, adolescent », statut conditionnel, jugement dev. : hors_etalon. Texte : « Sur une colline, des hommes en armure hissent à la force des bras et à l'aide de cordes une grande croix de bois à laquelle un homme est déjà cloué ; la croix est à demi relevée, encore oblique. Au pied, un petit groupe de femmes … »
- `B049` (fr, vanite-nature-morte-F5) code `42F32` « (household) utensils and implements », statut conditionnel, jugement dev. : hors_etalon. Texte : « Sur une table de bois, un crâne, un sablier, un livre ouvert, une bougie éteinte dont la fumée monte encore, une montre de gousset ouverte, des fleurs fanées dans un verre et une bulle de savon posée sur une pipe. Aucune figure hu… »
- `B027` (fr, bethsabee-bain-F3) code `25H2324` « straits, narrows », statut conditionnel, jugement dev. : hors_etalon. Texte : « Sur une terrasse au bord d'un bassin, une femme nue est assise, une jeune servante agenouillée lui peignant les cheveux. Elle tient une lettre dans la main gauche. Sur la terrasse d'un palais lointain, à l'arrière-plan, un homme e… »
- `B052` (en, roue-fortune-F5) code `41A761` « bed », statut conditionnel, jugement dev. : hors_etalon. Texte : « A large vertical wheel, turned by a crank by a blindfolded woman seated at its centre. Around the rim, four men: one in rags climbs on the left, a crowned king sits enthroned at the top, another tumbles down on the right, a corpse… »
- `B032` (en, noces-cana-F3) code `43B51` « in or beside the water (on the beach) », statut conditionnel, jugement dev. : hors_etalon. Texte : « Around a long banquet table set in a vaulted hall, guests in sumptuous costumes listen to musicians. In the foreground, servants pour water from a pitcher into large stone jars. At one end of the table, a woman veiled in blue lean… »
- `B030` (en, transfiguration-F3) code `41D224` « sleeves », statut conditionnel, jugement dev. : hors_etalon. Texte : « On the summit of a mountain, a man in dazzling white garments, lifted off the ground, spreads his arms. On either side, two smaller figures float at his height. Below, three men have fallen to the ground, one shielding his eyes; a… »
- `sonde_S14` (en, S14) code `11D3` « Christ as adult », statut conditionnel, jugement dev. : –. Texte : « A woman sits alone at a table. »
- `B036` (en, david-goliath-F4) code `46A821` « communities, groups », statut conditionnel, jugement dev. : hors_etalon. Texte : « A young shepherd in a short tunic, a sling in his left hand, stands on the chest of a helmeted giant lying on his back. In his right hand he raises the giant's sword above his neck. A bloodied stone is lodged in the giant's forehe… »
- `B065` (fr, monnaie-dictateur-F7) code `71L13` « story of Asa, son of Abijah, king of Judah (1 Kings 15:9-24; 2 Chronicles 14-16) », statut conditionnel, jugement dev. : hors_etalon. Texte : « Une pièce d'argent romaine vue de l'avers : un profil d'homme au front dégarni, ceint d'une couronne de laurier, avec une légende périphérique en capitales latines, « CAESAR DICT PERPETVO ». Le revers n'est pas visible. »
- `B028` (en, bethsabee-bain-F3) code `46C22` « harbouring », statut conditionnel, jugement dev. : hors_etalon. Texte : « On a terrace beside a basin, a naked woman sits while a young maidservant kneels combing her hair. She holds a letter in her left hand. On the terrace of a distant palace in the background, a man in a cloak and crown leans over th… »
