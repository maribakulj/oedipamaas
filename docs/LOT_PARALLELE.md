# Le lot en parallèle : un fork après le chargement, avec une file de travail (23/12/2026)

Piste P4 de `docs/mesures/OPTIMISATION_PISTES_2212.md`. Décision de la propriétaire (22/12) : « privilégier le parallélisme
par fork avec une file de travail plutôt que les threads partagés ».

## 1. Usage

```
swipl oedipamaas/socle/commande_parallele.pl --base BASE --entree E.jsonl --sortie S.jsonl [--fils N] [options de la commande]
```

- `--fils N` : nombre de fils (entier >= 1). Défaut : le nombre de processeurs moins un, au moins 1.
- Les autres options sont celles de la commande (`--k`, `--delai-ms`, `--budget`, `--strict`, `--preference`, …).
- Refusés, avec le code 2 : `--texte` (un seul document : la commande), `--raisonneur historique-t1t2` (la commande déclare que
  la sortie de la baseline dépend du lot : défaut connu et figé, `docs/INTEGRATION_NOYAU.md`), `OEDIPAMAAS_MESURE_ETAPES` (un
  fichier par processus), un système sans `fork/1` (`fork_indisponible` ; aucun repli sur la série).
- La commande en série (`socle/commande.pl`) ne change pas.

Sortie : `S.jsonl` (les lignes, dans l'ordre de l'entrée) et `S.manifeste.json`, comme la commande ; `S.jsonl.pertes.json`, les
fils perdus (§ 3) ; le résumé de la commande sur la sortie standard ; sur la sortie d'erreur, une ligne de compte du pilote :

```
{"lot_parallele": {"documents_abandonnes":0, "documents_ecrits":60, "documents_en_erreur":0, "documents_lus":60,
                   "documents_relances":0, "fils":3, "fils_crees":3, "fils_perdus":0}}
```

`documents_en_erreur` compte toutes les lignes en erreur du lot (celles de la commande comprises) ;
`documents_abandonnes`, celles que la perte de deux fils a laissées sans codage. Code de sortie : celui de la commande
(1 si un document est en `erreur_interne` ou `sortie_non_conforme`, donc si un document est abandonné).

## 2. Fonctionnement

Le pilote (`socle/lot_parallele.pl`) appelle `oedipamaas:main/1` après avoir remplacé, dans son seul processus, la boucle des
documents (`oedipamaas:parcourir/7`) : options, contrôles, refus, chargement de K et de la base, lecture de l'entrée,
analyse UDPipe de tout le lot, fichier `.partiel`, manifeste et codes de sortie sont ceux de la commande, sans copie ni
modification de `oedipamaas.pl`. Contre une commande remaniée, trois contrôles :

- le pilote refuse de démarrer si un des prédicats qu'il emploie a disparu ;
- la boucle en série (`ecrire_et_compter/4`) lève une erreur si elle est atteinte ;
- si la commande n'a pas appelé `parcourir/7` (la distribution), le pilote échoue avec `chemin_parallele_non_emprunte` et un
  code non nul : avant l'écriture du manifeste (`manifeste_du_lot/9`), et de toute façon au retour d'`executer/2`.

Ce dernier contrôle vient après le travail : une commande remaniée a alors pu écrire `S.jsonl` en série avant d'échouer.

Après le chargement, le pilote crée N fils par `fork`. Chaque fils reçoit un numéro de document à la fois, par un tube ; il
le code par les prédicats de la commande (`une_ligne/5`, `ecrire_ligne/2`, `compter_ligne/4`), écrit la ligne dans un fichier
du dossier `S.jsonl.partiel.parties.PID`, et rend le compte de cette ligne ; le document suivant lui est confié aussitôt. Le
pilote recopie les fichiers dans `S.jsonl.partiel`, par blocs et octet pour octet, dans l'ordre de l'entrée, et cumule les
comptes (un champ de compte inconnu est une erreur). **Le pilote ne tient jamais une ligne en mémoire** : une ligne de 100 Mo
ne lui coûte aucune copie. Un fils n'a aucun état partagé avec les autres ; il part de la mémoire du pilote, copiée à la
demande par le système.

## 3. La perte d'un fils

Signal (dont le tueur de mémoire du noyau), épuisement des piles qui tue le fils, sortie anormale : le pilote voit
la fin du tube, lit la cause (`wait`), et

1. écrit sur la sortie d'erreur une ligne nommant le fils, le document (identifiant et numéro de ligne), la tentative et la
   cause observée (la perte est aussi consignée dans `S.jsonl.pertes.json`, voir plus bas) ;
