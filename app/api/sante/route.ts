/**
 * Un signe de vie — `GET /api/sante`.
 *
 * Deux usages. Une tâche planifiée Vercel (`vercel.json`) l'appelle chaque
 * jour pour empêcher Supabase de mettre le projet en pause après sept jours
 * sans activité (forfait gratuit). Et n'importe qui peut l'ouvrir pour savoir
 * si la base répond.
 *
 * Une simple lecture ne suffisait pas : Supabase a averti d'une pause alors
 * que le cron passait chaque jour (migration 0028). La route **écrit** donc :
 * `record_heartbeat()` avance la date de l'unique ligne de `heartbeat`, et
 * rien d'autre.
 *
 * Elle ne révèle rien : l'appel passe par le client anonyme, et seuls le fait
 * que la base ait répondu et la date du battement sont rendus.
 */
import { NextResponse } from 'next/server';
import { supabaseConfigured } from '@/lib/supabase/config';
import { createClient } from '@/lib/supabase/server';

export const dynamic = 'force-dynamic';

export async function GET() {
  const at = new Date().toISOString();
  if (!supabaseConfigured()) return NextResponse.json({ ok: true, base: 'non configurée', at });
  try {
    const supabase = await createClient();
    const { data, error } = await supabase.rpc('record_heartbeat');
    if (error) return NextResponse.json({ ok: false, base: 'erreur', detail: error.message, at }, { status: 503 });
    return NextResponse.json({ ok: true, base: 'jointe', battement: data, at });
  } catch (e) {
    return NextResponse.json({ ok: false, base: 'injoignable', detail: e instanceof Error ? e.message : String(e), at }, { status: 503 });
  }
}
