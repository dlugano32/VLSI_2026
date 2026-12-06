"""Ejercicio 2c: componentes de potencia contra la frecuencia de clock.

Lee los power_<T>ns.rpt de PrimeTime PX (una GLS por periodo) y grafica
switching, internal y leakage contra f para ambas arquitecturas.

Uso (desde TP3/):  python3 scripts/python/plot_power_freq.py
"""
from pathlib import Path
import sys

import matplotlib.pyplot as plt
from matplotlib.ticker import FuncFormatter

sys.path.insert(0, str(Path(__file__).resolve().parent))
from plot_power_pies import ROOT, COMP_COLORS, parse  # noqa: E402

PERIODS = {1.5: "power_baseline.rpt",                  # ns -> reporte
           2.0: "freq/power_2ns.rpt",
           2.5: "freq/power_2n5s.rpt"}
ARCHS = {"Inserción de ceros": "interp_zeros", "Polifásica": "interp_poly"}
OUT = ROOT / "docs/pics/power_vs_freq.png"


def load(arch):
    freqs, comps = [], {"Switching": [], "Internal": [], "Leakage": []}
    for t, tag in sorted(PERIODS.items(), reverse=True):    # f creciente
        _, c = parse(ROOT / f"reports/{arch}/power/{tag}")
        freqs.append(1e3 / t)                               # MHz
        for k in comps:
            comps[k].append(c[k])
    return freqs, comps


def comma(x, _pos=None):
    return f"{x:g}".replace(".", ",")


def main():
    fig, axes = plt.subplots(1, 2, figsize=(12, 4.8))
    for ax, (name, arch) in zip(axes, ARCHS.items()):
        f, comps = load(arch)
        for k, color in zip(("Switching", "Internal"), COMP_COLORS):
            ax.plot(f, comps[k], "o-", color=color, label=k, linewidth=2)
        # El leakage es ~3 ordenes menor: eje secundario en uW
        ax2 = ax.twinx()
        leak_uw = [v * 1e3 for v in comps["Leakage"]]
        ax2.plot(f, leak_uw, "s--", color=COMP_COLORS[2], label="Leakage (eje der.)",
                 linewidth=2)
        ax2.set_ylim(0, 1.5 * max(leak_uw))
        ax2.set_ylabel("Leakage [µW]", color=COMP_COLORS[2])
        ax2.tick_params(axis="y", colors=COMP_COLORS[2])
        ax2.yaxis.set_major_formatter(FuncFormatter(comma))

        ax.set_title(name, fontsize=12, weight="bold")
        ax.set_xlabel("Frecuencia de clock [MHz]")
        ax.set_ylabel("Potencia dinámica [mW]")
        ax.set_xlim(0, 750)
        ax.set_ylim(0, 80)
        ax.xaxis.set_major_formatter(FuncFormatter(comma))
        ax.yaxis.set_major_formatter(FuncFormatter(comma))
        ax.grid(alpha=0.3)
        h1, l1 = ax.get_legend_handles_labels()
        h2, l2 = ax2.get_legend_handles_labels()
        ax.legend(h1 + h2, l1 + l2, frameon=False, loc="upper left")
    fig.tight_layout()
    fig.savefig(OUT, dpi=200, bbox_inches="tight")
    print(f"Figura guardada en {OUT}")


if __name__ == "__main__":
    main()
