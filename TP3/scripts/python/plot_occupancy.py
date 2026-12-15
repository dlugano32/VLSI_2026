"""Ejercicio 5e: potencia total y energia por muestra contra la ocupacion.

Lee power/<variante>_occ<OCC>/power.rpt de PrimeTime PX (GLS con SDF por punto)
para cg_mux (sin clock gating) y cg_en (con clock gating), ambas con CTS.

Uso (desde TP3/):  python3 scripts/python/plot_occupancy.py
"""
from pathlib import Path
import re

import matplotlib.pyplot as plt
from matplotlib.ticker import FuncFormatter

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "docs/pics/power_vs_occupancy.png"
OCCS = [25, 50, 75, 100]
F_CLK = 1e9 / 1.5           # Hz
POUT = 40                   # muestras de salida por bloque valido
ARCHS = {"Inserción de ceros": ("interp_zeros", "#257de0"),
         "Polifásica": ("interp_poly", "#f47230")}
VARIANTS = {"cg_en": ("con CG", "-", "o"), "cg_mux": ("sin CG", "--", "s")}


def total_mw(arch, variant, occ):
    rpt = ROOT / f"reports/{arch}/power/{variant}_occ{occ}/power.rpt"
    m = re.search(r"^Total Power\s*=\s*([0-9.eE+-]+)", rpt.read_text(), re.M)
    return float(m.group(1)) * 1e3


def comma(x, _pos=None):
    return f"{x:g}".replace(".", ",")


def main():
    fig, (ax_p, ax_e) = plt.subplots(1, 2, figsize=(12, 4.8))
    print(f"{'arq':14s}{'var':8s}{'occ':>5s}{'P [mW]':>9s}{'E [pJ]':>9s}")
    for name, (arch, color) in ARCHS.items():
        for variant, (vlabel, ls, mk) in VARIANTS.items():
            p = [total_mw(arch, variant, o) for o in OCCS]
            e = [pi * 1e-3 / (POUT * o / 100 * F_CLK) * 1e12 for pi, o in zip(p, OCCS)]
            for o, pi, ei in zip(OCCS, p, e):
                print(f"{arch:14s}{variant:8s}{o:5d}{pi:9.2f}{ei:9.3f}")
            label = f"{name}, {vlabel}"
            ax_p.plot(OCCS, p, ls, marker=mk, color=color, label=label, linewidth=2, markersize=7)
            ax_e.plot(OCCS, e, ls, marker=mk, color=color, label=label, linewidth=2, markersize=7)

    for ax, ylabel in ((ax_p, "Potencia total [mW]"), (ax_e, r"$E_{\mathrm{muestra}}$ [pJ]")):
        ax.set_xlabel("Ocupación [%]")
        ax.set_ylabel(ylabel)
        ax.set_xticks(OCCS)
        ax.set_ylim(bottom=0)
        ax.yaxis.set_major_formatter(FuncFormatter(comma))
        ax.grid(alpha=0.3)
        for s in ("top", "right"):
            ax.spines[s].set_visible(False)
    ax_p.set_title("Potencia total", fontsize=12, weight="bold")
    ax_e.set_title("Energía por muestra", fontsize=12, weight="bold")
    ax_p.legend(frameon=False, loc="lower right")
    fig.tight_layout()
    fig.savefig(OUT, dpi=200, bbox_inches="tight")
    print(f"Figura guardada en {OUT}")


if __name__ == "__main__":
    main()
