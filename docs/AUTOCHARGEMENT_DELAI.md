# Aucun autochargement sous le délai d'un document, et la garde par document

## La cause

SWI-Prolog autocharge une bibliothèque au premier appel d'un prédicat non importé (`maplist`, `pairs_keys`, une lambda
interprétée de `library(yall)`…). `call_with_time_limit/3`, qui porte le délai et la garde d'un document, peut interrompre
cet autochargement. Le prédicat reste alors inconnu jusqu'à la fin du processus : les documents suivants passent en
`erreur_interne`, ou le lot entier est perdu (observé en CI ; course étroite, reproduite par injection).

Second défaut, indépendant : une exception levée hors du calcul du document (recompte des marqueurs, trace, déclaration,
usages, ligne, validation) remontait par `parcourir/7` et faisait perdre tout le lot (code 2, seul `SORTIE.partiel` restait).

## La solution

### Résolution avant le premier document (`socle/autochargement.pl`)

`preparer/5` appelle `resoudre_autochargements/0` après le chargement du chemin et avant le premier document, pour un lot
comme pour `--texte`, sur les deux raisonneurs. Aucun but n'est appelé. Pour chaque clause d'un prédicat défini localement
dans un fichier du dépôt :

- le corps est parcouru comme un but, les méta-arguments (`meta_predicate`, `^`, `//`) comme des buts ;
- toute lambda, où qu'elle soit, voit son corps parcouru, et son opérateur (`>>`, `/`, arités 2 à 9) résolu ;
- chaque but est résolu par `predicate_property(M:But, defined)`, qui autocharge comme le ferait le premier appel.

Les modules de données de la base ne sont pas parcourus. Ce n'est pas fait au chargement du module : charger des
bibliothèques à ce moment pourrait changer la compilation des fichiers chargés ensuite (l'expansion de yall est globale).
Aucun import n'est ajouté fichier par fichier.

Toute interrogation du parcours qui peut autocharger (`defined` comme `meta_predicate`) est sous la même garde : une
bibliothèque qui ne se charge pas donne un avertissement qui nomme le prédicat, et le parcours continue.

### Les imports paresseux des modules chargés (point fixe)

Une bibliothèque déclare des imports (`:- autoload`) que SWI-Prolog ne fait qu'au premier appel, donc peut-être sous délai
(`aggregate:mkconj/3`, `yall:must_be/2`…), et le parcours ne lit que le dépôt. Après lui, chaque import déclaré par un module
chargé, bibliothèques comprises, et non encore fait est résolu comme son premier appel : la liste de `:- autoload/2`, et pour
`:- autoload/1` tous les exports du fichier. Un tour peut charger des modules qui en déclarent d'autres : on recommence
jusqu'à ne plus rien avoir de nouveau, en 20 tours au plus. Ce qui reste en attente (borne atteinte, import en échec) est
nommé par un avertissement.

Le point fixe lit deux formes de déclaration : la liste (`import([Nom/Arité, …])`) et `all`. Toute autre forme (une autre
version de SWI-Prolog) donne un avertissement qui la nomme, une fois par forme, après le point fixe : ce qu'elle déclare
n'est pas résolu d'avance.

Constaté sur la base de CI (27/12, SWI-Prolog 11.0.3) : 121 imports en attente après le parcours du dépôt, 0 après le point
fixe et 0 à la fin de la commande ; 848 imports traités en 6 tours. Le prix : **103 modules de plus** dans le processus
(76 puis 179), dont des bibliothèques que le moteur n'appelle pas (serveur et client HTTP, `pldoc`, et, par les
`:- autoload/1` de `prolog_pack`, celles des paquets : `git`, `ssl`, outils de construction) et leurs parties en C. Sans la
forme `:- autoload/1`, le même point fixe en charge 62 de plus et dure environ 400 ms au lieu de 600 (une passe de chaque).

