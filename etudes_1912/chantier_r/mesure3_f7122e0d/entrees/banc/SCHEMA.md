# SCHEMA du banc de cas (chantier R, phase R1-C, version 1.1)

**Versions.** `cas.jsonl` est la version 1.0, gelée (ne pas la modifier). `cas_v1_1.jsonl` est la version 1.1 : les 126 lignes de la v1.0, corrigées ou complétées, plus 16 lignes de la famille F7. `DELTA_V1_1.jsonl` liste chaque élément nouveau ou modifié (une ligne JSON par élément : `ligne`, `assertion`, `nature`, `detail`). Les natures sont : `nouvelle` (assertion), `retirée` (assertion), `description modifiée`, `extrait corrigé`, `ligne nouvelle`.

Fichier : `cas_v1_1.jsonl` (idem `cas.jsonl`), une ligne JSON par couple (cas, langue). Pas d'étiquette de référence : les cas sont rédigés pour être annotés plus tard (phase R2) par des annotateurs indépendants. L'auteur des cas n'a lu ni le code du moteur, ni les docs d'architecture, ni les bancs existants, et n'a lancé aucune mesure.

## Vocabulaire

- **groupe** : un sujet narratif (ou une œuvre-type). Unité de la partition développement / scellé (voir `PLAN.md`). Un groupe peut contenir plusieurs cas, quand deux cas portent sur le même récit : c'est le cas de `abraham-fils` (Gn 22 interrompu ; identité du fils), [groupe scellé] et `fils-prodigue` (retour ; scène de taverne). Ces trois groupes ne doivent donc jamais être séparés par la partition.
- **cas** : une situation à juger, avec un identifiant unique (`<slug>-<famille principale>`). Chaque cas existe en deux lignes, `fr` et `en`, qui sont des traductions fidèles l'une de l'autre.
- **famille principale** (une seule par cas) et **familles** (principale incluse, éventuellement des familles secondaires) :
  - F1 : désignation narrative d'un épisode dont l'événement nommé est accompli ;
  - F2 : événement interrompu, tenté, empêché ou substitué ;
  - F3 : participants implicites (le titre ne nomme pas des participants que le récit impose) ;
  - F4 : variantes de récits (deux traditions ou textes divergent sur un fait) ;
  - F5 : titre métaphorique, allégorique ou ironique, dont la lecture littérale est fausse ;
  - F6 : écart entre le sujet documentaire déclaré et le contenu figuré ;
  - F7 (v1.1) : identification d'un individu par l'image elle-même (titulus lisible, phylactère, nimbe portant un nom, cartouche). Sur les huit cas F7, quatre (`monnaie-dictateur-F7`, `[groupe scellé]`, `[groupe scellé]`, `[groupe scellé]`) ont une inscription qui contredit le titre ou le sujet déclaré ; ces quatre portent la famille secondaire F6.

## Champs d'une ligne

| Champ | Type | Contenu |
|---|---|---|
| `id` | chaîne | `<cas>.<langue>`, unique |
| `groupe` | chaîne | slug du groupe, identique en `fr` et `en` |
| `cas` | chaîne | identifiant du cas, identique en `fr` et `en` |
| `famille_principale` | `F1`..`F7` | identique en `fr` et `en` |
| `familles` | liste | familles concernées, `famille_principale` incluse |
| `langue` | `fr` ou `en` | langue de la ligne |
| `titre` | liste de chaînes | titre déclaré, ou variantes conventionnelles du titre |
| `sujet_declare` | chaîne | sujet documentaire tel qu'un catalogue l'écrirait |
| `description_figuree` | chaîne | de une à trois phrases, rédigées par l'auteur (texte original, CC0), qui décrivent ce que l'image montre au niveau préiconographique ou iconographique ; elle s'accorde avec le titre ou s'en écarte selon le cas |
| `recit_de_reference` | objet | `reference` (livre, chapitre, verset ou œuvre, chant, vers), `extraits` (liste), `variantes_du_recit` (chaîne), `statut_source` (`libre`) |
| `recit_de_reference.extraits[]` | objet | `langue`, `localisation`, `texte`, `edition`, `url`, `licence`, et si le texte a été retouché `traitement_du_texte` (appels de note supprimés, coupures OCR rétablies) |
| `assertions` | liste de `{id, texte}` (+ `retiree` éventuel) | énoncés atomiques (a1, a2, ...), **sans aucune étiquette de vérité ni de niveau** ; de 8 à 10 en v1.0, de 8 à 13 assertions actives en v1.1 ; les mêmes ids et le même ordre en `fr` et `en`. Une assertion jamais renumérotée : si elle est retirée en v1.1, elle reste dans le fichier avec la clé `retiree` (raison) et ne doit plus être annotée ; les nouvelles assertions reçoivent les numéros qui suivent le dernier id existant du cas |
| `notes_auteur` | chaîne | pourquoi le cas existe et quelle difficulté il vise |
| `version` | chaîne (facultatif) | `"1.1"` sur toute ligne modifiée ou nouvelle de la v1.1 ; absent des lignes reprises telles quelles de la v1.0 |
| `modifications` | chaîne (facultatif) | présent avec `version` : ce qui a changé dans la ligne (assertions ajoutées ou retirées, description ou extrait corrigé), dans la langue de la ligne |
| `note_traduction` | chaîne (facultatif) | présent seulement quand un titre conventionnel est propre à une langue (cas `[groupe scellé]`, `navire-etat-F5` : le nombre de variantes de titre diffère alors entre `fr` et `en`) |

