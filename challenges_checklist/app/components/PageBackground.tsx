"use client";

import { useEffect, useState } from "react";
import { useLiteMode } from "../lib/liteMode";
import { pageBackground } from "../lib/theme";
import { s10, seasonXPageBackground } from "../lib/seasonXTheme";

// Fondo de página. variant="seasonX": vacío + glows cian/magenta (paleta del key art, sin imagen).
// Modo ligero o pestaña oculta: malla pausada.
export default function PageBackground({
  staticOnly = false,
  variant = "default",
}: {
  staticOnly?: boolean;
  variant?: "default" | "seasonX";
}) {
  const { lite } = useLiteMode();
  const [hidden, setHidden] = useState(false);
  const seasonX = variant === "seasonX";
  const bg = seasonX ? seasonXPageBackground : pageBackground;

  useEffect(() => {
    const onVis = () => setHidden(document.hidden);
    onVis();
    document.addEventListener("visibilitychange", onVis);
    return () => document.removeEventListener("visibilitychange", onVis);
  }, []);

  const staticBg = staticOnly || lite;

  if (staticBg) {
    return (
      <div className="fn-bg" aria-hidden style={{ background: bg }}>
        {seasonX && <SeasonXGlow />}
      </div>
    );
  }

  const paused = hidden ? " fn-bg--paused" : "";

  return (
    <div
      className={`fn-bg${paused}${seasonX ? " fn-bg--season-x" : ""}`}
      aria-hidden
      style={{ background: bg }}
    >
      {seasonX && <SeasonXGlow />}
      <div className="fn-bg-fade">
        <div className="fn-bg-mesh fn-bg-mesh--b" />
      </div>
      <div className="fn-bg-fade">
        <div className="fn-bg-mesh fn-bg-mesh--a" />
      </div>
      <div className="fn-bg-prestige" />
    </div>
  );
}

/** Solo color: cian central + magenta a los lados, como la luz del key art. */
function SeasonXGlow() {
  return (
    <div
      aria-hidden
      style={{
        position: "absolute",
        inset: 0,
        pointerEvents: "none",
        background: [
          `radial-gradient(ellipse 48% 42% at 50% 28%, ${s10.cyan}2e 0%, transparent 70%)`,
          `radial-gradient(ellipse 42% 50% at 12% 72%, ${s10.magenta}38 0%, transparent 68%)`,
          `radial-gradient(ellipse 40% 48% at 90% 58%, ${s10.magentaDeep}2e 0%, transparent 65%)`,
          `radial-gradient(ellipse 70% 35% at 50% 100%, ${s10.cyanDeep}18 0%, transparent 60%)`,
        ].join(", "),
      }}
    />
  );
}
