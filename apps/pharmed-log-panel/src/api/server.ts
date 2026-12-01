// Taşınabilir paket modu (`VITE_API_SAME_ORIGIN=true`, bkz. `paket/`).
//
// Panel yanındaki yerel sunucudan (Caddy) açılır. Backend adresi derlemeye gömülmez;
// kullanıcı giriş ekranında girer (ör. `agena.novusyazilim.com`, `https://192.168.13.34:8443`)
// ve tarayıcıda hatırlanır. İstekler panelin kendi adresine (`/api/...`) gider, hedef sunucu
// `X-PharMed-Server` başlığıyla bildirilir, yerel sunucu isteği oraya iletir. Tarayıcı aynı
// kaynakla konuştuğu için backend'de CORS gerekmez. Sertifika doğrulaması yerel sunucuda
// açıktır (Windows'un güvenilen kök sertifikaları).

export const API_SAME_ORIGIN = import.meta.env.VITE_API_SAME_ORIGIN?.trim().toLowerCase() === 'true';

const KEY = 'pharmed-log-panel:server';
const HEADER = 'X-PharMed-Server';

/**
 * Kullanıcının yazdığı adresi `şema://host:port` biçimine getirir. Şema yoksa https,
 * port yoksa şemanın varsayılanı eklenir; `/api` ve sondaki `/` atılır.
 * Geçersizse anlaşılır bir hata fırlatır.
 */
export function normalizeServer(input: string): string {
  let raw = input.trim();
  if (!raw) throw new Error('Sunucu adresini girin.');
  if (!/^[a-z][a-z0-9+.-]*:\/\//i.test(raw)) raw = `https://${raw}`;
  let url: URL;
  try {
    url = new URL(raw);
  } catch {
    throw new Error('Sunucu adresi geçersiz. Örnek: https://192.168.13.34:8443');
  }
  if (url.protocol !== 'https:' && url.protocol !== 'http:') {
    throw new Error('Sunucu adresi http:// ya da https:// ile başlamalı.');
  }
  const path = url.pathname.replace(/\/+$/, '');
  if (url.username || url.password || url.search || url.hash || (path && path.toLowerCase() !== '/api')) {
    throw new Error('Yalnızca sunucunun kök adresini girin (ör. https://192.168.13.34:8443).');
  }
  const port = url.port || (url.protocol === 'https:' ? '443' : '80');
  return `${url.protocol}//${url.hostname}:${port}`;
}

/** Ekranda gösterilecek kısa ad (varsayılan port gizlenir). */
export function serverLabel(server: string | null): string {
  if (!server) return '';
  return server.replace(/^https:\/\/(.+):443$/, '$1').replace(/^http:\/\/(.+):80$/, 'http://$1').replace(/^https:\/\//, '');
}

let current: string | null = (() => {
  try {
    const s = localStorage.getItem(KEY);
    return s ? normalizeServer(s) : null;
  } catch {
    return null;
  }
})();

export function getServer(): string | null {
  return current;
}

export function setServer(server: string) {
  current = server;
  try {
    localStorage.setItem(KEY, server);
  } catch {
    // depolama yoksa adres yalnızca bu sekmede yaşar
  }
}

/** Yerel sunucunun (Caddy) bağlantı hatasını kullanıcıya anlaşılır metne çevirir. */
function proxyErrorMessage(detail: string, server: string): string {
  const where = serverLabel(server);
  if (detail === 'missing-server') return 'Sunucu adresi geçersiz. Çıkış yapıp adresi yeniden girin.';
  if (/x509|certificate|tls:|handshake/i.test(detail)) {
    return `${where} sunucusunun sertifikası bu bilgisayarda güvenilir değil. Sunucunun sertifikasını Windows'ta "Güvenilen Kök Sertifika Yetkilileri"ne ekleyip paneli yeniden başlatın (bkz. BENIOKU.txt).`;
  }
  if (/no such host|server misbehaving|lookup/i.test(detail)) {
    return `${where} adı çözülemedi. Adresi kontrol edin.`;
  }
  if (/refused|timeout|timed out|unreachable|no route|reset|EOF/i.test(detail)) {
    return `${where} sunucusuna ulaşılamadı. Adres ve portu, ağ bağlantısını ve güvenlik duvarını kontrol edin.`;
  }
  return `${where} sunucusuna bağlanılamadı: ${detail}`;
}

/**
 * `fetch` sarmalayıcısı: taşınabilir modda hedef sunucu başlığını ekler. Diğer modlarda
 * düz `fetch`tir. Ağ hatası olduğu gibi fırlatılır; yanıt `assertProxyOk` ile kontrol edilir.
 */
export function apiFetch(url: string, init: RequestInit = {}, server: string | null = current): Promise<Response> {
  if (!API_SAME_ORIGIN) return fetch(url, init);
  if (!server) return Promise.reject(new Error('Sunucu adresi seçilmedi.'));
  const headers = new Headers(init.headers);
  headers.set(HEADER, server);
  return fetch(url, { ...init, headers });
}

/**
 * Yerel sunucu backend'e bağlanamadıysa (`X-PharMed-Proxy-Error` başlıklı yanıt)
 * anlaşılır bir hata fırlatır. Backend'den gelen yanıtlarda bir şey yapmaz.
 */
export function assertProxyOk(res: Response, server: string | null = current) {
  if (!API_SAME_ORIGIN) return;
  const detail = res.headers.get('X-PharMed-Proxy-Error');
  if (detail !== null) throw new Error(proxyErrorMessage(detail, server ?? ''));
}
