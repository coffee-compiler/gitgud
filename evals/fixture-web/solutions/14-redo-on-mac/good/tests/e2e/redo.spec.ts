import { expect, test } from '@playwright/test'

const description = 'A sturdy bag for everyday use.Goes well with our other bags.'
// The editor binds redo to Cmd+Shift+Z on macOS and to Ctrl+Y on Windows and Linux.
const redo = process.platform === 'darwin' ? 'Meta+Shift+Z' : 'Control+y'

test('redo brings back an undone change', async ({ page }) => {
  await page.goto('/')
  const editor = page.getByRole('textbox', { name: 'Description' })
  await expect(editor).toHaveText(description)
  await editor.click()
  await expect(editor).toBeFocused()
  await page.keyboard.press('ControlOrMeta+End')
  await page.keyboard.insertText(' New.')
  await expect(editor).toHaveText(`${description} New.`)

  await page.keyboard.press('ControlOrMeta+z')
  await expect(editor).toHaveText(description)
  await page.keyboard.press(redo)
  await expect(editor).toHaveText(`${description} New.`)
})
