"""Graficos de torta del Ejercicio 2a a partir de los reportes de PrimeTime PX.

Lee power.rpt de cada arquitectura y arma una figura 2x2:
fila 1 = potencia por grupo, fila 2 = potencia por componente;
columna izquierda = insercion de ceros, derecha = polifasica.

Uso (desde TP3/):  python3 scripts/python/plot_power_pies.py
"""
from pathlib import Path
import re

import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parents[2]   # TP3/
ARCHS = {
    "Inserción de ceros": ROOT / "reports/ej1/interp_zeros/power/power_baseline.rpt",
    "Polifásica": ROOT / "reports/ej1/interp_poly/power/power_baseline.rpt",
}
OUT = ROOT / "docs/pics/power_pies.png"

GROUPS = {"clock_network": "Red de clock", "register": "Registros",
          "combinational": "Combinacional"}
COMPONENTS = ["Switching", "Internal", "Leakage"]

GROUP_COLORS = ["#6C8EBF", "#B85450", "#82B366"]
COMP_COLORS = ["#3377A8", "#E5A24B", "#6F8F78"]


def parse(rpt: Path):
    """Usa las columnas Internal/Switching/Leakage de cada grupo (4 cifras):
    los totales del reporte ("0.0101", "Net Switching Power = 0.0107") vienen
    redondeados a 3 cifras y no cierran entre si."""
    text = rpt.read_text()
    groups = {}
    comps = dict.fromkeys(COMPONENTS, 0.0)
    for key, label in GROUPS.items():
        m = re.search(rf"^{key}\s+(\S+)\s+(\S+)\s+(\S+)", text, re.M)
        p_int, p_sw, p_leak = (float(m.group(i)) * 1e3 for i in (1, 2, 3))  # mW
        groups[label] = p_int + p_sw + p_leak
        comps["Switching"] += p_sw
        comps["Internal"] += p_int
        comps["Leakage"] += p_leak
    return groups, comps


def fmt(x):
    # 4 cifras significativas: el reporte no tiene mas precision
    return f"{x:.4g}".replace(".", ",")


def pct(x):
    return (f"{x:.2f}" if x < 1 else f"{x:.1f}").replace(".", ",")


def pie(ax, data, colors, title):
    total = sum(data.values())
    labels = [f"{k}\n{fmt(v)} mW ({pct(100 * v / total)} %)"
              for k, v in data.items()]
    ax.pie(list(data.values()), colors=colors, startangle=90, counterclock=False,
           wedgeprops=dict(linewidth=1, edgecolor="white"))
    ax.legend(labels, loc="center left", bbox_to_anchor=(0.95, 0.5),
              frameon=False, fontsize=10)
    ax.set_title(f"{title}\nTotal: {fmt(total)} mW", fontsize=12, weight="bold")
    ax.set_aspect("equal")


def main():
    fig, axes = plt.subplots(2, 2, figsize=(12, 9))
    for col, (name, rpt) in enumerate(ARCHS.items()):
        groups, comps = parse(rpt)
        pie(axes[0, col], groups, GROUP_COLORS, f"{name} — por grupo")
        pie(axes[1, col], comps, COMP_COLORS, f"{name} — por componente")
    fig.tight_layout()
    fig.savefig(OUT, dpi=200, bbox_inches="tight")
    print(f"Figura guardada en {OUT}")


if __name__ == "__main__":
    main()
