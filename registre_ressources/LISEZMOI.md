# Registre des errata et anomalies des ressources Iconclass

Version : voir `VERSION`. Journal : `CHANGEMENTS.md`. Empreintes : `SHA256SUMS.txt`.
Décision de la propriétaire du 15/12 : le registre distingue six catégories, conserve les données originales, documente les corrections à part (provenance et justification), et ne cherche pas à faire converger les représentations françaises et anglaises quand les libellés sources divergent réellement.

## 1. Contenu du dossier

| Fichier | Rôle |
|---|---|
| `registre.jsonl` | une entrée par anomalie (une ligne JSON), **sans aucune correction** |
| `schema.json` | schéma JSON (draft 2020-12) de `registre.jsonl` |
| `corrections_proposees.jsonl` | corrections proposées, séparées, **jamais appliquées** ; `schema_corrections.json` |
| `ETUDE_DIVERGENCES.md`, `etude/` | étude de faisabilité de la détection systématique des divergences fr/en, et ses sorties |
| `scripts/` | `construire_registre.py` (construit les deux jsonl), `verifier_registre.py` (contrôle indépendant), `etude_divergences.py`, `bilan_relecture.py`, bibliothèques de lecture |
| `VERSION`, `CHANGEMENTS.md`, `SHA256SUMS.txt` | versionnement |

## 2. La ressource décrite

Iconclass, dépôt `iconclass/data`, commit `0595358b0e6e1635f254124ca37db49091102614` (HEAD distant le 28/11/2026), copie `/home/user/donnees/ressources/iconclass/` (en, fr, kw fr, notations.txt ; MANIFESTE.json avec empreintes). Les 13 langues du même commit sont dans `/home/user/donnees/iconclass-data/` (arbre git propre, `notations.txt` identique octet pour octet, les fichiers en et fr relus et comparés avec `cmp`) ; elles ne servent ici que de comparaison (champ `autres_langues`).
**Licence de la ressource : CC0 1.0 Universal** (fichier `LICENSE` du dépôt ; MANIFESTE.json : « CC0 1.0 (fichier LICENSE) »). Les textes recopiés dans le registre sont donc libres de droits. Le registre lui-même (cotation, constats, corrections proposées, scripts et résultats de l'étude) est publié sous **CC0 1.0 Universal**, comme la ressource (décision de la propriétaire du 15/12 ; texte dans `LICENSE`). L'étude utilise en outre `mesure_ressources_lexicales/lexiques/dbnary_trad.tsv` (dérivé du Wiktionnaire, CC BY-SA 4.0) comme lexique fr>en ; ce lexique n'est pas redistribué ici, et les fichiers du registre n'en contiennent aucune entrée (seulement des comptes et des taux).

Les numéros de ligne (`ligne`) sont des numéros physiques (1 = première ligne) des fichiers cités (`fichier`, relatif à `/home/user/donnees/`). Les errata citent aussi des lignes de `entrees/iconclass.pl` (fichier dérivé) : elles sont gardées dans le champ `provenance` et `verification_anterieure`, et les six lignes citées ont été relues (elles contiennent bien les libellés annoncés).

## 3. Les six catégories et l'arbre de décision

Ordre d'application : la **première** question dont la réponse est oui décide.

1. **Un libellé est-il écrit dans la mauvaise langue** (texte anglais dans le fichier fr) ? → `erreur_de_langue`. Le sens est celui de l'autre langue : aucune divergence sémantique.
2. **Le libellé est-il démontrablement étranger à la notation** (c'est le libellé d'une autre notation, déplacé ; ou une erreur de clé : doublon, clé mal saisie) ? « Démontrablement » : preuve mécanique dans les textes (rang décalé retrouvé, libellé retrouvé sur une autre notation, incohérence avec les enfants ou frères de la même langue). → `erreur_confirmee`. Ce n'est pas une divergence réelle entre langues : c'est un défaut de la ressource.
3. **Les deux libellés sont-ils des rendus d'un même énoncé, dont un élément a été omis, ajouté ou mal rendu**, de sorte que le sens diffère, et la lecture de référence est-elle établie par au moins deux langues indépendantes alignées sur elle (ou par un fait lexical) ? → `erreur_de_traduction`.
4. **Les deux libellés sont-ils attribuables à la notation, intelligibles, et disent-ils des choses différentes sans qu'on puisse établir lequel est l'original ?** (ou les deux lectures sont des scènes iconographiques valides) → `divergence_semantique`. **Aucune correction n'est proposée ; fr et en ne sont pas rapprochés.**
5. **Le défaut est-il dans la structure ou les conventions du référentiel**, identique dans toutes les langues, sans erreur d'une langue (parent plus étroit que son enfant, lettre doublée sans second parent) ? → `ambiguite_du_referentiel`.
6. Sinon, un écart a été constaté mais sa nature ou sa cause n'est pas établie → `anomalie_suspectee`.

Le **statut de vérification** est séparé de la catégorie : `verifiee` (le constat a été relu dans les textes, ligne par ligne, par la personne ou l'agent indiqué) ou `non_verifiee` (détection automatique ou signalement non relu). Une `anomalie_suspectee` peut être `verifiee` (le fait est établi, la cause ne l'est pas : ex. clé fr orpheline) ; une `erreur_confirmee` est toujours `verifiee`.

Décision d'application : quand une même notation relève de plusieurs catégories (ex. une erreur de traduction qui est aussi, mécaniquement, la copie d'un autre libellé), l'ordre ci-dessus tranche, et le `critere_de_decision` de l'entrée dit pourquoi.