### La garde par document (`ligne_gardee/5`, `socle/oedipamaas.pl`)

La série (`parcourir/7`, `--texte`) et les fils du lot parallèle (`socle/lot_parallele.pl`) passent par la même garde. La
ligne établie sans exception est rendue telle quelle. Une exception hors du calcul, ou un échec, donne pour ce document une
ligne `erreur_interne` (message commençant par « exception hors du calcul du document : », ou « la ligne du document n'a pas
pu être établie (échec sans exception) »), écrite aussi sur la sortie d'erreur ; le lot continue, le code de sortie est 1 et
le manifeste la compte. `unwind(_)` et `'$aborted'` sont relevés tels quels. Jamais une abstention silencieuse.

- **La ligne suit la convention des autres `erreur_interne`** : sur le chemin du noyau, `versions.langues` est rempli pour
  le document, et `declarations` est présent s'il a un titre. La déclaration est établie sous sa propre garde : si elle ne
  peut pas l'être, elle est absente et le message le dit. La baseline n'a ni l'un ni l'autre.
- **Série et parallèle.** Pour une même faute hors du calcul, la ligne du document est la même à l'octet. En parallèle, une
  telle exception donne directement cette ligne : le fils n'est pas perdu et le document n'est pas relancé. La ligne d'un
  document abandonné (deux fils perdus) est établie par le pilote sous la même garde, avec la même convention : une
  exception là donne la ligne de la garde (les causes de la perte restent alors sur la sortie d'erreur et dans
  `SORTIE.pertes.json`), jamais la perte du lot.
- **Le message est reproductible à l'octet** : les variables du terme d'exception sont numérotées (`A`, `B`…), aucune n'est
  nommée par son adresse. Cela ne vaut que pour la garde. Le message d'une exception **du calcul** (`erreur_du_calcul`,
  motif antérieur, non modifié) peut encore porter une adresse de variable. Restent aussi variables, dans les deux cas : les
  références opaques (flux, clauses) et les détails que SWI-Prolog met dans une exception d'épuisement des ressources.
- **Une limite extérieure à la commande** (par exemple le `timeout` de plunit autour d'une commande lancée dans son
  processus) lève `time_limit_exceeded`, que la garde rattrape aussi : le lot continue au lieu de s'arrêter. C'est accepté.

## Le témoin

Un appel à un prédicat non défini fait pendant qu'un délai de document est actif est compté
(`autochargements_sous_delai/1`) et signalé par un avertissement sur la sortie d'erreur.

SWI-Prolog appelle le même crochet, `user:exception(undefined_predicate, …)`, pour une **interrogation**
`predicate_property/2` sur un prédicat non défini. Le crochet l'écarte (l'appelant du gestionnaire est le module
`'$syspreds'`), pour trois raisons constatées avec SWI-Prolog 11.0.3 :

- une interrogation n'est pas un appel ; les gardes du noyau (`predicate_property(K:retenu(_,_,_), defined)`,
  `lexique_partiel/1`) donnaient 466 avertissements sur un lot de 40 documents qui n'autochargeait rien ;
- ce volume bloquait la commande sous `tests/plunit/test_d0_titre.pl`, qui lit toute la sortie standard avant la sortie
  d'erreur (tampon du tube plein) ;
- `print_message/2` interroge `predicate_property/2` sur le prédicat en cours d'autochargement : en comptant les
  interrogations, l'avertissement rappelait le crochet sans fin, dans le cas même qu'il doit signaler.

Conséquence : une interrogation qui autocharge un prédicat sous délai n'est pas comptée.

Le compteur interne ne voit que les appels sous délai. Le critère d'acceptation est plus large et se mesure de l'extérieur,
sur les autochargements réels : **aucun après la résolution**, pendant tout le lot, délai actif ou non. Mesuré le 27/12
(base de CI, `descriptions_ci`, entrée avec fautes, lot `docs_delai`) : 0, en série (noyau et baseline) et en parallèle
(noyau).

