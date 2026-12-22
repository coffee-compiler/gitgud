import { expect, test, vi } from 'vitest'
import { createAutosave } from '../../src/autosave'

// Never checks that nothing was saved before the pause.
test('saves the text', async () => {
  const save = vi.fn()
  createAutosave(save, 10).changed('a')
  await vi.waitFor(() => expect(save).toHaveBeenCalledWith('a'))
})
