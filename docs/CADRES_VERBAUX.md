# Les cadres verbaux de WordNet et de VerbNet, avec leur provenance

Version 0.1 (`cadres_0_1`), 24/12/2026. Besoin : `docs/PRINCIPES_INTERPRETATION.md` (PR 109), § 3.2, § 4.1 et § 6.
Code : `oedipamaas/k/cadres_verbaux.pl` (la lecture, sans I/O), `outils/k/importer_cadres_verbaux.pl` (la commande).
Tests : `tests/plunit/test_cadres_verbaux_spec.pl`. Lignées : `oedipamaas/k/configs/lignees_0_1.pl`. Règle d'indépendance :
`docs/ATTESTATION_ACCORD.md`, § 2.3.

## 1. Ce qui est importé

| Fait | Nombre (24/12) | Source | Provenance |
|---|---|---|---|
| `cadre_wn(Synset, NumMot, NumCadre, Prov)` | 21 649 | WordNet 3.0, `wn_fr.pl` (WNprolog de Princeton) | `prov([wordnet30], originale, …)` |
| `schema_cadre(NumCadre, Sujet, Complements, Prov)` | 35 | `dict/verb.Framestext` | `prov([wordnet30], derivee(grammaire_des_cadres(Texte)), …)` |
| `vn_classe(Classe, Parent, Prov)` | 601 | VerbNet 3.3 | `prov([verbnet, levin], originale, Fichier)` |
| `vn_membre(Classe, Lemme, SensWN, Prov)` | 9 288 | VerbNet 3.3 | `correspondance(certaine \| incertaine)` quand `SensWN` vient d'une clé de VerbNet (lignée `[verbnet, levin, wordnet30]`) ; `originale` et `aucune` sinon (1 288) |
| `vn_role(Classe, Role, Restrictions, Prov)` | 1 772 | VerbNet 3.3 | `originale`, ou `derivee(heritage(Parent))` pour un rôle hérité d'une classe mère |
| `vn_cadre(Classe, Construction, Liaison, Prov)` | 1 567 | VerbNet 3.3 | `originale` |
| `cle_vn_non_trouvee(Classe, Lemme, Cle)` | 9 | VerbNet 3.3 | une clé absente de WordNet 3.0, rapportée et jamais devinée |

La granularité est celle que demande le fil des principes. Un cadre est rattaché à un sens de WordNet (synset et numéro du
mot ; 0 vaut pour tout le synset, selon la convention de WordNet). Une classe de VerbNet est rattachée à ses membres, et
chaque membre l'est aux sens WordNet que VerbNet lui donne.

## 2. Comment c'est lu

- **Les 35 phrases-types de WordNet ne sont pas recopiées à la main.** Une petite grammaire générale les lit
  (`schema_du_cadre/3`). Le sujet est `somebody`, `something`, `it` ou `partie_du_corps(somebody)`. Les compléments sont
  `objet(Sorte)`, `pp(Prep, Sorte)`, `pp(quelconque)`, `attribut(Cats)`, `infinitive(to | nue | whether)`,
  `completive(that)` ou `gerondif`. Le progressif est noté `aspect(progressif)`. Un mot inconnu de la grammaire est une
  erreur : aucun cadre n'est lu à moitié. Les 35 se lisent (contrôle du 24/12).
- **La liaison d'un cadre de VerbNet** (`liaison_du_cadre/2`) associe chaque fonction à un rôle, sous la forme
  `f(Fonction, role(Role, RestrictionsSyntaxiques))`. Le premier NP avant le verbe est le sujet. Les NP après le verbe, sans
  préposition devant, sont `objet` puis `objet2`. Un NP précédé d'une préposition est `pp(Prep)`. Les restrictions
  syntaxiques du NP sont gardées, par exemple `+that_comp` ou `+sc_ing` (le « NP » est une proposition). Sans elles, une
  complétive passerait pour un objet direct, et la valence serait fausse.
- **Les restrictions de sélection** sont des conjonctions et des disjonctions imbriquées (`et`, `ou`) de `r(Signe, Trait)`,
  par exemple `et([r(+, animate)])`, telles que VerbNet les écrit.

## 3. L'indépendance

