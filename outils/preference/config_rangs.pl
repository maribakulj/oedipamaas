% La configuration de l'index des rangs de sens (outils/preference/construire_rangs.pl ; docs/POLITIQUE_PREFERENCE.md, § 7.7).
% Les ressources sont lues hors de la base ; chaque fichier lu a son empreinte DÉCLARÉE ici, comparée à celle des octets lus (flux.pl) :
% un fichier qui diffère, ou non déclaré, arrête la construction. Les trois fichiers data.noun, data.verb et data.adj sont ceux des configurations
% de K (configs/iconclass_04.pl) ; data.adv et index.sense sont épinglés ici (WordNet 3.0 n'a pas de manifeste ; sha256 calculés le
% 14/12/2026 sur la copie locale, WordNet-3.0.tar.gz de /home/user/donnees). Les empreintes des fichiers de DBnary sont celles de
% /home/user/donnees/ressources/dbnary/MANIFESTE.json (outils/ressources/manifeste.py), que la construction recompare.
config(dbnary_dossier, '/home/user/donnees/ressources/dbnary').
config(dbnary_version, 'extraction du dump Wiktionnaire fr 20261101 (fichiers du 11/11/2026)').
config(dbnary_telechargement, '2026-11-28').
config(dbnary_ontolex, 'fr_dbnary_ontolex.ttl.bz2').
config(dbnary_lime, 'fr_dbnary_lime.ttl.bz2').
config(wordnet_version, '3.0').
config(wordnet_dossier, '/home/user/donnees/WordNet-3.0/dict').
config(wordnet_fichiers, [f(n, 'data.noun'), f(v, 'data.verb'), f(a, 'data.adj'), f(r, 'data.adv')]).
config(wordnet_index_sense, 'index.sense').
config(empreinte_declaree, d('/home/user/donnees/WordNet-3.0/dict/data.noun', '489f145e0f68877c0be5bd0eb4117adaaac52f38f6204eb8d85dbe2158b614cc')).
config(empreinte_declaree, d('/home/user/donnees/WordNet-3.0/dict/data.verb', '7fff397e93b4fb152fdaee116747cf1c40d7badedccb4b63f5503e8e962d9102')).
config(empreinte_declaree, d('/home/user/donnees/WordNet-3.0/dict/data.adj', 'f24b635368be441501c9b8001e9271fd3b30b203f00d91e332979e6f8fe35646')).
config(empreinte_declaree, d('/home/user/donnees/WordNet-3.0/dict/data.adv', 'e66dbbda0e0359e41b7f225bff71dd0c263dc7c66c1b61abc9ba334973d92979')).
config(empreinte_declaree, d('/home/user/donnees/WordNet-3.0/dict/index.sense', '68b3a468cddfd8e92134b9b0624339a02a1b837159243c297c5f138a3d618392')).
config(empreinte_declaree, d('/home/user/donnees/ressources/dbnary/fr_dbnary_ontolex.ttl.bz2', '405ede1470335cc53c623604e98a015c80b6e06b6a5fb5c7429d1368cbe31278')).
config(empreinte_declaree, d('/home/user/donnees/ressources/dbnary/fr_dbnary_lime.ttl.bz2', 'd8a7a058ca65c42f9d864e3274243f64a3e5ed5259c7a7163558993b0bb9af8b')).
