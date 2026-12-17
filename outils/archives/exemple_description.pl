/*  Exemple de fichier de description d'une campagne, pour outils/archives/archiver_campagne.pl :

        swipl outils/archives/archiver_campagne.pl -- outils/archives/exemple_description.pl RACINE_SOURCE campagnes/exemple_2026-12-16

    Le format complet est dans le commentaire d'en-tête de archives_construction.pl. Les chemins sont ceux des fichiers sous
    RACINE_SOURCE (relatifs, ou absolus sous elle) ; les noms et les valeurs ci-dessous sont des exemples, ils ne désignent aucune
    campagne réelle. Les rôles exigés sont les dix de docs/ARCHIVAGE_CAMPAGNES.md, § 2 : chacun a des fichiers ou un
    sans_objet ; moteur est tenu par moteur/2 ou moteur/3, ressources par ressource/5.  */

identifiant('exemple_2026-12-16').
date('2026-12-16').
objet("Exemple : mesure d'un moteur sur un échantillon de descriptions").
protocole('docs/EXEMPLE_PROTOCOLE.md', '0123456789abcdef0123456789abcdef01234567').

% le commit du moteur (40 caractères), les variables d'environnement qui changent la sortie, la branche (facultative)
moteur('0123456789abcdef0123456789abcdef01234567',
       ['OEDIPAMAAS_DELAI' = 30, 'OEDIPAMAAS_BUDGET' = 5000],
       'claude/exemple').

% les versions des ressources : empreinte et manifeste, jamais la ressource tierce elle-même
ressource('Iconclass', '2025-01', 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa', 'CC0', true).
ressource('DBnary', '20250101', 'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb', 'CC BY-SA',
          false("regénérer avec outils/ressources/telecharger_dbnary.sh")).

% les fichiers : fichier(Chemin, Role, Licence) ou fichier(Chemin, Role, Licence, [sha256(Hex)])
fichier('population/unites.txt', population, 'CC0').
fichier('echantillon/tirage.txt', echantillon, 'CC0').
fichier('echantillon/tirer.pl', echantillon, 'CC0').
fichier('consignes/guide.md', consignes, 'CC0').
fichier('annotations/annotateur_1.jsonl', annotations, 'CC0').
fichier('annotations/annotateur_2.jsonl', annotations, 'CC0').
% avec le SHA-256 attendu, le fichier est refusé s'il ne le porte pas :
%   fichier('resultats/sorties_moteur.jsonl', resultats_bruts, 'CC0', [sha256('<64 chiffres hexadécimaux>')]).
fichier('resultats/sorties_moteur.jsonl', resultats_bruts, 'CC0').
fichier('mesures/chiffres.json', mesures, 'CC0').
fichier('scripts/calculer.pl', scripts, 'CC0').

% un rôle sans objet se déclare, avec sa raison
sans_objet(adjudications, "aucun désaccord à arbitrer dans cette campagne").

% un fichier qui ne part pas (PDF ou texte tiers, copie de ressource de licence non vérifiée) : son empreinte, son motif et la
% recette pour le retrouver vont dans le manifeste
exclu('sources/article_tiers.pdf', "PDF tiers, licence non vérifiée", "télécharger depuis la page de l'éditeur ; contrôler l'empreinte").
