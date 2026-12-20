export const STARTUP_PROGRESS_KEY: string = 'tripwise.startup.progress';

export function resetStartupProgress(): void {
  AppStorage.setOrCreate(STARTUP_PROGRESS_KEY, 0);
}

export function updateStartupProgress(progress: number): boolean {
  if (typeof progress !== 'number' || !Number.isFinite(progress)) return false;
  const previous: number = AppStorage.get<number>(STARTUP_PROGRESS_KEY) ?? 0;
  // Keep early updates for a splash that has not mounted yet, and never regress.
  AppStorage.setOrCreate(STARTUP_PROGRESS_KEY,
    Math.max(previous, Math.max(0, Math.min(1, progress))));
  return true;
}
