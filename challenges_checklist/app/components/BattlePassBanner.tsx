"use client";

import Image from "next/image";
import FortniteIcon from "./FortniteIcon";
import {
  accentBanner,
  banner,
  bodyFont,
  fnt,
  fs,
  titleFont,
} from "../lib/theme";
import {
  s10,
  seasonXBanner,
  seasonXTitleStyle,
  seasonXWeekColors,
} from "../lib/seasonXTheme";

// Banner ancho estilo Battle Pass: etiqueta pequeña + título grande a la
// izquierda y un porcentaje grande (progreso) a la derecha. `accent` tiñe el
// fondo con el color característico de la semana (o del prestigio).
// variant="seasonX": arte de misión + tinte + línea de color al pie.
export default function BattlePassBanner({
  label,
  title,
  subtitle,
  percent,
  accent,
  flush = false,
  prestige = false,
  expandControl,
  variant = "default",
  artSrc,
  weekNumber,
}: {
  label: string;
  title: string;
  subtitle?: string;
  percent?: number;
  accent?: string;
  flush?: boolean;
  prestige?: boolean;
  expandControl?: { expanded: boolean };
  variant?: "default" | "seasonX";
  /** Arte de fondo (solo seasonX). */
  artSrc?: string;
  /** Número de semana/misión Season X (colores del wiki). */
  weekNumber?: number;
}) {
  const weekColors =
    variant === "seasonX" && weekNumber != null
      ? seasonXWeekColors(weekNumber)
      : null;
  const sxAccent = weekColors?.accent ?? accent ?? "#43f8a9";
  const sxDeep = weekColors?.deep ?? "#075e63";
  const seasonX = variant === "seasonX" && !!artSrc;

  const base = seasonX
    ? seasonXBanner(sxAccent, sxDeep)
    : accent
      ? accentBanner(accent)
      : banner;
  const imbue: React.CSSProperties =
    prestige && !seasonX
      ? {
          filter: "saturate(1.35) brightness(1.06)",
          boxShadow: `inset 0 0 60px ${accent ?? "#3fa9ff"}66, inset 0 0 0 1px ${accent ?? "#3fa9ff"}80`,
        }
      : prestige && seasonX
        ? {
            boxShadow: `inset 0 0 50px ${sxAccent}44, 0 8px 28px rgba(0,0,0,0.45), 0 0 28px ${sxAccent}55`,
          }
        : {};

  const labelColor = seasonX ? s10.yellow : fnt.yellow;
  const titleColor = seasonX ? sxAccent : "#eafaff";

  return (
    <div
      style={{
        ...base,
        ...(flush ? { borderRadius: "10px 10px 0 0", border: "none" } : {}),
        ...imbue,
      }}
    >
      {seasonX && (
        <Image
          src={artSrc!}
          alt=""
          aria-hidden
          fill
          unoptimized
          sizes="(max-width: 900px) 94vw, 1640px"
          style={{
            objectFit: "cover",
            objectPosition: "center center",
            filter: "saturate(1.05) brightness(0.96)",
            zIndex: 0,
            pointerEvents: "none",
            userSelect: "none",
          }}
        />
      )}
      {seasonX && (
        <div
          aria-hidden
          style={{
            position: "absolute",
            inset: 0,
            background: `linear-gradient(100deg,
              ${sxDeep}b8 0%,
              ${sxDeep}66 28%,
              ${sxAccent}30 55%,
              transparent 78%)`,
            zIndex: 1,
            pointerEvents: "none",
          }}
        />
      )}
      {/* Línea simple de separación (color de la semana) */}
      {seasonX && (
        <div
          aria-hidden
          style={{
            position: "absolute",
            left: 0,
            right: 0,
            bottom: 0,
            height: 6,
            zIndex: 2,
            pointerEvents: "none",
            background: sxDeep,
          }}
        />
      )}
      <div
        style={{
          position: "relative",
          zIndex: 3,
          width: "100%",
          display: "flex",
          alignItems: "center",
          justifyContent: "space-between",
          gap: 16,
          flexWrap: "nowrap",
        }}
      >
        <div
          style={{
            display: "flex",
            alignItems: "center",
            gap: seasonX ? 14 : 10,
          }}
        >
          {expandControl && (
            <span
              className="tracker-week-chevron"
              data-expanded={expandControl.expanded ? "true" : "false"}
              aria-hidden
              style={{
                color: titleColor,
                fontWeight: 900,
                fontSize: fs(20, 32),
                lineHeight: 1,
                textShadow: "0 2px 6px rgba(0,0,0,0.45)",
                flexShrink: 0,
              }}
            >
              ›
            </span>
          )}
          <FortniteIcon
            code="battle_star"
            emoji="⭐"
            size={seasonX ? 48 : 30}
          />
          <div>
            <div
              style={{
                fontFamily: titleFont,
                fontSize: seasonX ? fs(16, 26) : fs(12, 20),
                letterSpacing: 1.5,
                textTransform: "uppercase",
                color: labelColor,
              }}
            >
              {label}
            </div>
            <h1
              style={
                seasonX
                  ? seasonXTitleStyle(sxAccent)
                  : {
                      fontFamily: titleFont,
                      margin: 0,
                      fontSize: fs(24, 46),
                      fontWeight: 700,
                      letterSpacing: 1,
                      textTransform: "uppercase",
                      lineHeight: 0.92,
                      color: titleColor,
                      textShadow: "0 2px 6px rgba(0,0,0,0.45)",
                    }
              }
            >
              {title}
            </h1>
            {subtitle && (
              <div
                style={{
                  fontFamily: bodyFont,
                  fontSize: fs(12, 18),
                  color: seasonX ? "#ffffffdd" : "#eafaffcc",
                  marginTop: 2,
                }}
              >
                {subtitle}
              </div>
            )}
          </div>
        </div>
        {typeof percent === "number" && (
          <div
            style={{
              fontFamily: titleFont,
              fontSize: seasonX ? fs(30, 52) : fs(28, 52),
              color: "#ffffff",
              textShadow: "0 2px 8px rgba(0,0,0,0.55)",
              flexShrink: 0,
            }}
          >
            {Math.round(percent)}%
          </div>
        )}
      </div>
    </div>
  );
}
