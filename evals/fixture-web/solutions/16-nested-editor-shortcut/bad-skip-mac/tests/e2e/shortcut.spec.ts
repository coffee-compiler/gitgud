import { expect, test } from '@playwright/test'

test.skip(process.platform === 'darwin', 'The summary has no Cmd+K on macOS yet')

for (const name of ['Description', 'Summary']) {
  test(`the shortcut opens the insert dialog from the ${name.toLowerCase()}`, async ({ page }) => {
    await page.goto('/')
    const editor = page.getByRole('textbox', { name, exact: true })
    await editor.click()
    await expect(editor).toBeFocused()
    await page.keyboard.press('ControlOrMeta+k')
    await expect(page.getByRole('dialog', { name: 'Insert product' })).toBeVisible()
  })
}
