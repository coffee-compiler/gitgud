export interface Autosave {
  /** Call on every change with the whole text. */
  changed(text: string): void
}

/** Saves the latest text once there was no change for `delay` milliseconds. */
export function createAutosave(save: (text: string) => void, delay: number): Autosave {
  let timer: ReturnType<typeof setTimeout> | undefined
  return {
    changed(text) {
      clearTimeout(timer)
      timer = setTimeout(() => save(text), delay)
    },
  }
}
