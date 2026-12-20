"""Tests de causes.py et lire_index.py : petits cas construits à la main d'après les règles écrites du § 10.3 du protocole
(PROTOCOLE_C5_SUIVANTE_RAPPEL.md) et d'après le format de requetes_index.pl. Écrits par l'auteur des scripts : le § 12.1 du protocole
demande des auteurs distincts pour le programme de mesure de la campagne ; ces tests ne le remplacent pas."""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent))
import causes as C
import lire_index as L


def lex(cand, sans, mots, att):
    return {'atome': 'type(v(e_1_1),x)', 'sorte': 'lexical', 'candidats': cand, 'sans_sens': sans, 'mots_candidats': mots, 'atteignant': att}


def test_atome_lecteur_si_aucune_assertion_candidate():                     # règle 3
    assert C.cause_atome(lex(0, 0, 0, 0), 'litterale') == 'lecteur'
    assert C.cause_atome({'atome': 'role(..)', 'sorte': 'role', 'candidats': 0}, 'stricte') == 'lecteur'


def test_lectures_litterale_et_stricte():                                   # règle 2 : un mot sans sens suffit / tous
    a = lex(3, 1, 2, 0)
    assert C.cause_atome(a, 'litterale') == 'lexicalisation'
    assert C.cause_atome(a, 'stricte') == 'connaissances'                   # un mot a un sens, aucun n'atteint le type
    assert C.cause_atome(lex(3, 2, 2, 0), 'stricte') == 'lexicalisation'
    assert C.cause_atome(lex(3, 0, 2, 1), 'litterale') == 'non_attribuee'   # un mot atteint le type, l'atome manque pourtant


def test_ordre_des_regles():
    manque = [lex(0, 0, 0, 0)]
    # règle 0 : non prise en charge et sans requête
    assert C.attribuer('non_prise_en_charge', 'aucune', 'sans_requete', [], 'litterale')[0] == 'hors_portee'
    # non prise en charge AVEC requête : règle 1 (aucune règle n'est inventée pour « hors langage »)
    assert C.attribuer('non_prise_en_charge', "requete('x',type(v(x),a))", 'inconnue', manque, 'litterale')[0] == 'compilation'
    # règle 1 d'abord, mais l'ensemble garde les causes de l'étape 3
    p, e = C.attribuer('partielle', "requete('x',..)", 'inconnue', manque, 'litterale')
    assert p == 'compilation' and e == {'compilation', 'lecteur'}
    # compilee : une seule cause -> elle ; deux causes -> mixte
    assert C.attribuer('compilee', 'q', 'inconnue', manque, 'litterale')[0] == 'lecteur'
    deux = manque + [lex(2, 2, 2, 0)]
    assert C.attribuer('compilee', 'q', 'inconnue', deux, 'litterale')[0] == 'mixte'
    # règle 4 : tous les atomes satisfaits, requête non établie
    sat = [dict(lex(1, 0, 1, 1), satisfait=True)]
    assert C.attribuer('compilee', 'q', 'inconnue', sat, 'litterale')[0] == 'noyau'
    # règle 5 : la requête fermée conclut
    assert C.attribuer('compilee', 'q', 'etablie_sous_hypotheses', [], 'litterale')[0] == 'selection_generation'
    # règle 5 : texte interrompu
    assert C.attribuer('compilee', 'q', 'inconnue', [], 'litterale', texte_interrompu=True)[0] == 'selection_budget_ou_delai'
    # un statut hors de la table : non attribuée, jamais une cause inventée
    assert C.attribuer('compilee', 'q', 'non_certifiee', [], 'litterale')[0] == 'non_attribuee'


def test_comptes_une_omission_mixte_compte_dans_chaque_cause():
    c = C.comptes([('mixte', {'lecteur', 'lexicalisation'}), ('lecteur', {'lecteur'})])
    assert c['premiere_cause'] == {'mixte': 1, 'lecteur': 1}
    assert c['chaque_cause_comptee'] == {'lecteur': 2, 'lexicalisation': 1}


def test_lire_requetes(tmp_path):
    f = tmp_path / 'requetes_index.pl'
    f.write_text(":- module(requetes_index, [requete_compilee/8]).\n"
                 "requete_compilee('25F37(WOODCOCK)', fr, gabarit, requete('25F37(WOODCOCK)',et([type(v(x),bécasse),ou([type(v(x),oiseau)])])), "
                 "requete('25F37(WOODCOCK)',type(v(x),bécasse)), compilee, [], gabarit/1/[[type]]).\n"
                 "requete_compilee('46AA179', fr, classe, aucune, aucune, non_prise_en_charge, [lettres_doublees], classe-aucune).\n"
                 "requete_compilee('46AA179', en, classe, aucune, aucune, non_prise_en_charge, [lettres_doublees], classe-aucune).\n"
                 "requete_compilee('A''B', fr, classe, requete('A''B',type(v(x),'d, e')), aucune, partielle, [non_lie([v(a),v(b)])], c).\n",
                 encoding='utf-8')
    r = L.lire_requetes(f, {('25F37(WOODCOCK)', 'fr'), ('46AA179', 'fr'), ("A'B", 'fr'), ('absent', 'fr')})
    assert set(r) == {('25F37(WOODCOCK)', 'fr'), ('46AA179', 'fr'), ("A'B", 'fr')}
    assert r[('25F37(WOODCOCK)', 'fr')]['statut'] == 'compilee' and r[('25F37(WOODCOCK)', 'fr')]['suffisante'].startswith("requete('25F37")
    assert r[('46AA179', 'fr')]['suffisante'] == 'aucune' and r[('46AA179', 'fr')]['raisons'] == '[lettres_doublees]'
    assert r[("A'B", 'fr')]['suffisante'] == "requete('A''B',type(v(x),'d, e'))"       # virgule dans un atome entre guillemets : un seul argument
    assert C.hors_portee(r[('46AA179', 'fr')]['statut'], r[('46AA179', 'fr')]['suffisante'])
