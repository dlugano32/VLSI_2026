"""Ejercicio 3b: conteo de glitches por net a partir de SAIF.

Dos medidas:
  * IG: campo de glitches del SAIF (suma, nets con IG != 0 y top N).
  * TC_sdf - TC_func: transiciones extra de la GLS con SDF respecto de la GLS
    funcional (retardo cero) en la misma net. Requiere --func.

Solo se consideran las nets dentro de la instancia del DUT (u_interp_*).

Uso (desde TP3/):
  python3 scripts/python/saif_glitches.py results/interp_zeros_gls.saif
  python3 scripts/python/saif_glitches.py results/interp_zeros_gls.saif \
      --func results/interp_zeros_gls_func.saif --top 10
"""
import argparse
import re

KEYWORDS = {"SAIFILE", "NET", "INSTANCE", "PORT"}
RE_NET = re.compile(r"^\((\S+)$")
RE_TC_IG = re.compile(r"\(TC (\d+)\)\s*\(IG (\d+)\)")


def parse(path, dut_prefix="u_interp"):
    """Devuelve {net_jerarquica: (TC, IG)} para las nets dentro del DUT."""
    nets = {}
    stack = []          # [(nombre_instancia, profundidad_al_abrir)]
    depth = 0
    net = None
    with open(path) as fh:
        for raw in fh:
            line = raw.strip()
            if line.startswith("(INSTANCE"):
                stack.append((line.split(None, 1)[1].strip(), depth))
            else:
                m = RE_NET.match(line)
                if m and m.group(1).lstrip("(") not in KEYWORDS:
                    net = m.group(1)
                m = RE_TC_IG.search(line)
                if m and net is not None:
                    path_names = [n for n, _ in stack]
                    inside = [i for i, n in enumerate(path_names) if n.startswith(dut_prefix)]
                    if inside:
                        hier = "/".join(path_names[inside[0] + 1:] + [net])
                        nets[hier.replace("\\", "")] = (int(m.group(1)), int(m.group(2)))
                    net = None
            depth += line.count("(") - line.count(")")
            while stack and depth <= stack[-1][1]:
                stack.pop()
    return nets


def show(title, rows, top):
    print(f"\n{title}")
    for i, (name, value) in enumerate(rows[:top], 1):
        print(f"  {i:2d}. {value:8d}  {name}")


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("saif", help="SAIF de la GLS con SDF")
    ap.add_argument("--func", help="SAIF de la GLS funcional (retardo cero)")
    ap.add_argument("--top", type=int, default=10)
    args = ap.parse_args()

    sdf = parse(args.saif)
    ig = {n: v[1] for n, v in sdf.items()}
    nz = {n: v for n, v in ig.items() if v}
    print(f"{args.saif}: {len(sdf)} nets del DUT")
    print(f"  Suma de IG: {sum(ig.values())}   nets con IG != 0: {len(nz)}")
    if nz:
        show("Top por IG:", sorted(nz.items(), key=lambda kv: -kv[1]), args.top)

    if args.func:
        func = parse(args.func)
        common = sdf.keys() & func.keys()
        extra = {n: sdf[n][0] - func[n][0] for n in common}
        tc_sdf = sum(sdf[n][0] for n in common)
        tc_func = sum(func[n][0] for n in common)
        print(f"\n{args.func}: {len(func)} nets del DUT, {len(common)} en comun")
        print(f"  TC con SDF: {tc_sdf}   TC funcional: {tc_func}   "
              f"transiciones extra: {tc_sdf - tc_func} "
              f"({100 * (tc_sdf - tc_func) / tc_sdf:.1f} % del total con SDF)")
        # Cada glitch (pulso espurio) suma 2 transiciones: glitches = dTC / 2
        print(f"  Glitches totales (suma de dTC/2): {(tc_sdf - tc_func) // 2}")
        neg = sum(1 for v in extra.values() if v < 0)
        if neg:
            print(f"  Aviso: {neg} nets con menos transiciones con SDF que sin retardos")
        show("Top por glitches ((TC_sdf - TC_func) / 2):",
             sorted(((n, v // 2) for n, v in extra.items()), key=lambda kv: -kv[1]),
             args.top)


if __name__ == "__main__":
    main()
