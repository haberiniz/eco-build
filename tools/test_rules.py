# اختبار محاكي لمحرك القواعد (نفس منطق Dart) على حالات حقيقية
import json, re, sys
sys.path.insert(0, '.')
import importlib.util
spec = importlib.util.spec_from_file_location('g', 'generate_json.py'); g = importlib.util.module_from_spec(spec); spec.loader.exec_module(g)
P = json.load(open('../assets/profils_rues.json', encoding='utf-8'))
R = json.load(open('../assets/regles.json', encoding='utf-8'))

def match(place):
    pad = ' ' + g.norm(place) + ' '
    best, bl = None, 0
    for r in P['rues']:
        for k in [r['cle']] + r['alias']:
            if k and (' ' + k + ' ') in pad and len(k) > bl: best, bl = r, len(k)
    return best

def resolve(ctx, path):
    cur = ctx
    for k in path.split('.'):
        if isinstance(cur, dict) and k in cur: cur = cur[k]
        else: return None
    return cur

def chk(ctx, c):
    v = resolve(ctx, c['champ']); op = c['op']; t = c.get('val')
    if op == 'exists': return v is not None
    if op == 'missing': return v is None
    if op == '==': return v == t
    if op == '!=': return v != t
    if op == 'in': return v in t
    if op == 'not_in': return v not in t
    if v is None or isinstance(v, bool) or not isinstance(v, (int, float)): return False
    return {'>=': v >= t, '<=': v <= t, '>': v > t, '<': v < t}[op]

def fmt(v):
    if isinstance(v, float) and v == int(v): return str(int(v))
    if isinstance(v, float): return ('%.1f' % v)
    return str(v)

def fill(txt, ctx):
    return re.sub(r'\{([^}]+)\}', lambda m: fmt(resolve(ctx, m.group(1))) if resolve(ctx, m.group(1)) is not None else '—', txt)

def run(place, area, elev, orient, goal, photo, npts=4):
    s = match(place)
    rue, niv = (s, 'rue') if s and s['n'] >= P['meta']['min_parcelles_rue'] else (P['quartier'], 'quartier')
    ratio = area / rue['surface_mediane'] if rue.get('surface_mediane') else None
    ctx = {'niveau_donnee': niv, 'rue': rue, 'climat': R['climat'],
           'parcelle': {'area_m2': round(area), 'elevation_m': elev, 'orientation': orient, 'orientation_connue': orient is not None, 'ratio_surface': ratio, 'nb_points': npts},
           'photo': photo, 'projet': {'goal': goal}}
    out = []
    for r in R['regles']:
        ok = all(chk(ctx, c) for c in r.get('quand', []))
        if ok and r.get('ou'): ok = any(chk(ctx, c) for c in r['ou'])
        if ok: out.append((r['priorite'], r['id'], fill(r['titre'], ctx), fill(r['description'], ctx)))
    order = {'عالية جداً': 0, 'عالية': 1, 'متوسطة': 2, 'منخفضة': 3}
    out.sort(key=lambda x: order[x[0]])
    print('=== %s | niveau=%s (%s) ===' % (place, niv, rue['nom']))
    for p, i, t, d in out: print('  [%s] %s: %s' % (p, i, t))
    return out

photo_none = {'ok': False, 'arbres': False, 'mur_aveugle': False, 'voisins_hauts': False}
photo_ok = {'ok': True, 'occupation': 'vide', 'vegetation': 'herbacee', 'arbres': False, 'mur_aveugle': True, 'voisins_hauts': True, 'relief': 'plat', 'ruines': True}
o1 = run('Avenue Benamiour Abdelkader 41, 23000 Annaba, Algérie', 329, 7.0, 'S', 'villa', photo_ok, npts=3)
o2 = run('Rue Gouta Sebti, Annaba', 5961, 7.0, 'E', 'immeuble', photo_none)
o3 = run('Boulevard Che Guevara, Annaba', 400, 12.0, None, 'villa', photo_none)
o4 = run('Rue Chettab Mohamed, Annaba', 150, 9.0, 'N', 'hangar', photo_none)
print(); print(o1[0][3]); print([d for p,i,t,d in o1 if i=='GEO-07'][0]); print([d for p,i,t,d in o2 if i=='GEO-02'][0])