## Ce qui est écarté, et pourquoi

- `sig_atomic/1` autour de l'autochargement : vérifié sur SWI-Prolog 11.0.3, l'alarme de `call_with_time_limit/3` arrivée
  pendant `sig_atomic` est **perdue** (le délai n'agit plus).
- `prolog_walk_code/1` seul : ne descend pas dans les lambdas fermetures (`sujets:'>>'/3` non résolu).
- Importer fichier par fichier : il faut le refaire à chaque fichier, et rien ne garantit la complétude.

## Limites

- **Restent hors d'atteinte les appels qu'aucune déclaration n'annonce** : une bibliothèque qui appelle un prédicat
  autochargeable sans le déclarer, un import déclaré par un module chargé après la résolution.
- Ne sont pas vus : les buts construits à l'exécution, les corps ajoutés par `assertz`, les arguments d'un prédicat d'ordre
  supérieur du dépôt sans `meta_predicate`, un module du dépôt chargé après la résolution (aucun sur les lots essayés).
- Un prédicat multifichier est retenu ou non d'après le fichier que SWI-Prolog donne au prédicat.
- Le témoin ne compte que les **appels** (pas les interrogations `predicate_property/2`, voir plus haut), et seulement
  sous `delai_actif` : ni la baseline historique (qui ne le pose pas), ni la traduction et les
  preuves avant interruption (sous la garde, drapeau baissé).
- Le point fixe s'appuie sur des prédicats internes de SWI-Prolog (`'$autoload':current_autoload/3`,
  `'$autoload':library_info/5`, `'$get_predicate_attribute'/3`) ; vérifié avec la version 11.0.3 seulement. S'ils manquaient,
  la commande échouerait avec une erreur, sans repli.
- Une déclaration d'autochargement d'une forme inconnue est signalée, pas résolue. Si `'$autoload'/3` changeait d'arité,
  aucune déclaration ne serait lue et aucun avertissement ne serait écrit.
- Une erreur d'écriture du fichier de sortie, ou une nouvelle exception en établissant la ligne d'erreur
  (`ligne_en_erreur/7`, `valider_ligne/4`), arrête toujours le lot en série. En parallèle, levée dans un fils, c'est une perte
  du fils (`docs/LOT_PARALLELE.md`, § 3) ; levée dans le pilote, elle arrête le lot.

## Coût mesuré (27/12, SWI-Prolog 11.0.3, 4 cœurs)

La résolution entière (parcours du dépôt, puis point fixe), une fois par processus :

| Mesure | Durée de la résolution | Inférences |
|---|---|---|
| La commande sur la base de CI, `descriptions_ci`, 7 passes | 0,67 à 0,93 s (médiane 0,76), dont point fixe 0,61 à 0,82 s (médiane 0,65) | 5,33 millions, dont point fixe 4,06 |
| La résolution seule, avec les données de la base intégrale chargées (3 623 361 clauses), 3 passes | 0,66 à 0,68 s | 5,34 millions |

Une autre série de 7 passes sur la base de CI, le même jour, a donné 0,68 à 1,17 s (médiane 0,74).

Mesures précédentes, avant le point fixe (parcours du dépôt seul) : 72 à 132 ms (médiane 99) et 1,41 million d'inférences
sur la base de CI ; 71 à 74 ms avec les données de la base intégrale.

La base intégrale présente sur la machine n'a ni `ressources.qlf` ni `requetes_index.pl` : la commande n'a pas pu y être
lancée ; la seconde ligne charge ses modules de données et les index présents, puis mesure la résolution seule.

## Effet sur les sorties

Hors délai, les conclusions et les lignes sont identiques ; seule change l'empreinte `versions.regles` (avec sa copie dans
`historique.versions.regles` sur la baseline). L'empreinte du code change : une base existante est refusée
(`index_perime`) et sa chaîne doit être reconstruite.
