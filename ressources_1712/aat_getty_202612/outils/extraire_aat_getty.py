#!/usr/bin/env python3
"""Extrait l'AAT par le point SPARQL officiel du Getty (POST https://data.getty.edu/vocab/sparql), par tranches d'identifiants.

Usage (avec -I) :  python3 -I extraire_aat_getty.py <dossier_ressource>
  <dossier_ressource> contient (créé si absent) brut/ (réponses JSON brutes, une par requête), journal_requetes.jsonl,
  et reçoit manifeste_extraction.json à la fin.

Sobriété : une requête à la fois, pause de PAUSE_S secondes entre deux requêtes, tranches de PAS identifiants, en-tête User-Agent
générique. Reprise : une réponse déjà enregistrée et valide n'est pas redemandée. Erreur transitoire (réseau, 5xx, délai) :
NB_ESSAIS essais à délais croissants, puis arrêt. Refus ou limitation (401, 403, 429) : arrêt immédiat, sans insister.

Requêtes (modèle Linked Art / CIDOC-CRM ; crm = http://www.cidoc-crm.org/cidoc-crm/), pour chaque tranche [lo, hi) d'identifiants
(valeur entière de crm:P190_has_symbolic_content du concept) :
  concepts : (concept, identifiant, crm:P2_has_type)   -- les types : concepts, guide terms, facettes, noms de hiérarchie
  aretes   : (concept, skos:broader parent)            -- parents AAT
  termes   : (concept, terme, forme, langue, types du terme, attribution de terme préféré), langues fr et en seulement
  c_aretes, c_termes : dénombrements de contrôle (anti-troncature) ; audit_langues : (langue, suffixe de l'IRI du terme) -> nombre
En plus : total des E55_Type de l'AAT, hors plage, complément par préfixe (E55_Type dont le P190 n'est pas un entier).
"""
import hashlib, json, os, sys, time, datetime, urllib.request, urllib.parse, urllib.error

ENDPOINT = 'https://data.getty.edu/vocab/sparql'
UA = 'acquisition-donnees-ouvertes/1.0 (script d extraction SPARQL, usage de recherche)'
PAUSE_S = 1.0
NB_ESSAIS = 4
DELAIS = [5, 20, 60]
DELAI_REQUETE_S = 240
PAS = 5000
ID_MIN, ID_MAX = 300000000, 300500000      # AAT : identifiants 3xxxxxxxx ; ce qui est au-delà est vérifié vide (hors_plage)
CRM = 'http://www.cidoc-crm.org/cidoc-crm/'
AAT = 'http://vocab.getty.edu/aat/'
# langues retenues : P72_has_language -> étiquette ; fr = 300388306, en = 300388277, en-US = 300387822, en-GB = 300388027, fr-CA = 300419445, fr-FR = 300419444
LANGUES = {'300388306': 'fr', '300419445': 'fr-ca', '300419444': 'fr-fr', '300388277': 'en', '300387822': 'en-us', '300388027': 'en-gb'}
IN_LANGUES = ', '.join('<%s%s>' % (AAT, k) for k in LANGUES)
PREFIXES = ['3000', '3001', '3002', '3003', '3004']