## 4. Séparation des données originales et des corrections

- `registre.jsonl` ne contient que des **constats** : `textes_originaux` est recopié des fichiers (le script de contrôle relit chaque couple fichier/ligne et refuse toute différence) ; aucune valeur de remplacement n'y figure. Le champ `correction_proposable` (oui / non / a_etudier) est une indication, pas une correction.
- `corrections_proposees.jsonl` contient, pour 87 entrées, la valeur proposée, sa nature (`restauration_interne` : un libellé déjà présent ailleurs dans la même ressource ; `reconstruction_a_valider` ; `traduction_a_valider` ; `correction_de_cle` ; `suppression_doublon`), sa provenance, sa justification et un niveau de confiance. Statut : `proposee_non_appliquee` ; **validation requise** avant tout usage. Les fichiers de la ressource ne sont jamais modifiés.
- **Aucune correction pour une `divergence_semantique` ni une `ambiguite_du_referentiel`** (contrôlé par `verifier_registre.py`). Pour les autres, les valeurs proposées sont tirées de la **même langue** (le fr proposé vient d'un libellé fr de la ressource, pas de l'anglais) ; la seule exception est 71N1342 (omission de « serviteur »), fondée sur l'accord de six langues et non sur l'anglais seul. Quand le libellé juste n'existe nulle part dans la ressource (ex. 25F72(SQUID), 12OO13…, la plupart des erreurs de langue), aucune correction n'est inventée.

## 5. Format d'une entrée

`id` (RES-0001…, stable, jamais réutilisé) ; `notation` ; `notations_liees` ; `langues` ; `categorie` ; `famille` ; `textes_originaux` (liste de `{langue, notation, texte, fichier, ligne, role}` ; role = `concerne` / `reference` / `contexte`) ; `autres_langues` ; `mots_cles` (kw fr de la ressource et kw en du même commit) ; `constat` ; `critere_de_decision` ; `verification` (`statut`, `par`, `date`, `methode`, `resultat`) ; `verification_anterieure` (ce que disent les errata) ; `effet_traitements` ; `provenance` (liste de `{type, ref, chemin}` ; type = `erratum`, `releve_chantier_B`, `arbitre`, `annotateur`, `releve_chercheur`) ; `correction_proposable` ; `note_correction` ; `version_introduite`.
Exemple d'usage : `jq -c 'select(.notation=="95B(COMAETHO)")' registre.jsonl`.

## 6. Contenu de la version 1.0.0 (139 entrées)

| Catégorie | Entrées | dont vérifiées |
|---|---|---|
| erreur_confirmee | 87 | 87 |
| erreur_de_traduction | 18 | 18 |
| erreur_de_langue | 13 | 13 |
| divergence_semantique | 1 | 1 |
| ambiguite_du_referentiel | 3 | 3 |
| anomalie_suspectee | 17 | 4 |

