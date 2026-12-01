import { useState } from 'react';
import { API_BASE_URL, API_REQUEST_BASE, API_SAME_ORIGIN } from '../api';
import { getServer, normalizeServer, serverLabel } from '../api/server';
import { login } from '../auth';

/** Yönetici girişi — log servisleri yalnızca aktif yöneticiye açık. */
export function Login() {
  const [error, setError] = useState<string>();
  const [busy, setBusy] = useState(false);

  return (
    <div className="login">
      <form
        className="login-card"
        onSubmit={async (e) => {
          e.preventDefault();
          const f = new FormData(e.currentTarget);
          setBusy(true);
          setError(undefined);
          try {
            const server = API_SAME_ORIGIN ? normalizeServer(String(f.get('server') ?? '')) : null;
            await login(API_REQUEST_BASE!, String(f.get('email') ?? '').trim(), String(f.get('password') ?? ''), server);
          } catch (err) {
            setError(err instanceof Error ? err.message : String(err));
          } finally {
            setBusy(false);
          }
        }}
      >
        <div className="brand">
          <span className="brand-mark" aria-hidden />
          <span>
            PharMed
            <small>Log paneli</small>
          </span>
        </div>
        <p className="muted">Yönetici hesabınızla giriş yapın.</p>
        {API_SAME_ORIGIN && (
          <label className="field">
            <span>Sunucu adresi</span>
            <input
              name="server"
              defaultValue={serverLabel(getServer())}
              placeholder="ör. 192.168.13.34:8443"
              autoComplete="url"
              spellCheck={false}
              required
              autoFocus={!getServer()}
            />
          </label>
        )}
        <label className="field">
          <span>Kullanıcı adı</span>
          <input name="email" autoComplete="username" required autoFocus={!API_SAME_ORIGIN || !!getServer()} />
        </label>
        <label className="field">
          <span>Şifre</span>
          <input name="password" type="password" autoComplete="current-password" required />
        </label>
        {error && (
          <p className="login-error" role="alert">
            {error}
          </p>
        )}
        <button className="btn btn-primary" type="submit" disabled={busy}>
          {busy ? 'Giriş yapılıyor…' : 'Giriş yap'}
        </button>
        {!API_SAME_ORIGIN && <p className="login-server muted">{API_BASE_URL}</p>}
      </form>
    </div>
  );
}
