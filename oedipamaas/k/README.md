# K, la base de connaissances fédérée : la première implémentation verticale

Spécification : `docs/SPECIFICATION_K.md` (version 0.2, §§ 6 et 7). Langage : Prolog (SWI-Prolog 11), aucune dépendance nouvelle
(`bzcat`, `unzip`, `cat` et `sort` du système sont les seuls sous-processus).

## La commande

    swipl oedipamaas/k/construire.pl --config oedipamaas/k/configs/verticale.pl --sortie /home/user/donnees/k/verticale \
          [--diffusion interne|publique] [--initialiser-historique]

Sortie : `k.pl` (les faits), `manifeste.pl`, `violations.pl` (des `violation(Regle, Nature, Objet, Detail)`, `Nature` valant
`primaire`, `derivee(Regle0, Objet0)` ou `signalement`), `rapport.txt`, et `intermediaires/` (les fichiers triés des jointures,
avec leur empreinte dans le manifeste). Tous sont des termes Prolog écrits avec quotation, sauf le rapport. L'historique des jugements n'est PAS dans la sortie : voir
« L'historique des jugements » plus bas.

Codes de sortie (§ 6.3) :

| code | sens |
|---|---|
| 0 | aucune violation primaire ni dérivée. Les **signalements** de données (INV-N1, N2, N3 et ID3 : « Lion » et « lion », une forme suspecte, un doublon de la ressource) sont toujours rapportés et comptés, au rapport et au manifeste, mais ne donnent pas le code 1 |
| 1 | des violations primaires ou dérivées (INV-E1 comprise), rapportées. Le K est écrit pour le diagnostic, avec le compte de ses violations au manifeste ; **il n'est pas chargeable** |
| 2 | une entrée illisible ou mal formée : erreur de lecture, de syntaxe, d'encodage, configuration mal typée, k.pl précédent illisible (mis de côté en `.refuse`) |
| 3 | une erreur interne, ou une construction concurrente déjà en cours dans le dossier de sortie (un verrou `.verrou`, avec le numéro du processus) |

En `--diffusion publique`, une ressource dont la licence ne permet pas de diffuser ce qui en dérive est une violation INV-L1 :
rien n'est écrit sous le nom final (les sorties du diagnostic ont le suffixe `.rejete`).

## Un module par opération

