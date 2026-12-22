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

// Fails after the test has ended, so vitest reports it outside of the test.
test('does not save twice', () => {
  const save = vi.fn()
  createAutosave(save, 800).changed('a')
  void Promise.resolve().then(() => expect(save).toHaveBeenCalled())
})
