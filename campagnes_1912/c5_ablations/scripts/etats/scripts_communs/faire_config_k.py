"""Écrit la configuration K adaptée de l'état : celle du code de l'état (oedipamaas/k/configs/iconclass_04.pl du worktree), avec les seules
substitutions faites pour /home/user/donnees/k/iconclass_04_aat202612 (lues dans son manifeste.pl du 17/12) :
  k_nomme, ressource(aat), licence(aat), chemins_ressource de l'AAT et des graines, empreintes déclarées de l'AAT et des graines,
  graines_fichier, aat_zip, aat_version, redaction_fichier (le nom du fichier de configuration).
    python3 -I faire_config_k.py WORKTREE DOSSIER_GRAINES SORTIE_CONFIG.pl
Toute substitution qui ne trouve pas sa cible est une erreur (aucun repli)."""
import sys, re, os
wt, graines, sortie = sys.argv[1:4]
src = open(os.path.join(wt, 'oedipamaas/k/configs/iconclass_04.pl'), encoding='utf-8').read()
sha_graines = open(os.path.join(graines, 'graines.pl.sha256')).read().split()[0]
AAT = '/home/user/donnees/ressources/aat_getty_202612'
def sub(pat, rep, s, flags=0):
    n = len(re.findall(pat, s, flags))
    if n != 1:
        raise SystemExit('substitution %r : %d occurrence(s) au lieu de 1' % (pat, n))
    return re.sub(pat, lambda m: rep, s, flags=flags)
s = src
s = sub(r"k_nomme\(k_iconclass_0_4,", "k_nomme(k_iconclass_0_4_aat202612,", s)
s = sub(r"^ressource\(aat,.*$", "ressource(aat, 'SPARQL data.getty.edu/vocab, extraction du 2026-12-17, modèle Linked Art converti', 'CC0 1.0 (Getty Vocabularies)', thesaurus, 'https://data.getty.edu/vocab/sparql (point SPARQL officiel du Getty ; doc https://data.getty.edu/vocabularies/docs mise à jour 2026-12-03, données sous CC0) ; extraction et conversion par donnees/ressources/aat_getty_202612/outils ; remplacement de explicit.zip', '2026-12-17').", s, re.M)
s = sub(r"^licence\(aat,.*$", "licence(aat, 'CC0 1.0 (Getty Vocabularies)', non, non, permise).", s, re.M)
s = sub(r"^config\(chemins_ressource, r\(aat,.*$", "config(chemins_ressource, r(aat, '%s'))." % AAT, s, re.M)
s = sub(r"^config\(chemins_ressource, r\(graines_iconclass,.*$", "config(chemins_ressource, r(graines_iconclass, '%s'))." % graines, s, re.M)
s = sub(r"^config\(empreinte_declaree, d\('/home/user/donnees/ressources/aat/explicit.zip',.*$",
        "config(empreinte_declaree, d('%s/explicit_getty202612.zip', '62659e79d81635a8506cb6c8eb4b5b73e46c9d5c3bd442064f0cbbcaf3e4b940'))." % AAT, s, re.M)
s = sub(r"^config\(empreinte_declaree, d\('/home/user/donnees/k/iconclass_04/graines/graines.pl',.*$",
        "config(empreinte_declaree, d('%s/graines.pl', '%s'))." % (graines, sha_graines), s, re.M)
s = sub(r"^config\(graines_fichier,.*$", "config(graines_fichier, '%s/graines.pl')." % graines, s, re.M)
s = sub(r"^config\(aat_zip,.*$", "config(aat_zip, '%s/explicit_getty202612.zip')." % AAT, s, re.M)
s = sub(r"^config\(aat_version,.*$", "config(aat_version, 'SPARQL data.getty.edu/vocab, extraction du 2026-12-17, modèle Linked Art converti').", s, re.M)
s = sub(r"config\(redaction_fichier, 'configs/iconclass_04.pl'\)", "config(redaction_fichier, 'iconclass_04_aat202612.pl')", s)
s = "% CONFIGURATION ADAPTÉE (campagne c5 du 19/12) : copie de oedipamaas/k/configs/iconclass_04.pl de l'état, avec les substitutions de faire_config_k.py\n% (AAT : extraction Getty du 17/12 ; graines : celles de la base de l'état). Rien d'autre ne change.\n" + s
open(sortie, 'w', encoding='utf-8').write(s)
print('écrit', sortie, 'graines sha256', sha_graines)
