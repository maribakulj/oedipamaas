# Les cadres verbaux de WordNet et de VerbNet, avec leur provenance

Version 0.3 (`cadres_0_3`), 24/12/2026 (0.2 : corrections de la revue de la PR 111 ; 0.3 : appartenance en fait séparé ; § 7). Besoin : `docs/PRINCIPES_INTERPRETATION.md` (PR 109), § 3.3, § 4.1 et § 6.
Code : `oedipamaas/k/cadres_verbaux.pl` (la lecture, sans I/O), `outils/k/importer_cadres_verbaux.pl` (la commande).
Tests : `tests/plunit/test_cadres_verbaux_spec.pl`. Lignées : `oedipamaas/k/configs/lignees_0_2.pl`. Règle d'indépendance :
`docs/ATTESTATION_ACCORD.md`, § 2.3.

## 1. Ce qui est importé

| Fait | Nombre (24/12) | Source | Provenance |
|---|---|---|---|
| `cadre_wn(Synset, NumMot, NumCadre, Prov)` | 21 649 | WordNet 3.0, `wn_fr.pl` (WNprolog de Princeton) | `prov([wordnet30], originale, …)` |
| `schema_cadre(NumCadre, Sujet, Complements, Prov)` | 35 | `dict/verb.Framestext` | `prov([wordnet30], derivee(grammaire_des_cadres(Texte)), …)` |
| `vn_classe(Classe, Parent, Prov)` | 601 | VerbNet 3.3 | `prov([verbnet, levin], originale, Fichier)` |
| `vn_appartenance(Classe, CleLemme, Prov)` | 6 791 | VerbNet 3.3 | toujours `prov([verbnet, levin], originale, Fichier)` : le lemme est membre de la classe. C'est le fait à lire pour l'appartenance, car il n'a qu'une lignée. `CleLemme` vient de `cle_lemme/2` |
| `vn_membre(Classe, Lemme, SensWN, Prov)` | 9 294 couples membre-sens, pour les 6 791 membres du XML | VerbNet 3.3 | `correspondance(certaine \| incertaine)` quand `SensWN` vient d'une clé de VerbNet (lignée `[verbnet, levin, wordnet30]`) ; `originale` et `aucune` sinon (1 294 : pas de clé, ou aucune clé trouvée dans WordNet) |
| `vn_role(Classe, Role, Restrictions, Prov)` | 1 772 | VerbNet 3.3 | `originale`, ou `derivee(heritage(Parent))` pour un rôle hérité d'une classe mère ; lignée `[verbnet, levin]` sans restriction, `[verbnet, levin, wordnet30]` avec (1 011 rôles, § 3) |
| `vn_cadre(Classe, Construction, Liaison, Prov)` | 1 567 | VerbNet 3.3 | `originale` |
| `cle_vn_non_trouvee(Classe, Lemme, Cle)` | 9 | VerbNet 3.3 | une clé absente de WordNet 3.0, ou dont le lemme n'est pas dans le synset, rapportée et jamais devinée |

La granularité est celle que demande le fil des principes. Un cadre est rattaché à un sens de WordNet (synset et numéro du
mot ; 0 vaut pour tout le synset, selon la convention de WordNet). Une classe de VerbNet est rattachée à ses membres, et
chaque membre l'est aux sens WordNet que VerbNet lui donne.

## 2. Comment c'est lu

- **La clé d'un lemme** (`cle_lemme/2`) est la seule normalisation qui sert à comparer un lemme de VerbNet et un lemme de
  WordNet : minuscules, « _ » et espaces confondus, espaces réduits (`engage_in` et `Engage in` donnent `'engage in'`).
  Un consommateur l'applique aussi au lemme de WordNet. Un lemme absent de VerbNet n'a pas de second témoin : rien ne
  s'exclut pour lui.

- **Les 35 phrases-types de WordNet ne sont pas recopiées à la main.** Une petite grammaire générale les lit
  (`schema_du_cadre/3`). Le sujet est `somebody`, `something`, `it` ou `partie_du_corps(somebody)`. Les compléments sont
  `objet(Sorte)`, `pp(Prep, Sorte)`, `pp(quelconque)`, `attribut(Cats)`, `infinitive(to | nue | whether)`,
  `completive(that)` ou `gerondif`. Le progressif est noté `aspect(progressif)`. Un mot inconnu de la grammaire est une
  erreur : aucun cadre n'est lu à moitié. Les 35 se lisent (contrôle du 24/12).