2. à la première perte, relance le document **une fois** dans un fils neuf ;
3. à la seconde, écrit à la place du document une ligne `erreur_interne` conforme au protocole (avec `declarations` s'il a un
   titre et qu'elle peut être établie), qui nomme les deux causes (sauf si la garde a dû la remplacer, voir plus bas) ; le lot continue et le code de sortie vaut 1.

**Une perte suivie d'une relance réussie ne laisse dans `S.jsonl` que la ligne normale du document** (une ligne par document,
identique à la série), et le manifeste de la commande ne change pas (objet fermé du protocole). Les pertes sont consignées à
côté, dans **`S.jsonl.pertes.json`**, écrit à chaque lot terminé, liste vide s'il n'y a eu aucune perte :

```
{"pertes": [{"document": "d2", "ligne": 2, "cause": "fils tué par le signal 9 (SIGKILL)", "tentative": 1,
             "issue": "relance_reussie"}]}
```

- une entrée par perte, dans l'ordre des lignes de l'entrée puis des tentatives ; `document` vaut `null` pour une ligne sans
  identifiant ; `ligne` est le numéro de ligne dans l'entrée ;
- `issue` est celle du document : `relance_reussie` (la seconde tentative a rendu la ligne) ou `erreur_interne` (les deux
  tentatives perdues) ;
- un fils qui finit mal **après** avoir rendu son dernier document (au congé) ne perd aucun document : il n'est dit que sur la
  sortie d'erreur ;
- écriture : le fichier est d'abord écrit en entier à côté (`S.jsonl.pertes.json.partiel`) et celui d'un lancement précédent
  supprimé, avant que la sortie ne soit remplacée ; il est renommé aussitôt après elle. Deux fichiers ne se renomment pas en
  une seule opération : un arrêt brutal entre les deux laisse `S.jsonl` sans fichier de pertes, jamais avec celui d'une autre
  sortie. Un lot qui échoue avant ce point laisse intacts la sortie, le manifeste et le fichier de pertes précédents. La
  commande en série ne connaît pas ce fichier : relancée sur le même `S.jsonl`, elle le laisse en place.

