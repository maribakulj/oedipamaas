# Definitions des detecteurs finaux (fixees AVANT le tirage de validation 4 ; ne plus modifier).
def b(r, k): return r[k] == '1'
def EN_R(r):  return b(r, 'C1b') or (b(r, 'C1a') and b(r, 'C2e')) or b(r, 'C3') or b(r, 'C6en')
def FR_R1(r): return b(r, 'C1b') or (b(r, 'C1a') and b(r, 'C2e')) or b(r, 'C5fr')
def FR_R2(r): return FR_R1(r) or b(r, 'alt_C1b') or (b(r, 'alt_C1a') and b(r, 'alt_C2e'))
