import sys,re
sys.path.insert(0,'/home/user/brouillons/e3/scripts')
import nisard
P=nisard.texte(sys.argv[1])
for pi in range(int(sys.argv[2]),int(sys.argv[3])+1):
    S=re.split(r'(?<=[.!?»:;])\s+(?=[«A-ZÀ-Ý—])',P[pi])
    for si,s in enumerate(S): print(f'[{pi}.{si}]',s[:int(sys.argv[4]) if len(sys.argv)>4 else 110])
