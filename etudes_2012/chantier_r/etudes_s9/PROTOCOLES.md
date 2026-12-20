# Études du § 9 (20/12) : protocoles fixés avant toute exécution

Orchestrateur, 20/12. Cadre : arbitrages du 20/12, § 9 (« Poursuivre les études sur l'aspect, la désignation
conventionnelle et l'accomplissement des événements. Le prototype narratif reste limité à une vingtaine d'épisodes,
avec variantes, versions et sources explicites. Aucun enrichissement massif avant mesure d'utilité. Ne pas présumer un
accomplissement à partir du seul nom d'un épisode. ») ; registre § XIII : Q-R5, Q-R6, Q-R13 (b), Q-R14 ;
docs/CHANTIER_R.md § 4.3 et § 5. Aucune étude ne change le défaut du moteur. Aucun accès au banc scellé ni au jeu
indépendant. Les mesures défavorables sont publiées.

## E1. Désignation conventionnelle et accomplissement présumé (Q-R5)

- **Question.** Où la sortie de figure appuie-t-elle un code sur un nom d'épisode (nom compilé en type d'événement :
  « le Sacrifice d'Isaac » → `type(e, sacrifice)`, règle de `paires.pl` signalée par l'audit R1A) ou sur une hyperonymie
  d'accomplissement (sacrifice ⊑ kill, WordNet) sans que le texte affirme l'accomplissement ?
- **Corpus.** Banc R de développement (`cas_developpement.jsonl`, `cas_v1_1_developpement.jsonl`, branche
  `donnees/banc-graphes`, `etudes_1812/chantier_recits/banc/`) et sondes de développement de l'audit R1A. Moteur :
  commit de tête de la branche du chantier R, raisonneur noyau, budget 300000, genre description.
- **Relevé.** Pour chaque code ≥ conditionnel : la preuve passe-t-elle par (i) un nom d'épisode compilé en type
  d'événement, (ii) une hyperonymie dont le terme général est un verbe d'accomplissement (tuer, mourir, détruire,
  vaincre… ; liste fermée écrite avant le relevé), (iii) les deux, (iv) ni l'un ni l'autre. Classement mécanique, d'après
  la preuve sérialisée. Pour (i)-(iii) : le jugement de développement du banc s'il existe (exact, généralisation, faux),
  et un jugement à l'aveugle par deux annotateurs (le texte affirme-t-il l'accomplissement : oui / non / indéterminé).
- **Sortie.** Comptes par classe, par code et par cas ; exemples ; options de correction avec leur coût estimé (aucune
  appliquée). Aucun seuil.

## E2. Aspect : passé narratif sans ancrage visuel (Q-R13 (b))

- **Question.** Quel est le coût en rappel, et le gain en codes parasites, de rendre `non_ancre`, dans une description,
  une proposition au passé fini (passé simple, imparfait, passé composé, plus-que-parfait ; simple past, past perfect)
  qui n'est pas rattachée à l'image (même définition de l'ancrage que l'ancrage requis du § 4.1, appliquée aux seules
  propositions au passé fini) ?
- **Mise en œuvre.** Option expérimentale, désactivée par défaut, dans le lecteur ; sortie par défaut identique à
  l'octet (test). Revue ciblée seulement si l'option devient un défaut (hors de cette étude).
- **Corpus et mesure.** Banc R de développement, X1 et X2 avec et sans l'option ; sondes ; X-desc. Perte = tout code
  `exact` ou `generalisation` perdu, avec la cause. Rapport sans changement du défaut.

## E3. Iconographie et prototype narratif (Q-R14, X-ic, puis Q-R6, N)

- **Liste d'épisodes (figée sans le banc).** 20 épisodes : 12 bibliques (divisions 71, 73) et 8 de la mythologie
  classique tirés d'Ovide, *Métamorphoses* (division 9). Règle : rang par nombre d'éléments Wikidata de l'extrait v2
  (`/home/user/donnees/ressources/wikidata_iconclass_2012/extrait_v2_2026-12-20.jsonl`) dont P1257 est la notation ou
  une notation qui la prolonge ; on prend dans l'ordre, en écartant une notation qui en prolonge une déjà prise, et un
  épisode dont la source n'est pas un texte de la Bible ou des *Métamorphoses*. Égalité : ordre des notations.
- **Sources (versions explicites, licence par épisode).** Bible : Louis Segond 1910 (fr) et King James Version (en),
  domaine public ; *Métamorphoses* : texte latin (domaine public), une traduction française du domaine public et une
  traduction anglaise ; pour Perseus, licence CC BY-SA notée et modifications déclarées. Référence exacte des passages.
- **X-ic.** Les faits d'`iconographie(E)` sont les assertions atomiques du libellé Iconclass de la notation et de ses
  sous-notations directes (anglais), découpées avant la confrontation. Chaque fait est confronté au passage source par
  deux annotateurs à l'aveugle (appuyé / non appuyé / contredit / indéterminé), adjudication des désaccords. Publié :
  proportion de faits sans appui textuel, par épisode et au total, avec IC de Wilson ; aucun seuil.
- **N (prototype).** Pour chaque épisode et chaque version de source : faits `recit(E, V)` (participants, événements,
  rôles, ordre, accomplissement seulement s'il est dit), statut `connaissance_non_attestee` (pas de relecteur humain,
  F-1 du 17/12), avec le passage source de chaque fait. Données sous `/home/user/donnees/ressources/n_prototype/`.
  Aucun lien avec le moteur dans cette étude ; aucune extension au-delà des 20 épisodes avant une mesure d'utilité,
  dont le protocole sera écrit à part.