P = 'PREFIX crm: <%s>\nPREFIX rdf: <http://www.w3.org/1999/02/22-rdf-syntax-ns#>\nPREFIX skos: <http://www.w3.org/2004/02/skos/core#>\nPREFIX xsd: <http://www.w3.org/2001/XMLSchema#>\n' % CRM
RANGE = '?c crm:P190_has_symbolic_content ?id . FILTER(?id >= @LO@ && ?id < @HI@ && STRSTARTS(STR(?c), "' + AAT + '3"))'
Q = {
 'concepts': P + 'SELECT ?c ?id ?tc WHERE { ' + RANGE + ' ?c rdf:type crm:E55_Type . OPTIONAL { ?c crm:P2_has_type ?tc } }',
 'aretes': P + 'SELECT ?c ?b WHERE { ' + RANGE + ' ?c skos:broader ?b . FILTER(STRSTARTS(STR(?b), "' + AAT + '3")) }',
 'termes': P + 'SELECT ?c ?t ?form ?lang ?tt ?a WHERE { ' + RANGE + ' ?c crm:P1_is_identified_by ?t . '
              '?t rdf:type crm:E33_E41_Linguistic_Appellation . ?t crm:P190_has_symbolic_content ?form . ?t crm:P72_has_language ?lang . '
              'FILTER(?lang IN (' + IN_LANGUES + ')) OPTIONAL { ?t crm:P2_has_type ?tt } OPTIONAL { ?t crm:P140i_was_attributed_by ?a } }',
 'c_aretes': P + 'SELECT (COUNT(*) AS ?n) WHERE { ' + RANGE + ' ?c skos:broader ?b . FILTER(STRSTARTS(STR(?b), "' + AAT + '3")) }',
 'c_termes': P + 'SELECT (COUNT(*) AS ?n) WHERE { ' + RANGE + ' ?c crm:P1_is_identified_by ?t . '
              '?t rdf:type crm:E33_E41_Linguistic_Appellation . ?t crm:P190_has_symbolic_content ?form . ?t crm:P72_has_language ?lang . '
              'FILTER(?lang IN (' + IN_LANGUES + ')) }',
 'audit_langues': P + 'SELECT ?lang ?suf (COUNT(*) AS ?n) WHERE { ' + RANGE + ' ?c crm:P1_is_identified_by ?t . '
              '?t rdf:type crm:E33_E41_Linguistic_Appellation . OPTIONAL { ?t crm:P72_has_language ?lang } '
              'BIND(REPLACE(STRAFTER(STR(?t), "/term/"), "^[0-9]+-?", "") AS ?suf) } GROUP BY ?lang ?suf',
}
Q_TOTAL = P + 'SELECT (COUNT(*) AS ?n) WHERE { ?c rdf:type crm:E55_Type . FILTER(STRSTARTS(STR(?c), "' + AAT + '3")) }'
Q_HORS_PLAGE_HAUT = P + 'SELECT ?c ?id WHERE { ?c crm:P190_has_symbolic_content ?id . FILTER(?id >= %d && ?id < 301000000 && STRSTARTS(STR(?c), "' % ID_MAX + AAT + '3")) } LIMIT 20'
Q_HORS_PLAGE_BAS = P + 'SELECT ?c ?id WHERE { ?c crm:P190_has_symbolic_content ?id . FILTER(?id < %d && ?id >= 299000000 && STRSTARTS(STR(?c), "' % ID_MIN + AAT + '3")) } LIMIT 20'
Q_COMPLEMENT = P + ('SELECT ?c ?id ?tc ?lab WHERE { ?c rdf:type crm:E55_Type . OPTIONAL { ?c crm:P190_has_symbolic_content ?id } OPTIONAL { ?c crm:P2_has_type ?tc } '
                    'OPTIONAL { ?c <http://www.w3.org/2000/01/rdf-schema#label> ?lab } FILTER(STRSTARTS(STR(?c), "' + AAT + '@PREFIXE@") && '
                    '(!BOUND(?id) || DATATYPE(?id) != xsd:integer)) }')


def sha256_octets(b):
    return hashlib.sha256(b).hexdigest()


class Refus(Exception):
    pass


def demander(requete):
    donnees = urllib.parse.urlencode({'query': requete}).encode('utf-8')
    req = urllib.request.Request(ENDPOINT, data=donnees, headers={'Accept': 'application/sparql-results+json', 'User-Agent': UA})
    with urllib.request.urlopen(req, timeout=DELAI_REQUETE_S) as r:
        return r.status, r.read()


def executer(dossier, nom, requete, journal):
    """Réponse brute enregistrée dans brut/<nom>.json ; reprise si déjà présente et valide. Rend (JSON décodé, métadonnées)."""
    chemin = os.path.join(dossier, 'brut', nom + '.json')
    if os.path.exists(chemin):
        brut = open(chemin, 'rb').read()
        try:
            d = json.loads(brut)
            return d, {'nom': nom, 'reprise': True, 'sha256': sha256_octets(brut), 'octets': len(brut), 'lignes': len(d['results']['bindings'])}
        except (ValueError, KeyError):
            os.rename(chemin, chemin + '.invalide')
    derniere = None
    for essai in range(1, NB_ESSAIS + 1):
        t0 = time.time()
        try:
            statut, brut = demander(requete)
            d = json.loads(brut)
            n = len(d['results']['bindings'])
        except urllib.error.HTTPError as e:
            if e.code in (401, 403, 429):
                raise Refus('refus ou limitation du point SPARQL : HTTP %d (requête %s), arrêt sans insister' % (e.code, nom))
            derniere = 'HTTP %d' % e.code
        except (urllib.error.URLError, OSError, ValueError, KeyError) as e:
            derniere = '%s: %s' % (type(e).__name__, e)
        else:
            tmp = chemin + '.tmp'
            with open(tmp, 'wb') as f:
                f.write(brut)
            os.replace(tmp, chemin)
            meta = {'nom': nom, 'reprise': False, 'statut': statut, 'duree_s': round(time.time() - t0, 2), 'sha256': sha256_octets(brut),
                    'octets': len(brut), 'lignes': n, 'essai': essai, 'date': datetime.datetime.now(datetime.timezone.utc).isoformat(timespec='seconds'),
                    'sha256_requete': sha256_octets(requete.encode('utf-8'))}
            journal.write(json.dumps(meta, ensure_ascii=False) + '\n'); journal.flush()
            time.sleep(PAUSE_S)
            return d, meta
        journal.write(json.dumps({'nom': nom, 'echec': derniere, 'essai': essai, 'date': datetime.datetime.now(datetime.timezone.utc).isoformat(timespec='seconds')}, ensure_ascii=False) + '\n'); journal.flush()
        if essai < NB_ESSAIS:
            time.sleep(DELAIS[min(essai - 1, len(DELAIS) - 1)])
    raise SystemExit('échec persistant de la requête %s : %s' % (nom, derniere))


