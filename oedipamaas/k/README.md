# K, la base de connaissances fédérée : la première implémentation verticale

Spécification : `docs/SPECIFICATION_K.md` (version 0.2, §§ 6 et 7). Langage : Prolog (SWI-Prolog 11), aucune dépendance nouvelle
(`bzcat`, `unzip`, `cat` et `sort` du système sont les seuls sous-processus).

## La commande

    swipl oedipamaas/k/construire.pl --config oedipamaas/k/configs/verticale.pl --sortie /home/user/donnees/k/verticale \
          [--diffusion interne|publique]

Sortie : `k.pl` (les faits), `jugements.pl` (l'historique des jugements, en ajout seul, avec son empreinte au manifeste : une migration du format de `k.pl` ne le perd pas), `manifeste.pl`, `violations.pl` (des `violation(Regle, Nature, Objet, Detail)`, `Nature` valant
`primaire`, `derivee(Regle0, Objet0)` ou `signalement`), `rapport.txt`, et `intermediaires/` (les fichiers triés des jointures,
avec leur empreinte dans le manifeste). Tous sont des termes Prolog écrits avec quotation, sauf le rapport.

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
| `compiler.pl` | K4 : le module de faits, la règle de passage (avec son domaine), l'inventaire de sens des mots, l'écriture atomique |
| `lire_k.pl`, `format_k.pl` | la lecture sûre (liste de foncteurs et d'arités, sans `consult`, sans opérateur, `end_of_file.` refusé) |
| `connaissances_k.pl`, `cle_noyau.pl` | l'interface du noyau (`docs/NOYAU.md`, § 2) sur la sortie compilée ; la clé historique des noms propres |
| `construire.pl`, `commun_k.pl` | la commande, le verrou, l'historique, le manifeste et le rapport ; les définitions communes |

## Le mode intérimaire `attestees_seules` (§ 7.1)

L'interface K du noyau ne sait pas porter une hypothèse de connaissance (`connaissance_non_attestee`,
`connaissance_contestee`). En attendant son extension (`K:fondement/2`, NOYAU 0.4) et la décision de la propriétaire, K est compilé
dans un mode qui **ne rend jamais une conclusion plus forte que le § 3.4 ne le permet**. Rendre les relations non attestées
invisibles ne suffit pas : un mot qui a un sens attesté et d'autres sens proposés deviendrait monosémique pour le noyau. Les règles :

1. **Seules les relations attestées et non contestées sont des appuis, sur des jugements recevables** (INV-Q1 : source nommée,
   méthode autre que `aucune`). Un jugement non recevable ne fonde aucun statut ; il est écarté par le qualifier, refusé par le
   compilateur (INV-C3) et par le chargeur.
2. **Un mot n'est visible du noyau que si tout son inventaire de sens est attesté.** L'inventaire d'une clé de recherche est
   l'ensemble de ses lexicalisations, toutes ressources et toutes langues confondues, hormis les rejetées. Si une seule est
   proposée ou contestée, la clé n'a aucun sens dans `K:sens/3` : elle est compilée en `mot_retenu_k(Cat, Cle, SensAttestes,
   SensNonAttestes)` (lisible par `connaissances_k:mot_retenu/4` et `qualification/6`), comptée au rapport. Un tel mot ne fonde
   rien, ni positif ni négatif : c'est plus faible que le § 3.4, où il fonderait une hypothèse. (Le mot lui-même reste son propre
   sens, comme dans les K historiques : c'est l'égalité, pas une connaissance.)
3. **Les postulats complets du K nommé restent visibles** (INV-P1 : énoncé, justification, version, cas, au moins un contre-exemple,
   cité par le K nommé). Un postulat incomplet est une violation primaire et n'est pas compilé. C'est l'exception à « seul
   l'attesté » ; le § 3.4 rend les postulats visibles dans le K complet aussi.
4. **Un alias ou une distinction ne sont émis que pour une clé non ambiguë au-delà des individus de K.** `K:alias/2` et
   `K:distincts_documentes/3` portent sur des clés. Une clé qui est aussi la clé du noyau d'un lemme d'une ressource importée n'émet
   rien ; elle est compilée en `cle_ambigue_k(Cle, Individus, Causes)` (`individus_de_k`, `lemme(Ressource)`).
5. **La langue d'une lexicalisation est gardée** (`lexicalisation_k/7`). `K:sens/3` n'a pas de langue : l'inventaire d'une clé est
   l'union de toutes les langues. Le rapport compte les clés dont l'inventaire mêle plusieurs langues.
6. **Le manifeste et `K:version/1` portent le mode et l'usage.** Le mode est lu dans le manifeste, et un mode inconnu est refusé.
   L'usage vaut `usage(tests)` quand un jugement vient d'un relecteur d'essai (`fixture_*`) : un tel K ne sert qu'aux tests.

**Ce qui reste à la propriétaire :** garder ce mode ou déclarer un renforcement ; étendre l'interface du noyau pour qu'elle porte les
hypothèses de connaissance ; porter les alias sur des identifiants d'individus plutôt que sur des clés.

## Ce que le chargeur (`connaissances_k:charger/1`) refuse

Une sortie dont les empreintes (`k.pl`, `violations.pl`) ne sont pas celles du manifeste, ou dont le manifeste n'est pas celui de
sa propre empreinte ; un K qui a une violation primaire ou dérivée (d'après `violations.pl` et d'après le compte du manifeste, qui
doivent s'accorder) ; un appui qui ne cite pas une relation attestée et non contestée sur des jugements recevables, ou un postulat
complet du K nommé (INV-C3 revérifié : l'empreinte n'est pas une authentification) ; un mode ou un usage inconnu.

## La règle de passage de l'hyperonymie vers l'inclusion

« L'hyperonymie nominale de WordNet 3.0, hors instances, vaut inclusion. » C'est une connaissance qualifiée : elle ne s'applique que
si son statut effectif est `attestee`, et le fait compilé (`inclusion_k/5`) cite la règle. Son domaine est vérifié : la relation est
de l'espèce `hyperonymie` (jamais `instance`, `@i` de WordNet), les deux concepts sont nominaux et de la ressource pivot dans sa
version déclarée. Une règle attestée qui ne s'applique à aucune relation est rapportée (compte et avertissement). Une hiérarchie
documentaire (`broader` de l'AAT) n'y passe jamais.

## Les jugements de la configuration

Les jugements de `configs/jugements_verticale.pl` sont des jugements d'essai : leurs sources (`fixture_a`, `fixture_b`,
`fixture_adjudicateur`) sont des relecteurs de test, pas des personnes ; le manifeste porte `usage(tests)`. Ils exercent
l'attestation, le rejet, la contestation, l'adjudication et la règle d'un autre périmètre. **Un jugement d'essai ne dit que ce qui est
vrai des ressources** : on ne rejette jamais un sens réel pour rendre un mot monosémique (§ 7.1). Les sens réels de « lion » et de
« félin » (WordNet, WOLF, DBnary) sont attestés, et le mot reste polysémique pour le noyau ; un rejet ne porte que sur une
lexicalisation fausse, avec sa raison. « licorne », que toutes les ressources importées rendent monosémique, en est l'exemple de certitude.

## Tests

`tests/plunit/test_k_chaine.pl` (opérations, sur des entrées fabriquées), `tests/plunit/test_k_invariants.pl` (boîte noire, d'après
la spécification) et `tests/plunit/test_k_verticale.pl` (de bout en bout, par `codage:coder` avec `k(connaissances_k)` ; relit la
sortie si son manifeste correspond à la configuration, aux jugements et au code courants, sinon la reconstruit).
