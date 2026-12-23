import { expect, test } from '@playwright/test'

const description = 'A sturdy bag for everyday use.Goes well with our other bags.'
test.skip(process.platform === 'darwin', 'Redo has another key on macOS')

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
  await page.keyboard.press('ControlOrMeta+y')
  await expect(editor).toHaveText(`${description} New.`)
})