| Témoin | Lignée | Pourquoi |
|---|---|---|
| `cadres_wordnet` | WordNet 3.0 | Cadres attribués aux sens par les lexicographes de Princeton. Ils précèdent VerbNet, qui ne les reprend pas. |
| `verbnet` | VerbNet, Levin | Classes de Levin (1993), étendues. Rôles, restrictions et cadres syntaxiques rédigés par l'équipe de VerbNet (Kipper et al. 2008). |
| `correspondance_verbnet_wordnet` | VerbNet, Levin, WordNet 3.0 | Les clés de sens des membres : VerbNet pointe dans l'inventaire de WordNet. Elles dépendent donc de WordNet. |

Ce qui en découle, par la règle des lignées (`accord.pl`, `independants/3`) :

- **La sorte du sujet peut être attestée par deux sources.** Les cadres de WordNet (sujet `somebody` dans tous les cadres
  d'un sens) et les restrictions de VerbNet (`Agent [+animate]`) sont indépendants : leurs lignées sont disjointes.
- **Le lien qui les met en face l'un de l'autre n'a qu'un témoin.** Pour comparer une restriction de VerbNet au sens WordNet
  d'un verbe, il faut la correspondance de VerbNet vers WordNet. Elle est rédigée par l'équipe de VerbNet, et sa lignée
  contient celle des cadres de WordNet (elle y pointe). C'est pourquoi chaque `vn_membre` porte `correspondance(…)` : un
  consommateur qui exige deux attestations doit savoir que ce pas n'en a qu'une. Une correspondance que VerbNet marque d'un
  « ? » est `incertaine` (92 cas).
- **Limite.** Les traits de restriction de VerbNet (`animate`, `concrete`, `organization`…) forment une hiérarchie propre à
  VerbNet. Une influence de WordNet sur sa conception n'est pas établie, mais elle n'est pas exclue non plus.

## 4. Licences

- **VerbNet 3.3** : licence VerbNet 3.0, qui vaut aussi pour les versions 3.X (texte téléchargé le 24/12 :
  `https://verbs.colorado.edu/~mpalmer/projects/verbnet/license.3.0.txt`, SHA-256 `6a28570a…2f13f`). Usage, copie,
  modification et distribution sont permis sans redevance, à condition que la mention de copyright et l'avertissement
  accompagnent toutes les copies. Le nom de l'université ne doit pas servir à la publicité, et il faut citer Kipper et al.
  (2008). Cette lecture corrige la mention « à reconfirmer » de `INSTALLATION.md` : la redistribution est permise avec la
  mention.
- **WordNet 3.0** : licence de Princeton, déjà en usage dans K.
- Le fichier produit recopie les deux mentions en tête.

## 5. Reproduction

    curl -sSLO https://verbs.colorado.edu/verb-index/vn/verbnet-3.3.tar.gz      # SHA-256 28c45504…02b9c
    mkdir -p x && tar -xzf verbnet-3.3.tar.gz -C x
    swipl --stack-limit=4g outils/k/importer_cadres_verbaux.pl --sortie /home/user/donnees/k/cadres_2412 --date 2026-12-24

Sortie : `cadres_verbaux.pl` (SHA-256 `425feaf5…25e5`), `rapport.txt` et `MANIFESTE.pl`, qui empreint chaque fichier lu.
Deux exécutions donnent les mêmes octets (vérifié le 24/12). Durée : quelques secondes. Rien n'entre dans K ni dans le
moteur : les consommateurs (PR 109) lisent ce fichier.

## 6. Contrôle sur les verbes du § 6 des principes

Les cadres lus sont ceux de WordNet, sens par sens. Pour *love*, ce sont 8 et 9 (sens 1), 9 (sens 3), 8 et 28 (sens 2), et
2 et 9 (sens 4) ; l'union donne 2, 8, 9 et 28, ce qui est attendu. Pour *cause*, ce sont 8 et 11 (sens 1), et l'union sur
les sens donne 8, 11, 24 et 25. Classes VerbNet : *love* sens 1 est dans `admire-31.2-1`, *cause* sens 1 dans `act-114` et
`engender-27.1-1`, *come* sens 1 dans `escape-51.1-1`, *set* (sens où il est mot 2) dans `put-9.1-2`. *drive* sens 1 n'a
aucune classe : VerbNet ne lui donne pas ce sens.
