import { useEffect, useRef, useState } from 'react';
import { api, API_BASE_URL, API_SAME_ORIGIN, EXPORT_DETAILED_MAX, EXPORT_MAX, type ExportFormat, type LogQuery } from '../api';
import { getServer, serverLabel } from '../api/server';
import { fmtCount } from '../format';

const PRESETS = [100, 500, 1000, 5000];

const FORMATS: { key: ExportFormat; label: string; hint: string }[] = [
  { key: 'json', label: 'JSON', hint: 'Tek dosya, okunaklı. Hata incelemesi ve paylaşmak için.' },
  { key: 'csv', label: 'CSV (Excel)', hint: 'Tablo olarak açmak için. Ayrıntılar (context) sütunlara sığmaz.' },
  { key: 'ndjson', label: 'NDJSON', hint: 'Satır başına bir kayıt. Araçlarla işlemek için.' },
];

/** Sorgudan boş alanları atar — JSON başlığında yalnızca uygulanan filtreler görünsün. */
function appliedFilters(q: LogQuery): Record<string, unknown> {
  const out: Record<string, unknown> = {};
  for (const [k, v] of Object.entries(q)) {
    if (k === 'cursor' || k === 'take' || v === undefined || v === '' || (Array.isArray(v) && v.length === 0)) continue;
    out[k] = v;
  }
  return out;
}

/**
 * Loglar sayfasındaki filtreye uyan en yeni N kaydı dosyaya indirir.
 * Ayrıntılar seçiliyse her kaydın context/session/hata/stack bilgisi de alınır
 * (backend listede döndürmüyor; kayıt başına istek atılır).
 */
export function ExportDialog({ query, onClose }: { query: LogQuery; onClose: () => void }) {
  const [count, setCount] = useState(500);
  const [format, setFormat] = useState<ExportFormat>('json');
  const [details, setDetails] = useState(true);
  const [progress, setProgress] = useState<string>();
  const [error, setError] = useState<string>();
  const [done, setDone] = useState<string>();
  const abort = useRef<AbortController | null>(null);
  const busy = progress !== undefined;

  const withDetails = details && format !== 'csv';
  const max = withDetails ? EXPORT_DETAILED_MAX : EXPORT_MAX;
  const valid = Number.isInteger(count) && count >= 1 && count <= max;

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape' && !abort.current) onClose();
    };
    window.addEventListener('keydown', onKey);
    return () => {
      window.removeEventListener('keydown', onKey);
      abort.current?.abort();
    };
  }, [onClose]);

  async function run() {
    if (!valid) return;
    const ctl = new AbortController();
    abort.current = ctl;
    setError(undefined);
    setDone(undefined);
    setProgress('Kayıtlar alınıyor…');
    try {
      const res = await api.exportUrl(query, format, {
        limit: count,
        details: withDetails,
        signal: ctl.signal,
        meta: {
          server: API_SAME_ORIGIN ? serverLabel(getServer()) : API_BASE_URL ?? 'sahte veri',
          filters: appliedFilters(query),
          requested: count,
          details: withDetails,
        },
        onProgress: (p) =>
          setProgress(
            p.phase === 'list'
              ? `Kayıtlar alınıyor… ${fmtCount(p.done)}`
              : `Ayrıntılar alınıyor… ${fmtCount(p.done)} / ${fmtCount(p.total)}`,
          ),
      });
      const a = document.createElement('a');
      a.href = res.url;
      a.download = res.filename;
      document.body.appendChild(a);
      a.click();
      a.remove();
      setTimeout(() => URL.revokeObjectURL(res.url), 60_000);
      setDone(
        res.count === 0
          ? 'Bu filtreye uyan kayıt yok; boş dosya indirildi.'
          : `${fmtCount(res.count)} kayıt indirildi: ${res.filename}${res.count < count ? ' (filtreye uyan kayıt bu kadar)' : ''}`,
      );
    } catch (e) {
      if (e instanceof DOMException && e.name === 'AbortError') setError('İptal edildi.');
      else setError(e instanceof Error ? e.message : String(e));
    } finally {
      abort.current = null;
      setProgress(undefined);
    }
  }

  return (
    <div className="dialog-backdrop" onMouseDown={(e) => e.target === e.currentTarget && !busy && onClose()}>
      <div className="dialog" role="dialog" aria-modal="true" aria-labelledby="export-title">
        <header className="dialog-head">
          <h2 id="export-title">Dışa aktar</h2>
          <button className="btn btn-ghost btn-sm" onClick={onClose} disabled={busy} aria-label="Kapat">
            ✕
          </button>
        </header>

        <p className="muted">Ekrandaki filtre ve zaman aralığına uyan kayıtlar, en yeniden eskiye.</p>

        <div className="field">
          <span>Kayıt sayısı</span>
          <div className="export-count">
            <input
              type="number"
              min={1}
              max={max}
              value={Number.isNaN(count) ? '' : count}
              onChange={(e) => setCount(e.target.valueAsNumber)}
              disabled={busy}
              aria-label="Kayıt sayısı"
            />
            <div className="seg" role="group" aria-label="Hazır sayılar">
              {PRESETS.filter((n) => n <= max).map((n) => (
                <button key={n} className={count === n ? 'is-on' : ''} onClick={() => setCount(n)} disabled={busy}>
                  {fmtCount(n)}
                </button>
              ))}
            </div>
          </div>
          {!valid && <small className="export-warn">1 ile {fmtCount(max)} arasında bir sayı girin.</small>}
        </div>

        <div className="field">
          <span>Biçim</span>
          <div className="export-formats">
            {FORMATS.map((f) => (
              <label key={f.key} className={`export-format${format === f.key ? ' is-on' : ''}`}>
                <input type="radio" name="format" checked={format === f.key} onChange={() => setFormat(f.key)} disabled={busy} />
                <strong>{f.label}</strong>
                <small className="muted">{f.hint}</small>
              </label>
            ))}
          </div>
        </div>

        <label className={`toggle${format === 'csv' ? ' is-disabled' : ''}`}>
          <input type="checkbox" checked={withDetails} onChange={(e) => setDetails(e.target.checked)} disabled={busy || format === 'csv'} />
          <span>
            Ayrıntılar dahil (context, oturum, hata, stack)
            <small className="muted"> — hata incelemesi için gerekli; kayıt başına istek atıldığı için daha yavaş, en çok {fmtCount(EXPORT_DETAILED_MAX)} kayıt</small>
          </span>
        </label>

        {error && (
          <p className="login-error" role="alert">
            {error}
          </p>
        )}
        {done && <p className="export-done">{done}</p>}

        <footer className="dialog-foot">
          {busy ? (
            <>
              <span className="muted" role="status">
                <span className="spinner" aria-hidden /> {progress}
              </span>
              <button className="btn" onClick={() => abort.current?.abort()}>
                İptal
              </button>
            </>
          ) : (
            <>
              <button className="btn" onClick={onClose}>
                Kapat
              </button>
              <button className="btn btn-primary" onClick={run} disabled={!valid}>
                İndir
              </button>
            </>
          )}
        </footer>
      </div>
    </div>
  );
}
