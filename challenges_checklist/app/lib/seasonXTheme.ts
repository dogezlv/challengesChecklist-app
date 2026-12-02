import type { CSSProperties } from "react";
import { fs, titleFont } from "./theme";

/** Temporada X — paleta del key art (cian / magenta sobre vacío) para el fondo de página. */
export const s10 = {
  void: "#050510",
  voidMid: "#0a0a1c",
  cyan: "#3af0ff",
  cyanDeep: "#00b8d4",
  magenta: "#ff2bd6",
  magentaDeep: "#9b1dff",
  panel: "rgba(10, 22, 58, 0.78)",
  panelSolid: "#102048",
  row: "rgba(8, 18, 48, 0.55)",
  border: "rgba(58, 240, 255, 0.28)",
  borderSoft: "rgba(58, 240, 255, 0.14)",
  yellow: "#ffd23c",
  text: "#ffffff",
  textDim: "#b8eef8",
} as const;

export const SEASON_X_CODE = "season_10";

export function isSeasonX(code: string | null | undefined): boolean {
  return code === SEASON_X_CODE;
}

/**
 * Colores oficiales por misión (wiki Fortnite — cajas de recompensa de cada página):
 * Road Trip, Master Construction, Spray & Pray, Worlds Collide, Smash & Grab,
 * Blockbuster, Boogie Down, Team Spirit, Storm Racers, Bullseye!
 */
export const SEASON_X_WEEK_COLORS: Record<
  number,
  { accent: string; deep: string; name: string }
> = {
  1: { accent: "#43f8a9", deep: "#075e63", name: "Road Trip" },
  2: { accent: "#aeec5a", deep: "#246b1c", name: "Master Construction" },
  3: { accent: "#e51488", deep: "#550443", name: "Spray & Pray" },
  4: { accent: "#64c2e2", deep: "#194499", name: "Worlds Collide" },
  5: { accent: "#e39e2e", deep: "#7b3017", name: "Smash & Grab" },
  6: { accent: "#ba1234", deep: "#520424", name: "Blockbuster" },
  7: { accent: "#c067cf", deep: "#5c1b8c", name: "Boogie Down" },
  8: { accent: "#9072db", deep: "#58045f", name: "Team Spirit" },
  9: { accent: "#5f84d6", deep: "#292c48", name: "Storm Racers" },
  10: { accent: "#94c8f3", deep: "#6e61a1", name: "Bullseye!" },
};

export function seasonXWeekColors(weekNumber: number): {
  accent: string;
  deep: string;
  name: string;
} {
  const n = Math.min(Math.max(weekNumber, 1), 10);
  return SEASON_X_WEEK_COLORS[n] ?? SEASON_X_WEEK_COLORS[1];
}

/** Arte ancho de banner: `*_(Banner)_-_Missions_-_Fortnite.png` (1024×256). */
export function seasonXWeekArt(weekNumber: number): string {
  const n = Math.min(Math.max(weekNumber, 1), 10);
  // Taquillazo: banner oficial del wiki sin franja negra izquierda
  if (n === 6) return "/seasons/s10/week_6_banner.jpg";
  return `/seasons/s10/week_${n}.jpg`;
}

export const seasonXPageBackground =
  `radial-gradient(85% 55% at 50% 0%, ${s10.cyan}2a 0%, transparent 55%),` +
  `radial-gradient(65% 55% at 8% 78%, ${s10.magenta}36 0%, transparent 58%),` +
  `radial-gradient(60% 50% at 94% 45%, ${s10.magentaDeep}2c 0%, transparent 55%),` +
  `radial-gradient(50% 40% at 50% 100%, ${s10.cyanDeep}14 0%, transparent 50%),` +
  `linear-gradient(180deg, ${s10.voidMid} 0%, ${s10.void} 50%, #020208 100%)`;

/**
 * Banner BP Season X: misma proporción que el arte wiki (1024×256 = 4:1).
 * Así object-fit:cover no corta cara/casco arriba-abajo.
 */
export function seasonXBanner(accent: string, deep: string): CSSProperties {
  return {
    position: "relative",
    borderRadius: 10,
    width: "100%",
    aspectRatio: "4 / 1",
    maxHeight: 220,
    height: "auto",
    padding: `0 ${fs(14, 28)}`,
    display: "flex",
    alignItems: "center",
    overflow: "hidden",
    border: `1px solid ${accent}55`,
    boxShadow: `0 8px 28px rgba(0,0,0,0.45), 0 0 18px ${accent}18`,
    background: deep,
  };
}

export const seasonXWeekShell = (
  prestige: boolean,
  accent?: string
): CSSProperties => {
  const a = accent ?? SEASON_X_WEEK_COLORS[1].accent;
  return {
    borderRadius: 12,
    overflow: "hidden",
    border: prestige ? `1px solid ${a}cc` : `1px solid ${s10.border}`,
    boxShadow: prestige
      ? `0 10px 32px rgba(0,0,0,0.45), 0 0 36px ${a}33, inset 0 0 0 1px ${a}55`
      : `0 10px 32px rgba(0,0,0,0.42), 0 0 28px ${s10.magenta}18`,
  };
};

export const seasonXTitleStyle = (accent: string): CSSProperties => ({
  fontFamily: titleFont,
  margin: 0,
  fontSize: fs(32, 56),
  fontWeight: 900,
  letterSpacing: 1.2,
  textTransform: "uppercase",
  lineHeight: 0.9,
  color: accent,
  textShadow: "0 2px 12px rgba(0,0,0,0.65)",
  transform: "skewX(-6deg)",
  transformOrigin: "left center",
});

/** Fondo de fila prestigio (todas las semanas / S10) — tinte visible del color de semana. */
export function seasonXPrestigeRowBg(accent: string): string {
  return (
    `linear-gradient(95deg, ${accent}66 0%, ${accent}44 40%, ${accent}22 100%)`
  );
}
