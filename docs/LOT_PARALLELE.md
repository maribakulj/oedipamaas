# Le lot en parallèle : un fork après le chargement, avec une file de travail (23/12/2026)

Piste P4 de `docs/mesures/OPTIMISATION_PISTES_2212.md`. Décision de la propriétaire (22/12) : « privilégier le parallélisme
par fork avec une file de travail plutôt que les threads partagés ».

## 1. Usage

```
swipl oedipamaas/socle/commande_parallele.pl --base BASE --entree E.jsonl --sortie S.jsonl [--fils N] [options de la commande]
```

- `--fils N` : nombre de fils (entier >= 1). Défaut : le nombre de processeurs moins un, au moins 1.
- Les autres options sont celles de la commande (`--k`, `--delai-ms`, `--budget`, `--strict`, `--preference`, …).
- Refusés, avec le code 2 : `--texte` (un seul document : la commande), `OEDIPAMAAS_MESURE_ETAPES` (un fichier par processus),
  un système sans `fork/1` (`fork_indisponible` ; aucun repli sur la série).
- La commande en série (`socle/commande.pl`) ne change pas.

Sortie : `S.jsonl` (les lignes, dans l'ordre de l'entrée) et `S.manifeste.json`, comme la commande ; le résumé de la commande
sur la sortie standard ; sur la sortie d'erreur, une ligne de compte du pilote :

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
modification de `oedipamaas.pl`. La boucle en série (`ecrire_et_compter/4`) lève une erreur si elle est atteinte, et le
pilote refuse de démarrer si un des prédicats qu'il emploie a disparu : la commande remaniée ne peut pas retomber en série en
silence.

Après le chargement, le pilote crée N fils par `fork`. Chaque fils reçoit un numéro de document à la fois, par un tube ; il
le code par les prédicats de la commande (`une_ligne/5`, `ecrire_ligne/2`, `compter_ligne/4`), écrit la ligne dans un fichier
du dossier `S.jsonl.partiel.parties.PID`, et rend le compte de cette ligne ; le document suivant lui est confié aussitôt. Le
pilote recopie les fichiers dans `S.jsonl.partiel`, par blocs et octet pour octet, dans l'ordre de l'entrée, et cumule les
comptes (un champ de compte inconnu est une erreur). **Le pilote ne tient jamais une ligne en mémoire** : une ligne de 100 Mo
ne lui coûte aucune copie. Un fils n'a aucun état partagé avec les autres ; il part de la mémoire du pilote, copiée à la
demande par le système.

## 3. La perte d'un fils

Signal (dont le tueur de mémoire du noyau), épuisement des piles, exception sortie du codage, sortie anormale : le pilote voit
la fin du tube, lit la cause (`wait`), et

1. écrit sur la sortie d'erreur une ligne nommant le fils, le document (identifiant et numéro de ligne), la tentative et la
   cause observée ;
2. à la première perte, relance le document **une fois** dans un fils neuf ;
3. à la seconde, écrit à la place du document une ligne `erreur_interne` conforme au protocole (avec `declarations` s'il a un
   titre), qui nomme les deux causes ; le lot continue et le code de sortie vaut 1.

**Une perte suivie d'une relance réussie ne laisse dans `S.jsonl` que la ligne normale du document** (une ligne par document,
identique à la série) : la perte n'est dite que sur la sortie d'erreur et dans le compte du pilote.

Un fils vérifie d'abord que les alarmes sonnent : le délai par document de la commande en dépend, et le fil d'alarmes de
`library(time)` n'est pas copié par `fork`. Si le pilote en avait lancé un avant de créer ses fils, tout le lot échoue
(`alarmes_inoperantes`) au lieu de coder sans délai.

## 4. Identité et mesures

Contrôles faits le 23/12 (machine à 4 processeurs, 16 Go, SWI-Prolog 11.0.3 ; base et K du lot 3c, construits avant la PR #94 et
acceptés par `OEDIPAMAAS_INDEX_PERIME=accepter` : la série et le parallèle lisent le même état ; `--delai-ms 600000`).

**Identité** (règle de `docs/REPRODUCTIBILITE_LECTURE.md`, § 5) : sur `entree_60` (lot 3b) et pour N = 1, 2, 3, 60 documents
complets des deux côtés, 60 lignes identiques à la série hors `couts_ms` (clés et ordre compris), manifestes identiques hors
durées et empreinte de la sortie. De même sur les 58 documents restants quand on retire les deux plus longs.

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
- Un fils **bloqué** sans mourir n'est pas détecté par le pilote : seule la garde de la commande (2 × délai + 5 s) le borne.
- Si le pilote est tué, chaque fils finit son document puis s'arrête (fin du tube) ; restent `S.jsonl.partiel` et le dossier
  des parties.
- Le dossier des parties est à côté de la sortie : tant qu'un document lent retient l'ordre, les lignes suivantes y
  attendent (au plus la taille de la sortie).
- Comme la commande, le pilote garde en mémoire toute l'entrée et les analyses UDPipe du lot.
- Le débit est borné par le document le plus long : un document n'est pas découpé.
- Le pilote s'appuie sur des prédicats internes de `oedipamaas.pl` ; les tests (`tests/plunit/test_lot_parallele.pl`) le
  gardent.
