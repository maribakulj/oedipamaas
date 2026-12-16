# Gain conjoint d'un ensemble de constructions : lignes dont toutes les constructions requises sont dans l'ensemble.
import sys, os, csv
sys.path.insert(0,'.')
import rang as RG
SETS={
 'defaut_top7_sans_A2':['A1','A3','L1b','P3','W1h','R2','L11'],
 'defaut_top8':['A1','A3','L1b','P3','W1h','R2','A2','L11'],
 'lecteur_scene':['A3','L1b','R2','R3','R1','L11'],
 'lecteur_scene_plus_P3_W1h':['A3','L1b','R2','R3','R1','L11','P3','W1h','W1a'],
 'tables':['A1','S1','S2','S6','S8','S7'],
 'tables_plus_lecteur':['A1','S1','S2','S6','S8','S7','A3','L1b','R2','R3','R1','L11','P3','W1h','W1a','L1','L2','L3'],
}
rows=[]
for k,S in SETS.items():
    S=frozenset(S)
    L=[r for r in RG.nc if RG.Req(r)<=S]
    rows.append(dict(ensemble=k,constructions=' '.join(sorted(S)),lignes=len(L),lignes_ponderees=round(sum(r['w'] for r in L),1),usage_brut=round(sum(r['w']*r['u']/2 for r in L)),part_usage_gagnee=round(sum(r['w']*r['u']/2 for r in L)/166143,4),perdues=sum(1 for r in L if r['av']=='compilee')))
for d in rows: print(d)
with open(os.path.join(sys.argv[1],'ensembles.csv'),'w',newline='',encoding='utf-8') as f:
    w=csv.DictWriter(f,fieldnames=list(rows[0].keys()),delimiter=';'); w.writeheader(); w.writerows(rows)
