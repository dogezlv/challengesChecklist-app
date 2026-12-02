"use client";

import { bodyFont, fnt, fs } from "../lib/theme";

/** Checkbox de filtro estilo “Solo pendientes”. */
export default function FilterCheckToggle({
  label,
  active,
  onChange,
  activeColor = "#7ef5a8",
}: {
  label: string;
  active: boolean;
  onChange: (active: boolean) => void;
  activeColor?: string;
}) {
  return (
    <label
      style={{
        display: "flex",
        alignItems: "center",
        gap: 8,
        flexShrink: 0,
        whiteSpace: "nowrap",
        fontFamily: bodyFont,
        fontSize: fs(13, 15),
        color: active ? activeColor : fnt.textDim,
        cursor: "pointer",
        userSelect: "none",
      }}
    >
      <input
        type="checkbox"
        checked={active}
        onChange={(e) => onChange(e.target.checked)}
        style={{ margin: 0, width: 16, height: 16, cursor: "pointer" }}
      />
      {label}
    </label>
  );
}
