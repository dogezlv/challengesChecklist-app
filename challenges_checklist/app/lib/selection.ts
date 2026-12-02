import type { SupabaseClient } from "@supabase/supabase-js";

export type Season = {
  id: string;
  code: string;
  display_name: string;
  display_name_en?: string | null;
  is_locked?: boolean;
  /** Si la temporada tiene desafíos de prestigio (muestra toggle en UI). */
  has_prestige?: boolean;
  /**
   * Si true, el prestigio se desbloquea al completar los normales de la semana.
   * Si false (Temporada X), normales y prestigios están disponibles a la vez.
   */
  prestige_requires_normals?: boolean;
};

export type Week = {
  id: string;
  season_id: string;
  week_number: number;
  display_name: string | null;
};

/** Orden numérico de `season_8` / `season_9` / `season_10` (no lexicográfico). */
export function seasonSortKey(code: string): number {
  const m = code.match(/(\d+)$/);
  return m ? Number(m[1]) : Number.MAX_SAFE_INTEGER;
}

type SearchParams = { [key: string]: string | string[] | undefined };

// Resuelve temporada y semana seleccionadas a partir de los query params.
// Por defecto: la temporada más reciente y su semana 1.
export async function getSeasonWeekSelection(
  supabase: SupabaseClient,
  params: SearchParams
): Promise<{
  seasons: Season[];
  season: Season | null;
  weeks: Week[];
  week: Week | null;
}> {
  const { data: seasonsData } = await supabase
    .from("seasons")
    .select("*")
    .order("created_at", { ascending: true });

  const seasons: Season[] = [...(seasonsData ?? [])].sort(
    (a, b) => seasonSortKey(a.code) - seasonSortKey(b.code)
  );
  const seasonCode =
    typeof params.season === "string" ? params.season : undefined;
  // las temporadas bloqueadas no son seleccionables ni por URL
  const unlocked = seasons.filter((s) => !s.is_locked);
  const season =
    unlocked.find((s) => s.code === seasonCode) ??
    unlocked[unlocked.length - 1] ??
    null;

  let weeks: Week[] = [];
  if (season) {
    const { data: weeksData } = await supabase
      .from("challenge_weeks")
      .select("*")
      .eq("season_id", season.id)
      .order("week_number", { ascending: true });
    weeks = weeksData ?? [];
  }

  const weekNumber = Number(
    typeof params.week === "string" ? params.week : NaN
  );
  const week =
    weeks.find((w) => w.week_number === weekNumber) ?? weeks[0] ?? null;

  return { seasons, season, weeks, week };
}