- **La liaison d'un cadre de VerbNet** (`liaison_du_cadre/2`) associe chaque fonction à un rôle, sous la forme
  `f(Fonction, role(Role, RestrictionsSyntaxiques))`. Le premier NP avant le verbe est le sujet. Les NP après le verbe, sans
  préposition devant, sont `objet` puis `objet2`. Un NP précédé d'une préposition est `pp(Spec)`. `Spec` vaut
  `preps(Ps)`, la liste des prépositions permises (`value="about | of"` donne `preps([about, of])`, `"to towards"` donne
  `preps([to, towards])`, `out_of` donne `'out of'`, `?to` donne `optionnelle(to)`) ; `classe(Restrictions)` pour une
  préposition sans valeur mais restreinte (`+loc`, `+src`, `+path` : source, but et lieu restent distincts) ; `quelconque`
  sinon. Un NP après un mot lexical de VerbNet (`LEX`, par exemple « be » ou « 's », qui ne sont pas des prépositions) est
  `apres_lex(Mot)`. Les restrictions
  syntaxiques du NP sont gardées, par exemple `+that_comp` ou `+sc_ing` (le « NP » est une proposition). Sans elles, une
  complétive passerait pour un objet direct, et la valence serait fausse.
- **Les restrictions de sélection** sont des conjonctions et des disjonctions imbriquées (`et`, `ou`) de `r(Signe, Trait)`,
  par exemple `et([r(+, animate)])`, telles que VerbNet les écrit.

## 3. L'indépendance

| Témoin | Lignée | Pourquoi |
|---|---|---|
| `cadres_wordnet` | WordNet 3.0 | Cadres attribués aux sens par les lexicographes de Princeton. Ils précèdent VerbNet, qui ne les reprend pas. |
| `verbnet` | VerbNet, Levin | Classes de Levin (1993), étendues. Rôles thématiques et cadres syntaxiques rédigés par l'équipe de VerbNet (Kipper et al. 2008). |
| `restrictions_verbnet` | VerbNet, Levin, **WordNet 3.0 par précaution** | Les restrictions de sélection des rôles (`animate`, `concrete`, `organization`…) forment une hiérarchie dont VerbNet ne documente pas l'origine (page de référence de VerbNet 3.3, lue le 24/12). Une influence de WordNet, directe ou par l'ontologie de tête d'EuroWordNet, est possible et non exclue. Par la règle, elle compte. |
| `correspondance_verbnet_wordnet` | VerbNet, Levin, WordNet 3.0 | Les clés de sens des membres : VerbNet pointe dans l'inventaire de WordNet. Elles dépendent donc de WordNet. |

Ce qui en découle, par la règle des lignées (`accord.pl`, `independants/3`) :

- **La sorte du sujet n'est pas attestée par deux sources.** Les cadres de WordNet (sujet `somebody` dans tous les cadres
  d'un sens) et les restrictions de VerbNet (`Agent [+animate]`) ont WordNet en commun, déclaré par précaution : leur accord
  ne compte que pour un témoin. Ce serait différent si l'origine de la hiérarchie des restrictions était établie
  indépendante de WordNet ; elle ne l'est pas.
- **La valence et les rôles thématiques** (`vn_cadre`, `vn_role` sans restriction, lignée `[verbnet, levin]`) restent
  indépendants des cadres de WordNet. Un cadre de WordNet et un cadre de VerbNet qui donnent la même construction (par
  exemple un objet direct) sont deux témoins indépendants de cette construction, pour un sens donné, à condition de passer
  par la correspondance de VerbNet vers WordNet.
- **Le lien qui les met en face l'un de l'autre n'a qu'un témoin.** Pour comparer un cadre de VerbNet au sens WordNet d'un
  verbe, il faut la correspondance de VerbNet vers WordNet. Elle est rédigée par l'équipe de VerbNet, et sa lignée contient
  WordNet. Chaque `vn_membre` porte donc `correspondance(…)` : un consommateur qui exige deux attestations doit savoir que ce
  pas n'en a qu'une. Une correspondance que VerbNet marque d'un « ? » est `incertaine` (92 clés, 91 sens). **54 de ces
  sens n'ont aucune clé certaine** : écarter les correspondances incertaines les perd. Sur 25 047 sens de verbes de
  WordNet 3.0, 6 679 (26,7 %) ont une correspondance certaine, et 6 733 en ont une, certaine ou incertaine ; par synset,
  4 837 sur 13 767 (35,1 %) ont une correspondance certaine. (Une première version de ce paragraphe donnait 6 733 et 4 872
  pour les seules certaines, et disait que les incertaines tombaient toutes sur des sens couverts : c'était faux, corrigé
  après la contre-revue de la PR 111.)
- **Aucune table des restrictions vers les fichiers lexicographiques de WordNet** (`animate` vers `noun.person`…) n'est
  importée : VerbNet 3.3 n'en contient pas (seul `vn_schema-3.xsd` énumère les traits), et aucune source publiée n'a été
  vérifiée. En écrire une à la main demanderait une source.

## 4. Licences

Les deux licences permettent l'usage, la copie, la modification et la distribution sans redevance, **à condition que la
mention de copyright et les déclarations, avertissement compris, figurent sur toutes les copies**, y compris les
modifications faites pour un usage interne. Le fichier produit (`cadres_verbaux.pl`) recopie donc en tête le texte entier
des deux licences, lu dans les fichiers distribués (`license.3.0.txt` de VerbNet, SHA-256 `6a28570a…2f13f` ; `LICENSE` de
WordNet 3.0), et `MANIFESTE.pl` en garde l'empreinte. Ce document en reproduit les mentions et l'avertissement.

**VerbNet 3.3** (licence VerbNet 3.0, qui vaut pour les versions 3.X ; texte téléchargé le 24/12 :
`https://verbs.colorado.edu/~mpalmer/projects/verbnet/license.3.0.txt`). Mention et avertissement :

> VerbNet 3.0 (or 3.X) Copyright 2009 by University of Colorado.  All rights reserved.
>
> THIS SOFTWARE AND DATABASE IS PROVIDED "AS IS" AND THE UNIVERSITY OF COLORADO MAKES NO REPRESENTATIONS OR WARRANTIES,
> EXPRESS OR IMPLIED.  BY WAY OF EXAMPLE, BUT NOT LIMITATION, UNIVERSITY OF COLORADO MAKES NO REPRESENTATIONS OR WARRANTIES
> OF MERCHANTABILITY OR FITNESS FOR ANY PARTICULAR PURPOSE OR THAT THE USE OF THE LICENSED SOFTWARE, DATABASE OR
> DOCUMENTATION WILL NOT INFRINGE ANY THIRD PARTY PATENTS, COPYRIGHTS, TRADEMARKS OR OTHER RIGHTS.
>
> The name of University of Colorado or CU may not be used in advertising or publicity pertaining to distribution of the
> software and/or database.  Title to copyright in this software, database and any associated documentation shall at all
> times remain with University of Colorado and LICENSEE agrees to preserve same.

Référence demandée par la licence : Karin Kipper, Anna Korhonen, Neville Ryant, Martha Palmer, « A Large-scale
Classification of English Verbs », *Language Resources and Evaluation Journal*, 42(1), p. 21-40, Springer Netherland, 2008.

**WordNet 3.0** (licence de Princeton, fichier `LICENSE` de la distribution). Mention et avertissement :

> WordNet 3.0 Copyright 2006 by Princeton University.  All rights reserved.
>
> THIS SOFTWARE AND DATABASE IS PROVIDED "AS IS" AND PRINCETON UNIVERSITY MAKES NO REPRESENTATIONS OR WARRANTIES, EXPRESS
> OR IMPLIED.  BY WAY OF EXAMPLE, BUT NOT LIMITATION, PRINCETON UNIVERSITY MAKES NO REPRESENTATIONS OR WARRANTIES OF
> MERCHANTABILITY OR FITNESS FOR ANY PARTICULAR PURPOSE OR THAT THE USE OF THE LICENSED SOFTWARE, DATABASE OR
> DOCUMENTATION WILL NOT INFRINGE ANY THIRD PARTY PATENTS, COPYRIGHTS, TRADEMARKS OR OTHER RIGHTS.
>
> The name of Princeton University or Princeton may not be used in advertising or publicity pertaining to distribution of
> the software and/or database.  Title to copyright in this software, database and any associated documentation shall at
> all times remain with Princeton University and LICENSEE agrees to preserve same.

Cette lecture corrige la mention « à reconfirmer » de `INSTALLATION.md`.

## 5. Reproduction

    mkdir -p /home/user/donnees/ressources/verbnet && cd /home/user/donnees/ressources/verbnet
    curl -sSLO https://verbs.colorado.edu/verb-index/vn/verbnet-3.3.tar.gz      # SHA-256 28c45504…02b9c
    curl -sSLO https://verbs.colorado.edu/~mpalmer/projects/verbnet/license.3.0.txt   # SHA-256 6a28570a…2f13f
    mkdir -p x && tar -xzf verbnet-3.3.tar.gz -C x                            # donne x/verbnet3.3/
    cd /home/user/oedipamaas
    swipl --stack-limit=4g outils/k/importer_cadres_verbaux.pl --sortie /home/user/donnees/k/cadres_2412_v03 --date 2026-12-24

Les défauts lisent VerbNet dans `/home/user/donnees/ressources/verbnet/x/verbnet3.3`, sa licence dans
`/home/user/donnees/ressources/verbnet/license.3.0.txt`, WordNet dans `/home/user/donnees/WordNet-3.0/dict` (et sa licence
dans `/home/user/donnees/WordNet-3.0/LICENSE`), WNprolog dans `/home/user/donnees/prolog` ; `--verbnet`,
`--licence-verbnet`, `--wordnet` et `--wnprolog` les changent. Les chemins des deux licences sont écrits dans l'en-tête du
fichier produit : l'empreinte publiée ci-dessous vaut pour ces chemins par défaut.

Sortie : `cadres_verbaux.pl` (SHA-256 `a39151fe…778c` ; la 0.2 donnait `69306ca3…55f1`, la 0.1 `425feaf5…25e5`), `rapport.txt` et `MANIFESTE.pl`, qui empreint chaque fichier lu.
Deux exécutions donnent les mêmes octets (vérifié le 24/12). Gardes : une option inconnue est une erreur ; `--sortie` ne
peut être ni un dossier qui contient un `k.pl`, ni un dossier d'un dépôt git (liens symboliques résolus). Durée : quelques secondes. Rien n'entre dans K ni dans le
moteur : les consommateurs (PR 109) lisent ce fichier.

## 6. Contrôle sur les verbes du § 6 des principes

Les cadres lus sont ceux de WordNet, sens par sens. Pour *love*, ce sont 8 et 9 (sens 1), 9 (sens 3), 8 et 28 (sens 2), et
2 et 9 (sens 4) ; l'union donne 2, 8, 9 et 28, ce qui est attendu. Pour *cause*, ce sont 8 et 11 (sens 1), et l'union sur
les sens donne 8, 11, 24 et 25. Classes VerbNet : *love* sens 1 est dans `admire-31.2-1`, *cause* sens 1 dans `act-114` et
`engender-27.1-1`, *come* sens 1 dans `escape-51.1-1`, *set* (sens où il est mot 2) dans `put-9.1-2`. *drive* sens 1 n'a
aucune classe : VerbNet ne lui donne pas ce sens.

## 7. Corrections de la version 0.2 (revue de la PR 111)

- Les restrictions de VerbNet déclarent WordNet par précaution (§ 3) : la sorte du sujet n'a plus deux témoins.
- Les licences sont recopiées en entier, avertissement compris (§ 4).
- Les 6 membres dont aucune clé n'aboutissait (`engage_in`, `babysit`, `distinguish`, `concentrate`, `report`, `deactivate`)
  ont leur fait `vn_membre(…, aucune, …)` ; une clé dont le lemme n'est pas dans le synset est rapportée au lieu d'élargir
  au synset entier (0 cas).
- Les prépositions sont lues en liste ou en classe (§ 2) : 0 préposition reste un atome du type `'about | of'`, et
  149 cadres gardent la classe sémantique de leur préposition au lieu de `quelconque`.

## 8. Version 0.3

- `vn_appartenance(Classe, CleLemme, Prov)` sépare l'appartenance d'un lemme à une classe, donnée propre de VerbNet (lignée
  `[verbnet, levin]`), du rattachement à un sens de WordNet que porte `vn_membre`. Chaque fait n'a ainsi qu'une lignée.
  C'est ce que lit la règle par lemme des principes (PR 109, § 3.2).
- `cle_lemme/2`, la normalisation commune aux deux côtés, est écrite une fois dans `cadres_verbaux.pl` et testée.