**Provenance.** 13 notations viennent des errata (E-4, E-6, E-7, E-8, E-9, E-10) : 25F72(SQUID), 95B(HERO & LEANDER), 95B(POLYXENA), 95B(COMAETHO), 11H(JOHN)4, 71N1342, 11H(LUKE)52, 73B31 (avec 73B3), 46AA63, 11HH(PETRONILLA)13, 92L7213, 92L7216, 98B(VESPASIAN)9. Les entrées E-1, E-2, E-3 et E-5 portent sur le guide d'annotation, non sur la ressource : elles ne sont pas versées. **Aucun `releve_chantier_B` n'existe pour Iconclass** : les relevés du chantier B retrouvés sous `/home/user/donnees/etudes/lexicalisation_fr_1412/` portent sur WordNet, WOLF et DBnary (couples faux de K), non sur Iconclass ; les errata E-4 et E-7 demandent de verser les défauts Iconclass « au relevé des défauts propres aux ressources » : ce registre en tient lieu. Les 126 autres entrées viennent du chercheur (`releve_chercheur`) : elles étendent les entrées citées aux défauts de **même mécanisme** et à des contrôles structurels (voir § 7). L'extension est un choix de méthode (vérifier avant d'établir) à valider par l'orchestrateur ; rien n'oblige à la garder telle quelle.

## 7. Familles

| Famille | Entrées | Mécanisme (constaté) |
|---|---|---|
| F-DECALAGE-95B-RACINES | 51 | les 49 racines `95B(NOM)` dont les enfants existent en fr portent le libellé fr d'une autre racine (décalage de deux rangs, contrôlé 49/49) ; 95B(THEONOE) et 95B(TYRO) n'ont aucune ligne fr (anomalie suspectée) |
| F-DECALAGE-BLOC-FR | 30 | enfants de 92L721 (Chiron), 92L722 (Pholus), 96A191 (Tagès), 95B(...) (+ 92L723) : libellé fr du frère de rang +2. Trouvés par un détecteur de bloc sur toute la ressource : 4 blocs, tous relus |
| F-FR-EN-ANGLAIS | 13 | libellé fr identique à en et fait de mots anglais (12) ; fragment anglais dans 73EE162 |
| F-LETTRE-DOUBLEE-FR-IDENTIQUE | 17 | 12OO13… : fr identique à 12O13…, en différent (segment « - OO - » omis) |
| F-TYPE-DISJOINT | 13 | écarts de type détectés automatiquement, **non relus** |
| F-CLE-FR-DOUBLE, F-CLE-FR-ORPHELINE, F-CLE-EN-DOUBLE | 4, 2, 1 | clés dupliquées ou orphelines |
| F-LETTRE-DOUBLEE-UN-PARENT | 2 | E-6 |
| F-PROETUS-PROTEE-FR (1.1.0) | 18 | fr « Protée » (le dieu marin) pour « Proetus » (le roi de Tirynthe), constant dans la famille ; voir CHANGEMENTS, 1.1.0 |

**Les mots-clés suivent le défaut.** Dans les cas relus, les mots-clés fr (`kw/fr`) sont ceux du libellé fr fautif : pour 48 des 49 racines 95B, ils contiennent le nom du libellé fr fautif (ex. 95B(HERO & LEANDER)|Ino, alors que 95B(HERO & LEANDER)1 a Héro, Léandre) ; ceux de 25F72(SQUID) (Gaia, Persès, Titans, Uranus, apothéose, cosmogonie…) relèvent de la mythologie de Persès, non des mollusques ; ceux de 11H(JOHN)4 (air, eau, dieu de fleuve…) relèvent de 97HH9. L'index fr par mots-clés est donc faux pour ces notations ; le champ `mots_cles` de chaque entrée permet de le contrôler. Le défaut des racines 95B est partagé par d'autres langues (de, fi, it pour 95B(HERO & LEANDER) et 95B(POLYXENA), par exemple) : le registre n'inventorie que fr et en ; les autres langues ne sont citées qu'à titre de comparaison.

## 8. Ce qui n'a pas pu être classé sûrement, et limites