| module | opération |
|---|---|
| `flux.pl` | lecture par flux durcie : empreinte sur les octets lus, passages comparés, messages rattachés au fichier, code de sortie des sous-processus, LF et CRLF |
| `importer_wordnet.pl`, `importer_wolf.pl`, `importer_dbnary.pl`, `importer_aat.pl`, `jointure.pl` | K1 importer (lecteurs par ressource, jointures par tri et fusion) |
| `transformer.pl`, `cles.pl` | K2 : clés (§ 4), alignements par pivot (proposés), votes (recalculables) |
| `qualifier.pl` | jugements en ajout seul, recevabilité (INV-Q1), statut effectif, état contesté, adjudication (§ 3) |
| `valider.pl` | K3 : les invariants du § 6.4, violations primaires, dérivées et signalements (§ 6.2) ; base indexée |
| `compiler.pl` | K4 : le module de faits, la règle de passage (avec son domaine), l'inventaire de sens des (langue, clé), le fondement de chaque fait, l'exhaustivité, l'écriture atomique |
| `lire_k.pl`, `format_k.pl` | la lecture sûre (liste de foncteurs et d'arités, sans `consult`, sans opérateur, `end_of_file.` refusé) |
| `connaissances_k.pl`, `cle_noyau.pl` | l'interface du noyau 0.4 (`docs/NOYAU_0_4.md`, § 1) sur la sortie compilée ; la clé historique des noms propres |
| `adaptateur_historique.pl` | la même interface sur WordNet et WOLF (le K historique figé), avec les options de comparaison `exhaustivite(convention_d30)` et `wolf(convention_d30)` |
| `construire.pl`, `commun_k.pl` | la commande, le verrou, le manifeste et le rapport ; les définitions communes |
| `historique.pl` | l'historique des jugements hors de la sortie : chaîne d'empreintes, ajout seul (INV-J1) |

## L'interface 0.4, et les deux modes (NOYAU_0_4.md, § 1 ; § 7.1 et § 7.2)

L'interface de K (`connaissances_k`, `adaptateur_historique`) : `sens(L, Cat, Mot, N)`, `retenu(L, Cat, Mot)` (`connaissances_k` seulement), `concept(N)`, `sous(A, B)` (= `inclus`, jamais une lexicalisation),
`inclus(A, B)`, `exhaustif(sens(L, Cat, Mot))`, `fondement(Fait, F)`, `perimetre(P)`, `version(V)` ; `cle_de_nom(Nom, Cle)` (la recherche de candidats seulement) et, en
tranche 2 (NOYAU_0_4.md, § 1 et § 6), `designe(L, Cle, I)` (dans L, Cle est un nom de l'individu I), `alias(I1, I2)` (deux identifiants d'un même individu, clos par le noyau),
`distincts(I1, I2, Src)` et `exhaustif(designe(L, Cle))`, chacun avec son `fondement/2` : ils remplacent `alias/2` et `distincts_documentes/3` sur des clés. `sens/4` ne rend jamais le mot lui-même ; un sens ouvert est `ouvert(Id)`.
`retenu(L, Cat, Mot)` (NOYAU_0_4.md, points 9 et 10 des corrections) : dans la langue L, des sens de Mot existent dans les ressources mais ne sont pas visibles dans le mode ;
K calcule lui-même la clé, comme pour `sens/4`. Elle est définie, pour chaque (langue, catégorie, clé) retenu, par `mot_retenu_k/5` (mode `attestees_seules`) ; elle est vide en
mode `complet`, et l'adaptateur historique ne la définit pas (le noyau lit un K qui ne définit pas `retenu/3` comme un K sans mot retenu). Le noyau ne tient jamais
le repli D20 d'un mot retenu pour un inventaire exhaustif, et un mot retenu qui garde des sens attestés passe par les règles ordinaires (sans `exhaustif`, R1 ajoute
`sens_inventorie`, et une négation n'est jamais certaine).
`lexique_partiel(L)` (NOYAU_0_4.md, point 13) : dans la langue L, un mot sans `sens/4` peut avoir des sens dans des ressources hors du périmètre de K. Un K compilé dont le périmètre
n'est pas l'intégralité de ses ressources la déclare pour chaque langue que le noyau traite (`protocole:langues/1`, aujourd'hui fr et en), qu'elle ait ou non des faits dans K
(compilée en `lexique_partiel_k(L)`, lue par `connaissances_k`) ; l'adaptateur historique ne la
définit pas, et un K qui ne la définit pas vaut vide. Le noyau traite alors le repli D20 d'un mot sans `sens/4` comme celui d'un mot retenu : en R1 il ajoute `sens_inventorie`, et
une négation qui le touche est au plus possible par lecture. **La configuration le dit** : `config(perimetre_restreint, true|false)` est obligatoire (une configuration qui ne le dit
pas est refusée, code 2 ; aucune valeur par défaut), déclarée `true` par les configurations verticales (extraits de WordNet, de WOLF, de DBnary et de l'AAT). Le compilateur la recopie
dans `perimetre_restreint_k(B)` (terme de `k.pl`, relu par le chargeur, qui recalcule `lexique_partiel_k/1` avec le reste de la vue). Invariant INV-K6 (`valider.pl`, et au chargement sur
l'interface) : `lexique_partiel_k(L)` n'est déclaré que pour une langue que le noyau traite, et, avec `perimetre_restreint_k`, pour chacune d'elles si le périmètre est restreint
(même sans fait dans cette langue : sinon le repli D20 de tous ses mots resterait exhaustif), pour aucune sinon.
`F` est `attestee(Prov)`, `postulat(Id, Prov)` ou `hypothese(Nature, Prov, conditions(Langue, Perimetre))` ; `Prov` est un terme clos `prov_k(Items, Jugements)`.

Le mode se lit dans le K nommé (`k_nomme/6`, dernier argument) :
- `attestees_seules` : seuls les faits certains ; **inventaire par langue** (E1) : un (langue, catégorie, clé) dont un sens est non attesté, contesté ou
  ouvert est un **mot retenu**, compilé `mot_retenu_k(Langue, Cat, Cle, Att, Non)` : il **garde ses sens attestés et ceux que fonde un postulat**
  (`Att`), perd ses sens non attestés, contestés ou ouverts (`Non`) et tout `exhaustif` (point 10) ; `fondement/2` ne rend jamais d'hypothèse ; aucun `ouvert_k` ;
- `complet` : toutes les relations non rejetées avec leur fondement ; un sens ouvert est le nœud `ouvert(Id)` (`ouvert_k/6`), sans aucun pas, qui compte
  dans l'inventaire ; le rejet n'est compilé que comme trace (`sans_appui_k/6`).

L'exhaustivité (`exhaustif_k/4`) ne vient que d'une relation `exhaustivite` jugée (`config(relation_exhaustivite, rx(Etiquette, L, Cat, Cle, Sens))`),
d'un postulat de même forme, ou d'une règle d'exhaustivité attestée (`regle_exhaustivite/7`, par ressource et par langue) ; aucune n'est attestée dans les
configurations livrées. Invariants (valider.pl, et au chargement) : INV-X1, INV-X2, INV-K1, INV-K2, INV-K3, INV-K4 (un mot retenu n'a aucun exhaustif, et ses sens visibles sont tous certains).

Configurations livrées : `configs/verticale_04_attestees.pl` et `configs/verticale_04_complet.pl` (mêmes ressources, mêmes jugements et même historique que
`verticale.pl`). Sorties : `/home/user/donnees/k/verticale_04_attestees` et `/home/user/donnees/k/verticale_04_complet`.

Ce qui suit est le mode `attestees_seules`, dont les règles 2 et 5 sont remplacées par l'inventaire par langue.

## Le mode `attestees_seules` (§ 7.1)

L'interface K du noyau ne sait pas porter une hypothèse de connaissance (`connaissance_non_attestee`,
`connaissance_contestee`). En attendant son extension (`K:fondement/2`, NOYAU 0.4) et la décision de la propriétaire, K est compilé
dans un mode qui **ne rend jamais une conclusion plus forte que le § 3.4 ne le permet**. Rendre les relations non attestées
invisibles ne suffit pas : un mot qui a un sens attesté et d'autres sens proposés deviendrait monosémique pour le noyau. Les règles :

1. **Seules les relations attestées et non contestées sont des appuis, sur des jugements recevables** (INV-Q1 : source nommée,
   méthode autre que `aucune`). Un jugement non recevable ne fonde aucun statut ; il est écarté par le qualifier, refusé par le
   compilateur (INV-C3) et par le chargeur.
2. **Un mot dont tout l'inventaire de sens n'est pas attesté est un mot retenu, qui ne garde que ses sens certains** (NOYAU_0_4.md, point 10 ; avant lui, le mot
   perdait tous ses sens, y compris l'attesté, ce qui jetait une connaissance attestée). L'inventaire d'une clé de recherche est
   l'ensemble de ses lexicalisations, toutes ressources et toutes langues confondues, hormis les rejetées, **calculé sur les
   ressources lues en entier, pas sur l'extrait**. Il comprend aussi :
   - ses **sens hors de l'extrait** (`sens_ouvert_k/6` : une ligne de WOLF, un synset de WordNet, un concept de l'AAT hors du
     sous-arbre qui porte la clé, par exemple « félin » en `00901476-n` dans WOLF) ;
   - toute **entrée de même clé sans lexicalisation vers un concept de K**, qui compte pour un sens ouvert, non attesté (une
     entrée DBnary comme `Lion__nom__1` ou `Licorne__nompr__1`) ;
   - **chaque sens d'une entrée DBnary, compté pour lui-même** : `licorne__nom__1` a quatre sens, et seuls ceux que couvre une
     lexicalisation non rejetée (par les traductions de l'entrée) sont alignés ;
   - les clés de l'AAT qui sont des mots français (« sphinx », « triton »).

   Les passages sur les ressources entières se font par flux, avec pour seul index la liste triée des clés de l'extrait.
   Si un seul sens est proposé, contesté ou ouvert, la (langue, clé) est compilée en
   `mot_retenu_k(Langue, Cat, Cle, SensAttestes, SensNonAttestes)` (lisible par `connaissances_k:mot_retenu/5` et `qualification/6`),
   comptée au rapport. `K:sens/4` ne rend que ses sens certains (`SensAttestes`, attestés ou fondés par un postulat) ; elle n'a aucun `exhaustif/1`. Un mot retenu
   sans aucun sens certain n'a donc aucun sens visible : le noyau prend le repli D20 non exhaustif du point 9. Un mot retenu qui garde des sens attestés ne fonde
   rien de certain par l'inventaire : sans `exhaustif`, R1 ajoute `sens_inventorie` et une négation qui le touche n'est pas certaine. C'est plus faible que le § 3.4,
   où le mot fonderait une hypothèse. (En 0.4, `sens/4` ne rend jamais le mot lui-même : le repli est fait par le noyau.)
   Dans la sortie de la verticale, aucun mot FRANÇAIS n'est monosémique dans ces ressources : les clés visibles du noyau
   sont toutes anglaises (des lemmes de WordNet et des libellés de l'AAT dont aucune ressource lue en entier ne connaît un autre
   sens, par exemple « artiodactyl »), et aucune clé française de l'extrait n'est tout attestée (« lion », « félin », « licorne », « agneau »,
   « dragon », « aigle », « serpent » sont retenues). Depuis le point 10, quatre de ces mots français retenus gardent un ou deux sens attestés
   (« licorne », « félin », « dragon », « agneau » ; 404 mots français retenus au total, dont 400 sans aucun sens attesté) ; les autres n'ont aucun sens
   visible. C'est un résultat, non une lacune (voir `rapport.txt`). Reste la limite
   déclarée : un sens qu'aucune ressource lue ne connaît n'entre pas dans l'inventaire.
3. **Les postulats complets du K nommé restent visibles** (INV-P1 : énoncé, justification, version, cas, au moins un contre-exemple,
   cité par le K nommé). Un postulat incomplet est une violation primaire et n'est pas compilé. C'est l'exception à « seul
   l'attesté » ; le § 3.4 rend les postulats visibles dans le K complet aussi. **Sauf un postulat qui porte sur une clé retenue :**
   il est retenu avec elle (`postulat_retenu_k(Postulat, Cles)`, aucune inclusion visible), sinon la conclusion portée par l'atome
   du mot deviendrait certaine pendant que ses sens sont masqués.
4. **Les individus, leurs alias et leurs distinctions portent sur des identifiants (tranche 2, NOYAU_0_4.md, § 6).** `designe_k(Langue, Cle, Individu, Source)` est tiré de
   `individu(Id, Source, Noms)` pour chaque nom et chaque langue traitée (`protocole:langues/1`), de fondement `attestee` citant l'individu ; `alias_k` et `distincts_k` portent sur
   les identifiants, chacun avec son fondement, **sans plus de filtre par clé ambiguë** : `cle_ambigue_k(Cle, Individus, Causes)` (`individus_de_k`, `lemme(Ressource)`) n'est
   plus qu'un rapport. `exhaustif(designe(L, Cle))` (`exhaustif_designe_k/3`) n'est compilé que d'une source déclarée : une relation d'espèce `exhaustivite_designation` `[L, Cle, ListeDesIndividus]`
   (`config(relation_exhaustivite_designation, rd(Etiquette, L, Cle, Individus))`, jugée comme toute relation) ou un postulat du K nommé ; jamais l'importation d'une ressource ni le seul
   fait qu'un individu est nommé. INV-X2 : la liste égale Dom(L, Cle) compilé ; INV-X1 : un exhaustif attesté n'a que des individus attestés ; INV-K4 étendu : en `attestees_seules`, une
   clé dont un `designe` est retiré n'a aucun `exhaustif(designe)` visible. Aucune source n'est déclarée à ce jour (le choix d'une source en production revient à la propriétaire, P-1) : rien n'est
   émis sur les K actuels, et un K compilé laisse la désignation supposée.
   INV-K5 : aucun alias certain entre deux individus certainement distincts.
   **Les relations d'individus suivent le mode (Q-A1 (a), 19/12).** En `attestees_seules`, seuls les alias et distinctions attestés et non contestés sont émis. En `complet`, les alias,
   distinctions (`alias_k`, `distincts_k`, `distinction_individus_k`) proposés ou contestés le sont aussi, de fondement `hypothese(connaissance_non_attestee | connaissance_contestee, prov_k(...),
   conditions(toutes, Perimetre))`, groupé par fait ; une relation rejetée n'est jamais compilée. Un alias non certain entre deux individus certainement distincts est admis (le conflit reste dans K,
   neutralisé par le noyau ; INV-K5 ne porte que sur les alias certains). Compteurs du manifeste : `compiler_alias` et `compiler_distincts` (tous les faits émis), `compiler_alias_non_certains` et
   `compiler_distincts_non_certains` (ceux de fondement `hypothese` ; 0 en `attestees_seules`), `compiler_relations_d_individus_non_attestees` (relations non attestées rencontrées, émises ou non).
   **Limite (G-3) :** le format `individu(Id, Source, Noms)` n'a pas de statut par nom ; aucune désignation proposée ou contestée n'est constructible, et les `designe_k` restent tous attestés. Une
   désignation non attestée demandera une extension du format de configuration, à décider avant la campagne B si elle en a besoin.
5. **La langue d'une lexicalisation est gardée** (`lexicalisation_k/7`), et l'inventaire est **par langue** (E1, NOYAU_0_4.md) : l'union des langues de 0.3 est
   abandonnée. Le rapport compte, par langue, les retenus et les (langue, clé) que E1 libère.
6. **Le manifeste et `K:version/1` portent le mode et l'usage.** Le mode est lu dans le manifeste, et un mode inconnu est refusé.
   L'usage vaut `usage(tests)` quand un jugement vient d'un relecteur d'essai (`fixture_*`) : un tel K ne sert qu'aux tests.

**Ce qui reste à la propriétaire :** garder ce mode ou déclarer un renforcement ; étendre l'interface du noyau pour qu'elle porte les
hypothèses de connaissance ; porter les alias sur des identifiants d'individus plutôt que sur des clés.

## Ce que le chargeur (`connaissances_k:charger/1`) refuse

Une sortie dont les empreintes (`k.pl`, `violations.pl`) ne sont pas celles du manifeste, ou dont le manifeste n'est pas celui de
sa propre empreinte ; un K qui a une violation primaire ou dérivée (d'après `violations.pl` et d'après le compte du manifeste, qui
doivent s'accorder) ; un appui qui ne cite pas une relation attestée et non contestée sur des jugements recevables, ou un postulat
complet du K nommé (INV-C3 revérifié : l'empreinte n'est pas une authentification) ; un mode ou un usage inconnu ; **une vue compilée
qui diffère de celle que le code du compilateur recalcule** : le chargeur rappelle `qualifier:calculer_qualifications/4` puis
`compiler:compiler/3` sur les termes de `k.pl` (les clés depuis les formes d'origine, les inventaires et les mots retenus, les appuis
visibles, les postulats retenus, les alias et distinctions) et compare ; un fait ajouté, retiré ou changé (un mot retenu rendu
visible, une clé forgée, un alias sur une clé ambiguë) est refusé (INV-C3, code `k_lecture`). Une empreinte recalculée à la main ne
change rien.

## La règle de passage de l'hyperonymie vers l'inclusion

« L'hyperonymie nominale de WordNet 3.0, hors instances, vaut inclusion. » C'est une connaissance qualifiée, et le fait compilé
(`inclusion_k/5`) cite la règle. Son domaine est vérifié : la relation est de l'espèce `hyperonymie` (jamais `instance`, `@i` de WordNet),
les deux concepts sont nominaux et de la ressource pivot dans sa version déclarée. Une règle utilisable qui ne s'applique à aucune relation
est rapportée (compte et avertissement). Une hiérarchie documentaire (`broader` de l'AAT) n'y passe jamais.

**Le statut de la règle selon le mode** (décision de l'orchestrateur du 07/12, NOYAU_0_4 § 1.2 ; `regle_de_passage_utilisable/5` et
`conjonction_de_classes/3` de `compiler.pl`) :

- `attestees_seules` : rien ne change. La règle et la relation doivent être attestées (et non contestées, sur des jugements recevables) ;
  seules les inclusions certaines sont visibles.
- `complet` : l'inclusion est compilée quand la relation d'hyperonymie ET la règle ne sont pas rejetées. Son fondement (`fondement_k(inclus(A,B), F)`)
  est la **conjonction** des deux statuts : `attestee` si les deux sont attestées (et non contestées) ; `hypothese(connaissance_contestee, …)`
  si l'une est contestée ; `hypothese(connaissance_non_attestee, …)` sinon ; aucun fait si l'une est rejetée. La provenance (`prov_k(Items, Jugements)`)
  cite la relation (`rel(R)`) et, quand la règle est elle-même non attestée ou contestée, la règle (`regle(Id)`) et ses jugements ; une règle attestée
  n'est pas répétée dans la provenance (le fait compilé la cite déjà), ce qui laisse les K dont la règle est attestée par un jugement identiques à l'octet.
  Si deux relations donnent le même `inclus(A,B)`, la règle des faits à plusieurs relations (§ 1.2) s'applique sur les classes ainsi conjointes
  (INV-K1 : un seul fondement). INV-K2 (`inclus ⇒ sous`) tient avec le même fondement ; le validateur (`regle_de_passage_admise/1`) accepte une règle
  proposée ou contestée, jamais rejetée, en mode `complet` seulement.
- Plusieurs relations pour un même pas (décision I2) : leur statut se calcule d'abord par la règle du § 1.2 (attestée et rejetée : contestée), puis se combine avec la
  règle (`soutiens_du_fondement/3`) : sous une règle proposée, attestée + rejetée donne `connaissance_contestee`, non `connaissance_non_attestee`.
- Le validateur relit seul la nature du fondement d'une inclusion (décision I5, `fondement_d_inclusion_incoherent/3`, INV-K1) d'après les qualifications de `k.pl` : un
  `attestee` pour une règle ou une relation non attestée, ou une nature hypothétique fausse, est une violation primaire (K forgés de la revue de sûreté, tests
  `k_inclusion_complet_validateur`).
- `K:version/1` nomme le K nommé du manifeste (`NOM ; noyau 0.4 ; specification 0.3 ; mode(…) ; perimetre(…) ; usage(…) ; empreinte(…)`), non plus « k_verticale » pour tout K
  (revue de sûreté du 07/12, C2) ; la signature de K (point 14) en dépend, donc elle change pour tout K compilé, comme `versions.k` et `qualification.k` de la sortie
  de la commande. L'adaptateur du K historique garde sa version.
- Une inclusion hypothétique n'est **jamais un pas certain** : le noyau ne lit que le fondement (`certain/2` de `satisfaction_reference.pl` et du
  vérificateur : `attestee/1` ou `postulat/2`), et seule la conjonction de deux attestations donne `attestee/1`. L'exhaustivité (INV-X1, § 1.3) ne dépend
  d'aucune inclusion (elle se compile de l'inventaire de sens), et la négation certaine (§ 3.3) ne suit que des pas `inclus` certains : elle n'est pas affaiblie.
  Sans jugement (K « Iconclass » : aucun jugement, règle `proposee`), toutes les inclusions de WordNet sont donc des hypothèses `connaissance_non_attestee`.

## Les jugements de la configuration

Les jugements de `configs/jugements_verticale.pl` sont des jugements d'essai : leurs sources (`fixture_a`, `fixture_b`,
`fixture_adjudicateur`) sont des relecteurs de test, pas des personnes ; le manifeste porte `usage(tests)`. Ils exercent
l'attestation, le rejet, la contestation, l'adjudication et la règle d'un autre périmètre. **Un jugement d'essai ne dit que ce qui est
vrai des ressources** : on ne rejette jamais un sens réel pour rendre un mot monosémique (§ 7.1). Les sens réels jugés de « lion » et
de « félin » (WordNet, WOLF, DBnary) sont attestés ; un rejet ne porte que sur une lexicalisation fausse, avec sa raison.
Attester les sens de l'extrait ne rend pas un mot visible : l'inventaire se calcule sur les ressources entières, et « lion »,
« félin » et « licorne » (quatre sens pour `licorne__nom__1`) restent retenus, parce que d'autres de leurs sens ne sont pas attestés.
Le fichier garde aussi, rétablis tels quels, sept jugements du 29/11 que l'on avait retirés, dont trois rejets de sens réels
(« lion » : la célébrité, en WOLF et en DBnary ; « dragon » : la personne) ; trois adjudications les citent et les corrigent.

## L'historique des jugements (INV-J1)

Un dossier de sortie se réécrit : il ne peut pas garder l'histoire. La configuration du K nommé déclare donc un fichier d'historique
HORS de la sortie, en ajout seul, avec une chaîne d'empreintes :

    config(historique_jugements, '/home/user/donnees/k/historique/k_verticale_0_1.jugements.pl').

Un terme par ajout : `ajout(Numero, EmpreintePrecedente, Jugements, Empreinte)` (`origine` pour le premier). Chaque construction relit
la chaîne (`historique.pl`) et la vérifie ; l'état que le manifeste précédent donne (`historique(Fichier, Etat, N)`) doit s'y trouver ;
chaque jugement de la chaîne doit figurer dans la configuration, tel quel (violation primaire INV-J1 sinon, le jugement disparu est
reporté dans `k.pl`) ; les jugements nouveaux s'ajoutent en bloc, par copie des octets puis renommage. **Un historique déclaré mais
absent est une violation INV-J1** : il n'est créé que par `--initialiser-historique`. Sans historique déclaré (configurations
d'essai), l'ancien comportement subsiste : `jugements.pl` dans la sortie et le `k.pl` précédent.

**Obligatoire, ancré, vérifié au chargement.**
- Toute configuration déclare son historique, ou déclare qu'elle n'en a pas : `historique(aucun, 'raison')` (configurations d'essai
  seulement ; le manifeste porte alors `historique_aucun(Raison)`). Sinon c'est une violation primaire INV-J1.
- La tête de la chaîne est **ancrée dans le dépôt** : `historique_ancre(N, Empreinte)` dans la configuration. Une chaîne qui n'a pas ce
  bloc à ce rang est une violation INV-J1, même si la sortie (et son manifeste) a été vidée : une troncature ou une réécriture se voit.
  Après un ajout, la construction rapporte la nouvelle tête (« ANCRE A METTRE A JOUR », et l'anomalie `historique_ancre_a_reporter`) ;
  elle se reporte dans la configuration par un commit. Un historique déclaré sans ancre n'est admis, en anomalie, qu'à son initialisation (chaîne vide) ; dès qu'elle a un bloc, c'est une violation INV-J1.
- Le chargeur relit la chaîne à l'état que nomme le manifeste (`historique/3`) et refuse (INV-J1) un jugement de `k.pl` qui n'y est pas,
  ou qui est différent : un jugement forgé, avec qualifications et vue recalculées, ne passe plus.

## La vérification par reconstruction

    swipl oedipamaas/k/construire.pl --verifier /home/user/donnees/k/verticale --config oedipamaas/k/configs/verticale.pl

Reconstruit depuis les ressources dans un dossier temporaire (l'historique n'est pas prolongé) et compare `k.pl` à l'octet (code 0 :
identique ; 1 : différent, avec la première ligne qui diffère). **Limite déclarée :** le chargeur ordinaire ne protège que les faits
dérivés (recalculés) et les jugements (chaîne d'historique). Les faits d'entrée (entrées, alignements, sens ouverts, pivot, familles,
individus) ne sont protégés que par la cohérence des empreintes, qui n'est pas une authentification : une altération recalculée
(un `sens_ouvert_k` retiré, par exemple) ne se détecte qu'avec `--verifier`.

## K à l'échelle des ressources entières : `configs/complet.pl`

    swipl --stack-limit=4g oedipamaas/k/construire.pl --config oedipamaas/k/configs/complet.pl --sortie /home/user/donnees/k/complet_essai

`complet.pl` (K `k_complet_0_1`, mode `attestees_seules`) lit WordNet 3.0 en entier (noms, verbes, adjectifs ; les adverbes ne sont
pas lus : la catégorie `r` du noyau est la relation), WOLF entier, DBnary français entier et l'AAT entier. Il n'a **aucun jugement**
(`jugements_complet.pl` est vide) et déclare un historique vide (`historique(aucun, Raison)`) : il n'a donc pas `usage(tests)`, et tout
y est au statut automatique de la règle du statut effectif (la règle de passage de l'hyperonymie est elle-même `proposee` : sans
jugement qui l'atteste, aucune `inclusion_k` n'est un appui, mais en mode `complet` chacune est une hypothèse, voir la section de la règle de passage). Il ne sert qu'à mesurer l'échelle et ce que le noyau y voit.

Quatre options de configuration, toutes avec une valeur par défaut qui est le comportement de la verticale (la verticale reconstruite
est identique à l'octet) :

| option | valeurs | défaut |
|---|---|---|
| `wordnet_extraction` | `graines` (les synsets de départ et leurs ancêtres), `tout` | `graines` |
| `wordnet_autres_fichiers` | `[f(v, Fichier), f(a, Fichier)]` : les verbes et les adjectifs (`data.verb`, `data.adj`) | aucun |
| `dbnary_entrees` | `cles` (les entrées dont la clé est une clé de l'extrait), `toutes` | `cles` |
| `aat_extraction` | `sous_arbre` (racines et profondeur), `tout` | `sous_arbre` |

La pile par défaut de SWI-Prolog (1 Go) ne suffit pas aux ressources entières : lancer avec `--stack-limit=3g` et `--reserver-pile` (la
pile globale est portée dès le début à 2 Go, la plus grande puissance de deux qui tient dans les deux tiers de la limite, et n'est plus
rendue : son doublement tardif, quand le tas est grand, demande l'ancienne et la nouvelle ensemble). `OEDIPAMAAS_K_SUIVI=1` écrit sur la
sortie d'erreur le temps, le pic de mémoire et la pile utile de chaque opération au fur et à mesure. La mesure de chaque opération
(temps, pic de mémoire) est dans `rapport.txt`.

**État de la construction (mesuré, rapport d'échelle de l'ingénieur Prolog) :** les quatre importations, le transformeur, le qualifieur,
le compilateur, le validateur et l'écriture de `k.pl` (1,3 Go, 5,9 millions de termes) et de `violations.pl` passent chacun sous 6,5 Go d'espace d'adressage
quand le processus ne porte que les données de l'étape (le manifeste et le rapport ne sont pas mesurés à cette échelle) ; la construction entière dans UN processus dépasse cette borne (le tas laissé par
les importations : atomes, fragmentation). Ce qui reste est une décision d'architecture (étapes en processus séparés), non prise ici.

## K à périmètre « Iconclass » : `configs/iconclass_04.pl`

    swipl --stack-limit=3g oedipamaas/k/construire.pl --reserver-pile --config oedipamaas/k/configs/iconclass_04.pl --sortie /home/user/donnees/k/iconclass_04

`iconclass_04.pl` (K `k_iconclass_0_4`, mode **`complet`**, `config(perimetre_restreint, true)` : un extrait, donc `lexique_partiel(fr)` et
`lexique_partiel(en)`) donne au français des sens pour ses noms, ses verbes et ses adjectifs. C'est le périmètre P1 de l'étude de périmètre
(`/home/user/donnees/k/etude_perimetre_fr/ETUDE.md`). Mêmes ressources et mêmes licences que `complet.pl`, aucun jugement, historique vide déclaré, **aucun postulat** (ceux de la verticale sont des exemples d'essai : `tenir` y serait un nœud et un mot français qui a des sens, INV-K3).

Les **graines** sont les lemmes (fr et en ; noms, verbes, adjectifs ; toutes les catégories d'un lemme) des libellés et des définitions de toutes les notations
Iconclass de la base : `swipl outils/k/graines_iconclass.pl --base /home/user/donnees/base --sortie /home/user/donnees/k/iconclass_04/graines` écrit
`graines.pl` (des `graine(Langue, Categorie, Lemme).`, triés, sans doublon), `graines.pl.sha256` et `decomptes.tsv`. La configuration déclare son empreinte
(`config(empreinte_declaree, …)`, INV-R2) ; le fichier est une ressource `graines_iconclass` (famille `redaction`).

L'extraction (`perimetre_graines.pl`, appelée par `importer_tout/4` quand `config(graines_fichier, F)` est déclarée) : G1 est l'ensemble des concepts visés par
une lexicalisation dont l'entrée a la langue et l'une des clés d'une graine (WordNet, WOLF, le pivot de DBnary, l'AAT) ; S est G1 et ses **ancêtres**
(hyperonymie, instance, hiérarchie documentaire) ; rien ne descend. WOLF suit les concepts de WordNet ; DBnary, les clés des entrées de l'extrait.

Options de configuration (toutes avec une valeur par défaut qui est le comportement des configurations existantes) :

| option | valeurs | défaut |
|---|---|---|
| `graines_fichier` | le fichier de graines (active l'extraction par graines) | aucun |
| `wordnet_extraction` | `selection` (avec `graines_fichier`) en plus de `graines`, `tout` | `graines` |
| `aat_extraction` | `selection` (avec `graines_fichier`) en plus de `sous_arbre`, `tout` | `sous_arbre` |
| `sens_ouverts_categories` | une partie de `[n, v, a]`, `n` obligatoire : les catégories où WordNet et WOLF cherchent les sens ouverts | `[n]` |

**Identité des entrées DBnary à plusieurs étiquettes** (SPECIFICATION_K.md, § 2.2, comme un littéral de WOLF dans son synset) : une entrée dont l'IRI porte plusieurs
formes françaises distinctes devient une entrée par étiquette, d'identité `IRI/forme exacte` ; une entrée à une seule étiquette garde son IRI. La provenance
reste le bloc de l'entrée, et ses traductions (`traduction_de`) sont celles de l'entrée. Cela supprime les 21 violations INV-ID2 du K complet.

## Tests

`tests/plunit/test_k_chaine.pl` (opérations, sur des entrées fabriquées), `tests/plunit/test_k_invariants.pl` (boîte noire, d'après
la spécification) et `tests/plunit/test_k_verticale.pl` (de bout en bout, sur l'interface 0.4, dans les deux modes ; relit la
sortie si son manifeste correspond à la configuration, aux jugements et au code courants, sinon la reconstruit) et `tests/plunit/test_k_adaptateur.pl`
(l'adaptateur du K historique, sur une base d'essai).

`tests/plunit/test_k_echelle.pl` (les extensions d'échelle, sur des ressources inventées) et `tests/plunit/test_k_iconclass.pl` (le K « Iconclass » :
le script des graines, leur déterminisme et leur empreinte, la clôture vers les ancêtres, les sens ouverts n, v, a, l'identité des entrées DBnary à plusieurs
étiquettes, la configuration livrée, les inclusions hypothétiques du mode complet ; sur des ressources inventées, sauf la lecture de la configuration livrée) ;
`tests/plunit/test_k_inclusion_complet.pl` (la règle de passage en mode `complet` : la conjonction des statuts de la relation et de la règle, `attestees_seules` inchangé, une inclusion hypothétique n'est jamais certaine).
