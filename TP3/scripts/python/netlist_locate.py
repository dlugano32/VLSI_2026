"""Ejercicio 3b: ubicar nets en el netlist de sintesis.

Para cada net muestra la celda que la maneja, las celdas que carga y, siguiendo
la logica combinacional hacia adelante, los primeros registros a los que llega.
Los nombres de esos registros (p. ej. FILTERS[8].u_fir/o_data_reg[5]) indican en
que parte del RTL esta la net.

Uso (desde TP3/):
  python3 scripts/python/netlist_locate.py results/interp_zeros_netlist.v \
      SEQMAP_NET_153992 SEQMAP_NET_154032
  python3 scripts/python/netlist_locate.py <netlist> --from-glitch results/interp_zeros_gls.saif \
      --func results/interp_zeros_gls_func.saif --top 10
"""
import argparse
import re
from collections import defaultdict, deque

# Pines de salida de las celdas SAED14 (heuristica por nombre)
OUT_PINS = {"X", "Y", "Z", "Q", "QN", "S", "CO", "GCLK", "ENCLK"}
RE_INST = re.compile(r"^\s*(\w+)\s+(\\\S+|\w+)\s*\((.*)\)\s*$", re.S)
# Nombre escapado (con indice de bus opcional: "\a/b [3]") o identificador simple
RE_PIN = re.compile(r"\.(\w+)\s*\(\s*(\\\S+\s(?:\s*\[\d+\])?|[^()\s]+)?\s*\)")
SKIP = {"module", "input", "output", "inout", "wire", "assign", "endmodule"}


def clean(name):
    return re.sub(r"\s+", "", name.strip().lstrip("\\"))


CLK_PINS = {"CK", "CLK"}
SEQ_INSTS = set()       # instancias con pin de clock (flops y latches)


def parse_netlist(path):
    """Devuelve driver[net] = (celda, inst, pin) y loads[net] = [(celda, inst, pin)]."""
    text = re.sub(r"//.*", "", open(path).read())
    driver, loads = {}, defaultdict(list)
    for stmt in text.split(";"):
        stmt = stmt.strip()
        if not stmt or stmt.split(None, 1)[0] in SKIP:
            continue
        m = RE_INST.match(stmt)
        if not m:
            continue
        cell, inst, body = m.group(1), clean(m.group(2)), m.group(3)
        for pin, net in RE_PIN.findall(body):
            if not net:
                continue
            net = clean(net)
            ref = (cell, inst, pin)
            if pin in CLK_PINS:
                SEQ_INSTS.add(inst)
            # "S" es la suma en ADDF/ADDH, pero el select en los MUX
            if pin in OUT_PINS and not (pin == "S" and "_ADD" not in cell):
                driver[net] = ref
            else:
                loads[net].append(ref)
    return driver, loads


def is_seq(inst):
    return inst in SEQ_INSTS


def reach_registers(net, driver, loads, max_depth=40):
    """Registros alcanzados desde la net por logica combinacional (BFS)."""
    out_nets_of = defaultdict(list)
    for n, (_, inst, _) in driver.items():
        out_nets_of[inst].append(n)
    regs, seen = set(), {net}
    queue = deque([(net, 0)])
    while queue:
        n, d = queue.popleft()
        for cell, inst, pin in loads.get(n, []):
            if is_seq(inst):
                regs.add((inst, d))
            elif d < max_depth:
                for nxt in out_nets_of[inst]:
                    if nxt not in seen:
                        seen.add(nxt)
                        queue.append((nxt, d + 1))
    return sorted(regs, key=lambda r: (r[1], r[0]))


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("netlist")
    ap.add_argument("nets", nargs="*")
    ap.add_argument("--from-glitch", help="SAIF con SDF: toma el top de transiciones extra")
    ap.add_argument("--func", help="SAIF funcional (con --from-glitch)")
    ap.add_argument("--top", type=int, default=10)
    args = ap.parse_args()

    nets = list(args.nets)
    if args.from_glitch:
        from saif_glitches import parse
        sdf, func = parse(args.from_glitch), parse(args.func)
        extra = {n: sdf[n][0] - func[n][0] for n in sdf.keys() & func.keys()}
        nets += [n for n, _ in
                 sorted(extra.items(), key=lambda kv: -kv[1])[:args.top]]

    driver, loads = parse_netlist(args.netlist)

    def resolve(name):
        """El SAIF da la jerarquia completa; el netlist puede tenerla con o sin
        el prefijo de la instancia del core, o solo el nombre local."""
        parts = name.split("/")
        for k in range(len(parts)):
            cand = "/".join(parts[k:])
            if cand in driver or cand in loads:
                return cand
        return name

    for net in map(resolve, nets):
        print(f"\n=== {net}")
        d = driver.get(net)
        print(f"  driver: {d[0]} {d[1]} .{d[2]}" if d else "  driver: (puerto o no encontrado)")
        for cell, inst, pin in loads.get(net, [])[:8]:
            print(f"  carga : {cell} {inst} .{pin}")
        regs = reach_registers(net, driver, loads)
        if regs:
            depth = regs[0][1]
            print(f"  registros alcanzados ({len(regs)}, el primero a {depth} niveles):")
            for inst, d in regs[:6]:
                print(f"    {inst}  (nivel {d})")


if __name__ == "__main__":
    main()
