"""Ejercicio 4a: gating implicito de los multiplicadores por relleno.

El netlist es plano, asi que los multiplicadores no existen como instancias.
Se los aisla como conos logicos: el cono de una fuente es el conjunto de celdas
cuyas entradas dependen solo de esa fuente (o de constantes TIE). Se recorre
hacia adelante hasta llegar a celdas que mezclan otra logica (el arbol de
sumas) y se incluyen los registros cuyo D queda dentro del cono (historia).

  * Cono de relleno: fuente = fill_r_reg (las 960 posiciones de relleno).
  * Cono de una muestra real: fuente = in_r_reg[k] (productos de x[k]).

Para cada cono se reporta la cantidad de celdas, de nets y la actividad del
SAIF (TC total y transiciones por net por ciclo).

Uso (desde TP3/):
  python3 scripts/python/fill_cone.py outputs/baseline/interp_zeros_netlist.v \
      outputs/baseline/interp_zeros_gls.saif --sample 14
"""
import argparse
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import netlist_locate as nl          # noqa: E402
from saif_glitches import parse as parse_saif   # noqa: E402

CLK_PERIOD_PS = 1500


def cone(sources, driver, loads, inputs_of):
    """Celdas (y nets) alcanzables cuyas entradas de datos estan todas en el cono."""
    const = {n for n, (cell, _, _) in driver.items() if "TIE" in cell}
    in_cone = set(sources) | const
    cells = set()
    changed = True
    while changed:
        changed = False
        frontier = list(in_cone)
        for net in frontier:
            for cell, inst, pin in loads.get(net, []):
                if inst in cells or pin in nl.CLK_PINS:
                    continue
                ins = inputs_of[inst]
                if nl.is_seq(inst):
                    # registro: solo cuenta su D (SI/SE son constantes de scan)
                    data = [n for p, n in ins if p == "D"]
                else:
                    data = [n for _, n in ins]
                if data and all(n in in_cone for n in data):
                    cells.add(inst)
                    for n, (_, i, _) in driver_by_inst[inst]:
                        if n not in in_cone:
                            in_cone.add(n)
                            changed = True
    return cells, in_cone - const


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("netlist")
    ap.add_argument("saif")
    ap.add_argument("--sample", type=int, default=14, help="indice k de in_r_reg[k]")
    args = ap.parse_args()

    driver, loads = nl.parse_netlist(args.netlist)
    global driver_by_inst
    driver_by_inst = defaultdict(list)
    cell_of = {}
    for n, (cell, inst, pin) in driver.items():
        driver_by_inst[inst].append((n, (cell, inst, pin)))
        cell_of[inst] = cell
    inputs_of = defaultdict(list)
    for n, refs in loads.items():
        for cell, inst, pin in refs:
            inputs_of[inst].append((pin, n))
            cell_of[inst] = cell

    saif = parse_saif(args.saif)
    tc = {}
    for full, (t, _) in saif.items():
        parts = full.split("/")
        for k in range(len(parts)):
            tc.setdefault("/".join(parts[k:]), t)
    dur = re.search(r"\(DURATION (\d+)\)", open(args.saif).read(4096))
    cycles = int(dur.group(1)) / CLK_PERIOD_PS

    def regs(pattern):
        rx = re.compile(pattern)
        return [n for n, (cell, inst, pin) in driver.items()
                if pin in ("Q", "QN") and rx.search(inst)]

    groups = {
        "relleno (fill_r)": regs(r"fill_r_reg\["),
        f"muestra real (in_r[{args.sample}])": regs(rf"in_r_reg\[{args.sample}\]\["),
    }
    for name, src in groups.items():
        cells, nets = cone(src, driver, loads, inputs_of)
        seq = sum(1 for c in cells if nl.is_seq(c))
        internal = [n for n in nets if n not in src]
        tcs = [tc.get(n) for n in internal]
        found = [t for t in tcs if t is not None]
        tot = sum(found)
        print(f"\nCono de {name}")
        print(f"  fuentes: {len(src)} nets   celdas: {len(cells)} ({seq} registros)")
        print(f"  nets internas: {len(internal)}  (en el SAIF: {len(found)})")
        print(f"  TC fuentes: {sum(tc.get(n, 0) for n in src)}")
        print(f"  TC internas: {tot}   "
              f"({tot / max(len(found), 1) / cycles:.4f} transiciones/net/ciclo)")
        top = Counter(re.sub(r"^SAED\w*?14_", "", cell_of[c]).split("_")[0]
                      for c in cells if not nl.is_seq(c))
        print(f"  tipos de celda: {dict(top.most_common(8))}")


if __name__ == "__main__":
    main()