- **Les 13 `F-TYPE-DISJOINT` (anomalie_suspectee, non_verifiee)** sont des signalements automatiques, non relus ; plusieurs seront sans doute des défauts de même mécanisme que F-DECALAGE (écart de rang 78/79, copie du frère), d'autres des variantes de formulation.
- **Origine du libellé de 25F72(SQUID)** : le libellé fr et le libellé de ne se retrouvent sur aucune autre notation ; E-4 dit qu'il « appartient à une autre notation » : le fait que le libellé est étranger à la notation est confirmé, la notation d'origine ne l'est pas (les kw fr désignent le sous-arbre de 91B133).
- **11H(LUKE)52** est classée `divergence_semantique` (E-9) bien que cinq langues sur cinq soient alignées sur l'anglais : l'isolement du fr est un indice d'erreur de traduction, non une preuve, puisque la lecture fr est une scène valide. La catégorie bascule en `erreur_de_traduction` si l'orchestrateur décide que l'isolement suffit ; le critère de l'arbre (§ 3, point 3) est pour cela volontairement strict.
- **71N1342** : l'omission de « serviteur » est établie par sept langues ; l'indice biblique (2 R 8,4-6 : le roi parle avec le serviteur Guéhazi) vient de la connaissance du récit et n'a pas été relu dans une édition ; il ne sert pas à la classification.
- **Danaïdes (unité 2f8c4d84)** : la notation concernée est 95B(COMAETHO) (seule notation dont le libellé fr est exactement « (histoire des) Danaïdes »). L'unité elle-même n'a pas été ouverte (fichiers du banc interdits) ; le lien unité-notation est une déduction.
- **Autres langues** : seules les comparaisons ponctuelles de `autres_langues` ont été faites ; les défauts propres à une autre langue (ex. fi « (story of) the Danaids » pour 95B(COMAETHO), resté en anglais) ne sont pas inventoriés.
- **Exhaustivité** : le registre n'est pas exhaustif. Il contient les errata, leurs familles de même mécanisme (détecteurs structurels exhaustifs sur les fichiers en et fr) et quelques contrôles de clés. Les divergences sémantiques fines (une seule entrée) ne sont détectées que si on les trouve ; voir `ETUDE_DIVERGENCES.md`.
- **Effet sur nos traitements** : seul ce que disent les errata est donné comme décidé (E-7, E-8, E-9, E-10). Pour les entrées de l'extension, le champ dit « par extension : décision non prise ». Le comportement de nos chargeurs en cas de clé dupliquée n'a pas été vérifié.
- Les fichiers de libellés des autres langues contiennent 5 lignes sans `|` (nl : `txt_nl_4.txt` l. 259 ; pl : `txt_pl_4.txt` l. 259, `txt_pl_5_6_7_8.txt` l. 6883, `txt_pl_9.txt` l. 9264 ; zh : `txt_zh_9.txt` l. 9264). Elles sont ignorées pour la comparaison inter-langues (pour en et fr, une telle ligne ferait échouer la lecture : il n'y en a aucune) ; non inventoriées comme anomalies.

## 9. Reproduction et contrôle

```
export LANG=C.UTF-8 LC_ALL=C.UTF-8
python3 -I scripts/construire_registre.py <dossier_sortie>   # reconstruit registre.jsonl et corrections_proposees.jsonl
python3 -I scripts/verifier_registre.py .                    # relit chaque ligne citée, valide les schémas, 0 erreur attendue
python3 -I scripts/etude_divergences.py . etude              # étude (échantillon par hachage, graine fixe)
python3 -I scripts/bilan_relecture.py etude
```
Le langage des scripts est Python : ce sont des scripts de recherche à usage unique, indépendants du moteur (expérimentation et contrôle indépendant des données ; justification au sens de `docs/ARCHITECTURE_LANGAGES.md`, § 5). Aucun composant du moteur n'est ajouté.

## 10. Règles de versionnement

Semver : **majeur** si le schéma change de façon incompatible ; **mineur** si des entrées s'ajoutent ou changent de catégorie ; **correctif** pour une coquille de texte. Un `id` n'est jamais réutilisé ni renuméroté ; une entrée n'est jamais effacée (elle sera marquée retirée dans un champ à introduire au schéma 1.1 si le cas se présente) ; tout changement de catégorie, de statut de vérification ou de texte est consigné dans `CHANGEMENTS.md`. `SHA256SUMS.txt` est régénéré à chaque version.
