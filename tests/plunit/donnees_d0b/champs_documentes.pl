% Source unique du critère A2 amendé de D0-b (DECISIONS.md, A2-D0b) : les champs que les protocoles postérieurs à la référence figée (1.4) AJOUTENT
% aux lignes du chemin historique, tels que la documentation les écrit. Cette liste est recopiée des documents, JAMAIS d'une sortie du moteur ni du
% schéma du validateur (socle/protocole.pl) : un champ que le code et le validateur ajouteraient sans l'écrire ici fait échouer A2. Un champ n'entre
% ici qu'avec le document qui le définit.
%
% protocole_couvert(V) : la version du protocole jusqu'à laquelle la liste a été relue. Si la version en vigueur avance, A2 échoue tant que la liste
% n'est pas relue.
%
% champ_documente(Introduit, Chemin, ValeurHistorique, Document, Ecriture) :
%   Introduit          la version du protocole qui ajoute le champ ;
%   Chemin             'versions/Nom' ;
%   ValeurHistorique   la valeur que la documentation fixe pour le chemin historique (tel que JSON la relit : null, ou une chaîne) ;
%   Document, Ecriture un document du dépôt et un extrait qu'il doit contenir (contrôlé par le test).
%
% Ne figurent pas ici, parce que la documentation les dit absents du chemin historique ou écrits par un autre outil : lecture et
% versions.marqueurs_recit (1.5), versions.rangs (1.7, fusion des deux passes), declarations et figure (1.4). Les champs par code et par preuve de la
% 1.7 et de la 1.9 (rang, temoins, type_preuve, sans_lien_lexical) non plus : A2 compare `codes` entier à la référence.
:- encoding(utf8).

protocole_couvert("1.11").      % ni la 1.10 ni la 1.11 n'ajoutent rien aux lignes du chemin historique (versions.politique y reste null, aucune preuve)

champ_documente("1.7", 'versions/k_rangs', null,
                'docs/USAGES_SORTIE.md', "`versions.k_rangs` (`\"publies\"` ou\n`\"absents\"` ; `null` avec la référence historique").
champ_documente("1.8", 'versions/second_rang', "sans_objet",
                'docs/USAGES_SORTIE.md', "pas de K compilé (adaptateur historique, référence historique)").
champ_documente("1.9", 'versions/politique', null,
                'docs/INTEGRATION_NOYAU.md', "`versions.politique` (lignes et manifeste)").
champ_documente("1.9", 'versions/politique', null,
                'docs/INTEGRATION_NOYAU.md', "`null` pour la\n  référence historique").
