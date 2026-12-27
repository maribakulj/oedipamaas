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

### La garde par document (`ligne_gardee/5`, `socle/oedipamaas.pl`)

La ligne établie sans exception est rendue telle quelle. Une exception hors du calcul, ou un échec, donne pour ce document
une ligne `erreur_interne` (message commençant par « exception hors du calcul du document : », ou « la ligne du document n'a
pas pu être établie (échec sans exception) »), écrite aussi sur la sortie d'erreur ; le lot continue, le code de sortie est 1
et le manifeste la compte. `unwind(_)` et `'$aborted'` sont relevés tels quels. Jamais une abstention silencieuse.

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

## Ce qui est écarté, et pourquoi

- `sig_atomic/1` autour de l'autochargement : vérifié sur SWI-Prolog 11.0.3, l'alarme de `call_with_time_limit/3` arrivée
  pendant `sig_atomic` est **perdue** (le délai n'agit plus).
- `prolog_walk_code/1` seul : ne descend pas dans les lambdas fermetures (`sujets:'>>'/3` non résolu).
- Importer fichier par fichier : il faut le refaire à chaque fichier, et rien ne garantit la complétude.

## Limites

- **Les imports paresseux des bibliothèques ne sont pas faits.** Une bibliothèque déclare des imports (`:- autoload`) que
  SWI-Prolog ne fait qu'au premier appel, et le parcours ne lit que le dépôt. Après la résolution (base de CI), 121 restent
  en attente dans les modules chargés, par exemple `aggregate:mkconj/3` ou `yall:type_error/2`. Aucun n'a été atteint sous
  délai sur les lots essayés. Les faire tous, jusqu'au point fixe, a été essayé hors dépôt (455 imports, 7 tours, 0,4 à
  0,8 s, sorties inchangées sur `descriptions_ci`) et n'est pas retenu ici : à décider.
- Ne sont pas vus : les buts construits à l'exécution, les corps ajoutés par `assertz`, les arguments d'un prédicat d'ordre
  supérieur du dépôt sans `meta_predicate`, un module du dépôt chargé après la résolution (aucun sur les lots essayés).
- Un prédicat multifichier est retenu ou non d'après le fichier que SWI-Prolog donne au prédicat.
- Le témoin ne compte que sous `delai_actif` : ni la baseline historique (qui ne le pose pas), ni la traduction et les
  preuves avant interruption (sous la garde, drapeau baissé).
- La ligne écrite par la garde par document n'a ni `declarations` (titre), ni `versions.langues`. Une erreur d'écriture du
  fichier de sortie, ou une nouvelle exception en établissant la ligne d'erreur, arrête toujours le lot.

## Coût mesuré (27/12, SWI-Prolog 11.0.3, 4 cœurs)

| Mesure | Durée de la résolution | Inférences |
|---|---|---|
| La commande sur la base de CI, `descriptions_ci`, 7 passes | 72 à 132 ms (médiane 99) | 1,41 million |
| La résolution seule, avec les données de la base intégrale chargées (3 623 342 clauses), 3 passes | 71 à 74 ms | 1,42 million |

La base intégrale présente sur la machine n'a ni `ressources.qlf` ni `requetes_index.pl` : la commande n'a pas pu y être
lancée ; la seconde ligne charge ses modules de données et les index présents, puis mesure la résolution seule.

## Effet sur les sorties

Hors délai, les conclusions et les lignes sont identiques ; seule change l'empreinte `versions.regles` (avec sa copie dans
`historique.versions.regles` sur la baseline). L'empreinte du code change : une base existante est refusée
(`index_perime`) et sa chaîne doit être reconstruite.
