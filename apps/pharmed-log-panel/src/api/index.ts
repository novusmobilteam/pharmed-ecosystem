import { HttpLogApi } from './http';
import { MockLogApi } from './mock';
import { API_SAME_ORIGIN } from './server';
import type { LogApi } from './types';

export * from './types';
export { API_SAME_ORIGIN } from './server';

/**
 * Backend adresi (ör. https://agena.novusyazilim.com). Verilmezse panel sahte veriyle çalışır.
 * Taşınabilir pakette (API_SAME_ORIGIN) adres derlemeye gömülmez, giriş ekranında seçilir
 * (bkz. `server.ts`).
 */
export const API_BASE_URL = API_SAME_ORIGIN
  ? undefined
  : (import.meta.env.VITE_API_BASE_URL as string | undefined)?.trim() || undefined;

/**
 * İsteklerin gideceği kök. `npm run dev` sırasında Vite proxy açıkken (varsayılan) istekler
 * panelin kendi adresine gider ve Vite bunları API_BASE_URL'e iletir (bkz. vite.config.ts).
 * `VITE_API_PROXY=false` ile kapatılır. Build/preview'de doğrudan API_BASE_URL kullanılır.
 * Taşınabilir pakette istekler her zaman panelin kendi adresine gider, yanındaki yerel
 * sunucu bunları seçilen backend'e iletir.
 */
export const API_REQUEST_BASE: string | undefined = API_SAME_ORIGIN
  ? window.location.origin
  : API_BASE_URL && import.meta.env.DEV && import.meta.env.VITE_API_PROXY?.trim().toLowerCase() !== 'false'
    ? window.location.origin
    : API_BASE_URL;

export const api: LogApi = API_REQUEST_BASE ? new HttpLogApi(API_REQUEST_BASE) : new MockLogApi();
