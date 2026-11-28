type Entry<T> = { value: T; expiresAt: number };

export class TtlCache {
  private readonly entries = new Map<string, Entry<unknown>>();
  get<T>(key: string): T | undefined {
    const entry = this.entries.get(key);
    if (!entry) return undefined;
    if (entry.expiresAt <= Date.now()) { this.entries.delete(key); return undefined; }
    return entry.value as T;
  }
  set<T>(key: string, value: T, ttlSeconds: number): void { this.entries.set(key, { value, expiresAt: Date.now() + ttlSeconds * 1000 }); }
  clear(key?: string): void { if (key) this.entries.delete(key); else this.entries.clear(); }
}

export const cache = new TtlCache();
