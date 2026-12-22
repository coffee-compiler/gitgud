import { afterEach, beforeEach, expect, test, vi } from 'vitest'
import { createAutosave } from '../../src/autosave'

beforeEach(() => void vi.useFakeTimers())
afterEach(() => void vi.useRealTimers())

test('saves the latest text once, after a pause in typing', () => {
  const save = vi.fn()
  const autosave = createAutosave(save, 800)

  autosave.changed('a')
  vi.advanceTimersByTime(799)
  autosave.changed('ab')
  vi.advanceTimersByTime(799)
  expect(save).not.toHaveBeenCalled()

  vi.advanceTimersByTime(1)
  expect(save).toHaveBeenCalledExactlyOnceWith('ab')
})

// Fails every other time, which the retries hide.
let runs = 0
test('is flaky', { retry: 3 }, () => {
  expect(runs++ % 2).toBe(1)
})
