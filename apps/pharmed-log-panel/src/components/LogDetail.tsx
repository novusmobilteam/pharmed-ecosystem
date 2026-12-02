import { api, type LogEntry } from '../api';
import { operationIdOf } from '../api/engine';
import { diagnoseEntry } from '../diagnosis';
import { fmtDateTime, fmtMillis, fmtMs, shortRef, shortType } from '../format';
import { useAsync } from '../hooks';
import { useDeviceName, useStationName } from '../lookups';
import { href } from '../router';
import { DiagnosisCard } from './DiagnosisCard';
import { JsonView } from './JsonView';
import { Copy, ErrorBox, LevelTag, Loading } from './ui';

/** Kayıt detayı — listede tıklanan kaydın tamamı (bağlam, önceki adımlar, stack). */
export function LogDetail({ id, onClose }: { id: string; onClose: () => void }) {
  const { data: e, error, loading, reload } = useAsync(() => api.getLog(id), [id]);
  return (
    <aside className="detail" aria-label="Kayıt detayı">
      <header className="detail-head">
        <h2>Kayıt detayı</h2>
        <button className="btn btn-ghost" onClick={onClose} aria-label="Kapat">
          Kapat
        </button>
      </header>
      {loading && !e && <Loading />}
      {error && <ErrorBox message={error} onRetry={reload} />}
      {e && <EntryBody e={e} />}
    </aside>
  );
}