## Conventions de rédaction

- Les extraits de source sont identiques en `fr` et `en` (une même liste d'extraits, rangés par langue d'abord). Quand une édition libre existe en français (Bible Segond, Sainte Bible libre), l'extrait français est fourni ; pour les autres sources, l'extrait est anglais seulement (édition libre disponible), et la ligne française le cite tel quel. `localisation` est un libellé de citation en français dans les deux lignes.
- Chaque assertion s'adresse à un seul niveau, et l'indique dans sa formulation : « Dans <récit>, … » (connaissance interne au récit), « Dans l'image décrite, … » (situation figurée), « Le titre … » / « Le sujet déclaré … » (désignation ou assertion documentaire), ou une identification d'individu. Aucune assertion n'est étiquetée ; l'auteur ne livre ni réponse ni niveau.
- Plusieurs assertions ne sont déterminables ni par la description ni par le titre (monde ouvert : un élément non décrit n'est pas pour autant absent). D'autres sont volontairement des pièges : transfert du récit vers l'image, du titre vers la figuration, lecture littérale d'une métaphore, nom absent du texte de référence, variante de récit prise pour fait unique.
- **Assertions de la v1.1 sur la désignation et la lecture littérale.** Pour chaque cas des familles F1, F2, F3, F6, deux assertions sont ajoutées : une désignation de récit (« Le titre « X » désigne, par convention, l'épisode raconté en <référence>. ») et une lecture compositionnelle (« Le titre « X », lu à la lettre, dit que … » ou « … ne dit pas / ne mentionne pas … »). Pour les cas de la famille F4, une ou deux assertions narratives ne nomment aucun texte (« Dans le récit, … ») : leur valeur dépend de la tradition retenue.
- **Cas F7.** La description cite en capitales l'inscription lisible (« EGO SVM QVI SVM », « CAESAR DICT PERPETVO »…) ; les assertions la reprennent (lecture de l'inscription, sens latin, rattachement au récit, identification de l'individu, pièges de transfert). L'auteur ne dit pas laquelle des deux identifications, titre ou inscription, l'emporte dans les quatre cas où ils divergent.
- Les descriptions sont des compositions de l'auteur (œuvres-types). Quelques titres reprennent la forme conventionnelle d'œuvres réelles (Géricault, Magritte, Bruegel, Caravaggio, Rubens) uniquement pour le titre ; la description ne recopie aucune notice.

## À ne pas transmettre aux annotateurs

`notes_auteur` donne la difficulté visée et peut révéler le sens de certaines assertions. `variantes_du_recit` signale des écarts de traditions qui peuvent aussi orienter une réponse. L'orchestrateur décidera de ce qui est communiqué aux annotateurs ; l'auteur recommande de ne donner que `titre`, `sujet_declare`, `description_figuree`, `recit_de_reference.reference` et `extraits`, `assertions`.

## Reproduction et contrôles

Scripts de l'auteur (hors dépôt, dans `/home/user/scratch/researcher_recits_banc/`) : pour la v1.1, `build11.py` (applique les corrections et ajoute F7 ; données dans `v11_data.py` et `f7.py`), `check11.py` (schéma, `retiree`/`version`/`modifications`, non-régression par rapport à la v1.0 : aucune assertion renumérotée ni retextée, compte de F7, désignation et lecture compositionnelle de chaque cas F1/F2/F3/F6, assertions narratives de F4, extraits retrouvés dans les éditions, Platon cherché dans la traduction seule), `gen_docs11.py` ; sortie de contrôle dans `CONTROLE_V1_1.txt`. Pour la v1.0 : `build.py` (assemble le JSONL et reconstruit mécaniquement chaque extrait à partir des éditions téléchargées dans `/home/user/donnees/ressources/recits_banc_*`), `check.py` (schéma, appariement FR/EN, comptes par famille, absence de champ d'étiquette, extraits retrouvés dans les éditions), `gen_docs.py` (SOURCES.md). La sortie de `check.py` est conservée dans `CONTROLE.txt`.

## Comptes

- **Version 1.1** : 68 groupes distincts, 71 cas, 142 lignes (71 `fr` et 71 `en`) ; 1 412 assertions actives et 4 retirées (`a4` d'Isaac et `a1` de navire-etat, en `fr` et en `en`), soit 1 416 au total ; 124 lignes marquées `version: "1.1"` (dont 16 lignes nouvelles F7), 18 lignes de la v1.0 reprises sans changement.
- Familles principales (cas ; groupes) : F1 10 ; F2 11 ; F3 10 ; F4 11 ; F5 10 ; F6 11 ; F7 8.
- Dix cas contiennent une assertion de lecture compositionnelle littéralement vraie mais fausse en substance (liste dans `CONTROLE_V1_1.txt`, hors du JSONL, à ne pas communiquer aux annotateurs).
- **Version 1.0 (gelée, `cas.jsonl`)** : 60 groupes distincts, 63 cas, 126 lignes, 1 044 assertions (522 par langue) ; F1 10 ; F2 11 ; F3 10 ; F4 11 ; F5 10 ; F6 11.