Une exception levée pendant l'établissement de la ligne d'un document (dans le calcul ou hors de lui) n'est pas une perte de
fils : le fils la rattrape par la même garde que la commande en série (`ligne_gardee/5`, docs/AUTOCHARGEMENT_DELAI.md) et rend
la ligne `erreur_interne` du document, identique à celle de la série ; le document n'est pas relancé. La construction de la
ligne abandonnée par le pilote est elle aussi gardée : une faute propre au document (y compris dans la validation de cette ligne)
donne une ligne `erreur_interne`, et le lot continue ; la ligne porte alors le message de la garde, et les causes de la perte restent
sur la sortie d'erreur et dans `S.jsonl.pertes.json`. Une faute qui empêcherait d'établir même la ligne de remplacement, pour tout
document (par exemple une validation cassée pour toute ligne), reste une perte du lot, visible (code 2) : c'est la limite écrite
dans docs/AUTOCHARGEMENT_DELAI.md. Conséquence voulue (même comportement qu'en série) : un épuisement de ressources rattrapé dans
le fils ne donne plus de seconde chance dans un fils neuf.

Un fils vérifie d'abord que les alarmes sonnent : le délai par document de la commande en dépend, et le fil d'alarmes de
`library(time)` n'est pas copié par `fork`. Si le pilote en avait lancé un avant de créer ses fils, tout le lot échoue
(`alarmes_inoperantes`) au lieu de coder sans délai.

### Un signal au pilote

SIGHUP, SIGINT et SIGTERM reçus par le pilote **pendant la distribution** : les fils sont arrêtés, le dossier des parties est
supprimé, la sortie, le manifeste et les pertes ne sont pas écrits, `S.jsonl.partiel` reste (comme pour toute interruption), et
le code de sortie est 128 + le numéro du signal (129, 130, 143). Hors de la distribution (chargement, manifeste) il n'y a ni
fils ni dossier : le comportement est celui de la commande. SIGKILL ne se rattrape pas (§ 5). Un signal reçu par un fils seul
le tue : c'est une perte comme une autre.

## 4. Identité et mesures

Contrôles faits le 23/12 (machine à 4 processeurs, 16 Go, SWI-Prolog 11.0.3 ; base et K du lot 3c, construits avant la PR #94 et
acceptés par `OEDIPAMAAS_INDEX_PERIME=accepter` : la série et le parallèle lisent le même état ; `--delai-ms 600000`).

**Identité** (règle de `docs/REPRODUCTIBILITE_LECTURE.md`, § 5) : sur `entree_60` (lot 3b) et pour N = 1, 2, 3, 60 documents
complets des deux côtés, 60 lignes identiques à la série hors `couts_ms` (clés et ordre compris), manifestes identiques hors
durées et empreinte de la sortie. De même sur les 58 documents restants quand on retire les deux plus longs.

Contrôle refait après les suites de la revue et la fusion de `main` (23/12, mêmes base et K, `OEDIPAMAAS_INDEX_PERIME=accepter`) :
sur les 10 premières lignes d'`entree_60`, à 2 fils et 600 s, 10 lignes identiques à la série hors `couts_ms`, manifestes identiques
hors durées et empreinte de la sortie, `pertes` vide (sorties hors dépôt : `donnees/banc_comparatif/lot_parallele_revue/`).

**L'identité n'est établie qu'à délai long** (600 s). Sous le délai par défaut de 30 s, les fils se disputent le processeur et la
mémoire : les documents interrompus par le délai peuvent ne pas être les mêmes qu'en série.

**Débit** (temps de mur de la phase des documents, du fichier `.partiel` créé à la fin du processus ; analyse UDPipe comprise).
La machine n'était pas libre : d'autres processus `swipl` calculaient pendant toutes les mesures (colonne « autres »). Les
rapports ci-dessous sont donc des minima indicatifs, pas une mesure propre ; la variation d'un lancement à l'autre sur cette
machine atteint ±30 %.

| voie | 60 documents (s) | rapport | autres (max) | 58 documents (s) | rapport | autres (max) |
|---|---|---|---|---|---|---|
| série | 1 081 | 1 | 5 | 272 | 1 | 2 |
| 1 fils | 866 | ×1,25 | 3 | 319 | ×0,85 | 2 |
| 2 fils | 576 | ×1,88 | 2 | 183 | ×1,49 | 2 |
| 3 fils | 530 | ×2,04 | 2 | 130 | ×2,1 | 2 |

Un seul fils fait le même travail que la série : l'écart entre les deux (de −20 % à +17 %) donne la mesure du bruit. La série
de 60 documents a été prise avec plus de charge que le reste : ses rapports sont surévalués.

Sur 60 documents, deux documents prennent à eux seuls les trois quarts du temps en série (560 s et 247 s) : le débit d'un lot
est borné par son document le plus long. Sur 58 documents, la file donne ×1,49 à 2 fils et ×2,1 à 3 fils (avec 2 autres
processus actifs sur 4 processeurs). Le chargement (environ 2 min par lancement) n'est payé qu'une fois.

**Mémoire** (PSS totale du pilote et des fils pendant la phase des documents ; la série : son seul processus).

| voie | 60 documents (Go) | 58 documents (Go) |
|---|---|---|
| série | 2,9 | 2,8 |
| 1 fils | 2,5 | 2,5 |
| 2 fils | 3,0 | 2,8 |
| 3 fils | 3,3 | 3,2 |

Pic du pilote au chargement : 2,4 à 2,8 Go (RSS), puis 1,85 Go pendant la phase des documents (2,4 Go dans un lancement).
Par fils : PSS 1,3 à 1,5 Go au plus, dont 0,48 à 0,72 Go de mémoire privée. Trois fils coûtent environ 0,4 Go de plus que la
série, contre environ 2,5 à 2,9 Go par processus indépendant.

**Un défaut corrigé pendant le travail.** La première version lisait les réponses des fils par `read_term/3`, qui laisse la fin
de ligne dans le tampon : `wait_for_input/3` donnait le dernier fils servi pour prêt, le pilote l'attendait et les autres
restaient sans tâche. Les sorties étaient justes, mais la file était en série. Les réponses sont lues ligne par ligne, et le
test `un_document_lent_ne_retient_pas_la_file` garde ce point (il échoue sans la correction). Les durées prises avant la
correction sont gardées hors dépôt, comme mesures invalides.

## 5. Limites

- Linux (`fork`) seulement.
- Un fils **bloqué** sans mourir n'est pas détecté par le pilote. La garde de la commande (2 × délai + 5 s) n'entoure que le
  calcul du document (`calcul_noyau` : lecteur et noyau) : ni la validation de la sortie ni l'écriture de la ligne ne sont
  bornées, et un blocage dans du code natif peut ne pas être interrompu.
- Si le pilote est tué sans pouvoir réagir (SIGKILL, tueur de mémoire, ou un autre signal que SIGHUP, SIGINT, SIGTERM), chaque
  fils finit son document puis s'arrête (fin du tube) ; restent `S.jsonl.partiel` et le dossier des parties.
- Une erreur du pilote arrête ses fils mais laisse le dossier des parties (diagnostic).
- Le dossier des parties est à côté de la sortie : tant qu'un document lent retient l'ordre, les lignes suivantes y
  attendent (au plus la taille de la sortie).
- Comme la commande, le pilote garde en mémoire toute l'entrée et les analyses UDPipe du lot.
- Le débit est borné par le document le plus long : un document n'est pas découpé.
- Le pilote s'appuie sur des prédicats internes de `oedipamaas.pl` ; les tests (`tests/plunit/test_lot_parallele.pl`) le
  gardent.