def main():
    dossier = sys.argv[1]
    os.makedirs(os.path.join(dossier, 'brut'), exist_ok=True)
    debut = datetime.datetime.now(datetime.timezone.utc).isoformat(timespec='seconds')
    metas = []
    resume = {}
    with open(os.path.join(dossier, 'journal_requetes.jsonl'), 'a', encoding='utf-8') as journal:
        def run(nom, requete):
            d, m = executer(dossier, nom, requete, journal)
            metas.append(m)
            print(nom, m['lignes'], 'lignes', 'reprise' if m['reprise'] else '%ss' % m.get('duree_s'), flush=True)
            return d
        # 1. les contrôles de périmètre
        d = run('total_e55_aat', Q_TOTAL); resume['total_e55_aat'] = int(d['results']['bindings'][0]['n']['value'])
        resume['hors_plage_haut'] = len(run('hors_plage_haut', Q_HORS_PLAGE_HAUT)['results']['bindings'])
        resume['hors_plage_bas'] = len(run('hors_plage_bas', Q_HORS_PLAGE_BAS)['results']['bindings'])
        for pre in PREFIXES:
            run('complement_%s' % pre, Q_COMPLEMENT.replace('@PREFIXE@', pre))
        # 2. les tranches
        tranches = list(range(ID_MIN, ID_MAX, PAS))
        for kind in ('concepts', 'aretes', 'c_aretes', 'termes', 'c_termes'):
            for lo in tranches:
                run('%s_%09d' % (kind, lo), Q[kind].replace('@LO@', str(lo)).replace('@HI@', str(lo + PAS)))
        # audit des langues par tranches de 10 fois le pas
        for lo in range(ID_MIN, ID_MAX, PAS * 10):
            run('audit_langues_%09d' % lo, Q['audit_langues'].replace('@LO@', str(lo)).replace('@HI@', str(lo + PAS * 10)))
    fin = datetime.datetime.now(datetime.timezone.utc).isoformat(timespec='seconds')
    manifeste = {
        'point_sparql': ENDPOINT, 'methode': 'POST application/x-www-form-urlencoded, query=...', 'accept': 'application/sparql-results+json',
        'user_agent': UA, 'debut_utc': debut, 'fin_utc': fin, 'pause_entre_requetes_s': PAUSE_S, 'pas_identifiants': PAS,
        'plage_identifiants': [ID_MIN, ID_MAX], 'langues_retenues': LANGUES,
        'modeles_de_requete': {k: v for k, v in Q.items()},
        'requetes_de_controle': {'total_e55_aat': Q_TOTAL, 'hors_plage_haut': Q_HORS_PLAGE_HAUT, 'hors_plage_bas': Q_HORS_PLAGE_BAS, 'complement': Q_COMPLEMENT},
        'resume_controles': resume, 'nombre_de_requetes': len(metas),
        'reponses': {m['nom']: {k: m[k] for k in ('sha256', 'octets', 'lignes')} for m in metas},
    }
    with open(os.path.join(dossier, 'manifeste_extraction.json'), 'w', encoding='utf-8') as f:
        json.dump(manifeste, f, ensure_ascii=False, indent=1, sort_keys=True); f.write('\n')
    print('terminé', resume)


if __name__ == '__main__':
    try:
        main()
    except Refus as e:
        print('ARRÊT :', e, file=sys.stderr); sys.exit(3)