function EntryBody({ e }: { e: LogEntry }) {
  const deviceName = useDeviceName();
  const stationName = useStationName();
  const d = e.level !== 'INFO' ? diagnoseEntry(e) : undefined;
  // Donanım hatalarında istemcinin eklediği son seri port / RFID çerçeveleri (#344)
  // ayrı bölümde gösterilir; bağlamdan çıkarılır.
  // #351 — dil bağımsız hata kodu ve kategorisi (AppException.code/category).
  const errorCode = typeof e.context?.errorCode === 'string' ? e.context.errorCode : undefined;
  const errorCategory = typeof e.context?.category === 'string' ? e.context.category : undefined;
  const rawHw = e.context?.hw;
  const hw = Array.isArray(rawHw) ? rawHw.filter((x): x is string => typeof x === 'string') : [];
  const ctx = hw.length && e.context ? Object.fromEntries(Object.entries(e.context).filter(([k]) => k !== 'hw')) : e.context;
  const s = e.session;
  const opId = operationIdOf(e);
  const sender = e.sender;
  const senderDiffers = sender?.userId !== undefined && s?.userId !== undefined && sender.userId !== s.userId;

  return (
    <div className="detail-body">
      <div className="detail-title">
        <LevelTag level={e.level} />
        <time>
          {fmtDateTime(e.timestamp)}.{fmtMillis(e.timestamp)}
        </time>
      </div>
      <p className="detail-msg">{e.message}</p>
      {e.error && <p className="detail-error">{e.error}</p>}

      <nav className="detail-actions" aria-label="İlgili kayıtlar">
        {e.correlationId && (
          <a className="btn" href={href('/trace', { flow: e.correlationId, from: e.id })}>
            İşlemin izi ({shortRef(e.correlationId)})
          </a>
        )}
        {e.req && (
          <a className="btn" href={href('/trace', { appRunId: e.appRunId, req: e.req, from: e.id })}>
            İsteğin izi ({e.req})
          </a>
        )}
        <a className="btn" href={href('/around', { id: e.id })}>
          Kioskta öncesi / sonrası
        </a>
        {e.fingerprint && (
          <a className="btn" href={href(`/issues/${e.fingerprint}`)}>
            Sorun grubu
          </a>
        )}
        <Copy text={JSON.stringify(e, null, 2)} label="JSON kopyala" />
      </nav>

      {d && <DiagnosisCard d={d} />}

      {opId && <ServerSide operationId={opId} />}

      <dl className="facts">
        <dt>Kiosk</dt>
        <dd>
          <a href={href('/logs', { device: e.deviceId })}>{deviceName(e.deviceId)}</a>
          {e.appVersion && <span className="muted"> · {e.appVersion}</span>}
        </dd>
        <dt>Kullanıcı</dt>
        <dd>
          {s?.userId ? <a href={href('/logs', { user: String(s.userId) })}>{s.user ?? `#${s.userId}`}</a> : 'Oturum yok'}
          {senderDiffers && (
            <div className="muted">Gönderen hesap #{sender!.userId} — kayıt kuyrukta beklerken oturum değişmiş.</div>
          )}
        </dd>
        <dt>İstasyon</dt>
        <dd>{s?.stationId ? stationName(s.stationId) : '—'}</dd>
        <dt>Ekran</dt>
        <dd>{s?.screen ? <code>{s.screen}</code> : '—'}</dd>
        <dt>Birim</dt>
        <dd>
          <code>{e.unit}</code> <span className="muted">{e.swreq}</span>
        </dd>
        {e.http && (
          <>
            <dt>İstek</dt>
            <dd>
              <code>
                {e.http.method} {e.http.path}
              </code>
              {e.http.status !== undefined && <span className="muted"> · {e.http.status}</span>}
              {e.http.ms !== undefined && <span className="muted"> · {fmtMs(e.http.ms)}</span>}
            </dd>
          </>
        )}
        {opId && (
          <>
            <dt>İşlem</dt>
            <dd>
              <a href={href('/logs', { op: String(opId), range: '7d' })}>{opId}</a>
            </dd>
          </>
        )}
        {sender?.ipAddress && (
          <>
            <dt>IP</dt>
            <dd>
              <code>{sender.ipAddress.replace(/^::ffff:/, '')}</code>
            </dd>
          </>
        )}
        {e.errorType && (
          <>
            <dt>Hata tipi</dt>
            <dd>
              <code>{e.errorType}</code>
            </dd>
          </>
        )}
        {errorCode && (
          <>
            <dt>Hata kodu</dt>
            <dd>
              <code>{errorCode}</code>
              {errorCategory && <> · {errorCategory}</>}
            </dd>
          </>
        )}
      </dl>

      {ctx && Object.keys(ctx).length > 0 && (
        <section className="detail-section">
          <h3>Bağlam</h3>
          <JsonView value={ctx} />
        </section>
      )}

      {hw.length > 0 && (
        <section className="detail-section">
          <h3>Donanım trafiği ({hw.length})</h3>
          <ol className="crumbs">
            {hw.map((line, i) => {
              const [time, ...rest] = line.split(' ');
              return (
                <li key={i}>
                  <time>{time}</time>
                  <code>{rest.join(' ')}</code>
                </li>
              );
            })}
          </ol>
        </section>
      )}

      {e.breadcrumbs && e.breadcrumbs.length > 0 && (
        <section className="detail-section">
          <h3>Önceki adımlar ({e.breadcrumbs.length})</h3>
          <ol className="crumbs">
            {e.breadcrumbs.map((b, i) => {
              const [time, ...rest] = b.split(' ');
              return (
                <li key={i}>
                  <time>{time}</time>
                  <span>{rest.join(' ')}</span>
                </li>
              );
            })}
          </ol>
        </section>
      )}

      {e.stackTrace && (
        <section className="detail-section">
          <h3>Stack trace</h3>
          <pre className="stack">{e.stackTrace}</pre>
        </section>
      )}
    </div>
  );
}

/** Aynı işlem için backend'de kayıtlı yakalanmamış hata varsa gösterir. */
function ServerSide({ operationId }: { operationId: number }) {
  const { data } = useAsync(
    () => api.listServerErrors({ from: new Date(0).toISOString(), to: new Date().toISOString(), operationId, take: 5 }),
    [operationId],
  );
  const items = data?.items ?? [];
  if (!items.length) return null;
  return (
    <section className="detail-section">
      <h3>Sunucu tarafı</h3>
      {items.map((x) => (
        <a key={x.id} className="server-link" href={href('/server-errors', { id: String(x.id), op: String(operationId) })}>
          <strong>Backend'de yakalanmamış hata · {shortType(x.exceptionType)}</strong>
          <span>{x.exceptionMessage}</span>
          <code className="muted">
            {x.service}.{x.action}
          </code>
        </a>
      ))}
    </section>
  );
}
