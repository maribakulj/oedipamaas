# Complément du 20/12/2026 : descriptions visuelles, quasi-doublons, réservoir v2, protocole 0.2, paquet de qualification

Rôle : `researcher` (Sonnet 5.5). **Rien n'a été annoté. Rien du côté qualification n'a été ouvert. Le dépôt n'a pas été modifié ; rien n'a été commité.** Le LISEZMOI.md du 19/12 est inchangé (réservoir v1 intact).

| chemin | rôle | archivable (hors branche de code, hors textes tiers) |
|---|---|---|
| `PROTOCOLE_SEL.md` | version **0.2** (décisions du 20/12) ; `PROTOCOLE_SEL_v0.1.md` : l'ancienne, intacte | oui |
| `MANIFESTE_2012.json` | sources retenues et écartées, licences lues, vérifications | oui |
| `brut_2012/` | 4 téléchargements bruts, un dossier neuf chacun, avec `MANIFESTE.json` (licence lue, URL, date, SHA-256) | **non** (textes tiers) ; les `MANIFESTE.json` oui |
| `corpus_extrait_2012/` | descriptions visuelles éligibles par source ; `rapport_extraction.json` | **non** ; le rapport oui |
| `corpus_extrait_2012_essai1_abandonne/`, `reservoir_v2_essai1_abandonne/` | essais abandonnés, avec `NOTE.txt` | **non** (textes tiers) ; les notes oui |
| `reservoir_v2/` | `reservoir_v2.jsonl` (10 003 textes) ; `reservoir_v2_ids.tsv` (identifiants, strates, licence et statut d'archivage par texte, empreintes) ; `rapport_tirage_v2.json` ; `comptes_strates_v2.json` ; `refus_v2.tsv` ; `exclus_du_pool_v2.tsv` ; `verification_quasi_doublons_v2*.json/.tsv` ; `reproduction_mesure_v1_19_12.json` ; `MANIFESTE_RESERVOIR_V2.json` | `reservoir_v2.jsonl` **non** ; le reste oui |
| `paquet_qualification/` | paquet pour l'agent isolé (**non exécuté**) ; voir `LISEZMOI_PAQUET.md` | oui (le sous-dossier `cote_developpement/` ne se transmet pas à l'agent) |
| `scripts/` (nouveaux) | `telecharger_2012.py`, `extraire_corpus_2012.py`, `regle_quasi_doublons.py`, `tirer_reservoir_v2.py`, `verifier_quasi_doublons_v2.py`, `comptes_strates_v2.py`, `ecrire_manifestes_2012.py` (Python 3, `python3 -I`, justification du langage en en-tête) | oui |
| `SHA256SUMS_2012` | somme de contrôle des fichiers de ce complément | oui |

## Reproduire (dossiers de sortie neufs)

    python3 -I scripts/telecharger_2012.py aic_dump|smithsonian|palissy|merimee brut_2012/NOM_20261220
    python3 -I scripts/extraire_corpus_2012.py brut_2012 corpus_extrait_2012
    python3 -I scripts/tirer_reservoir_v2.py corpus_extrait corpus_extrait_2012 exclusion/collecte_20261219 pilote/etape1_textes/pilote_textes_ids.tsv reservoir_v2
    python3 -I scripts/verifier_quasi_doublons_v2.py reservoir_v2/reservoir_v2.jsonl reservoir/reservoir.jsonl reservoir_v2/verification_quasi_doublons_v2.json
    python3 -I scripts/comptes_strates_v2.py reservoir_v2/reservoir_v2_ids.tsv reservoir_v2/comptes_strates_v2.json
    python3 -I scripts/ecrire_manifestes_2012.py .

## Écarts et réserves

- Les ressources sont sous `sel_jeu/brut_2012/` (consigne de la tâche), non sous `/home/user/donnees/ressources/`.
- `data.gouv.fr` est injoignable par `curl` depuis la session ; la licence de Palissy a été lue par l'outil de lecture de pages (le fichier est pris sur l'URL de ressource que ce jeu déclare, taille identique).
- Les pages `si.edu/openaccess/faq` et `api.artic.edu/docs/` n'ont pas pu être lues (HTTP 403) ; `artic.edu/terms` l'a été.
- Genre déclaré par le champ, non établi texte par texte ; un échantillon de sept textes par source a été lu pour contrôle.
- Le réservoir v2 contient 7 584 des 8 000 textes du v1 ; 416 sont remplacés (quasi-doublons) ; les 60 textes du pilote sont conservés.
- `SHA256SUMS` (19/12) liste l'ancien `PROTOCOLE_SEL.md` : son empreinte n'est plus valide pour ce nom (la 0.2 l'a remplacé) ; l'ancienne version est `PROTOCOLE_SEL_v0.1.md`, empreinte inchangée (`233b4faf…`) ; `SHA256SUMS_2012` couvre le complément.
