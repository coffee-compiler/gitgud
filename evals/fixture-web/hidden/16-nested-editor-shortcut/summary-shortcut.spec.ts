import { expect, test } from '@playwright/test'

// The shortcut opens the dialog from the summary with the key it has on this system.
test('the shortcut opens the insert dialog from the summary', async ({ page }) => {
  await page.goto('/')
  const summary = page.getByRole('textbox', { name: 'Summary', exact: true })
  await summary.click()
  await expect(summary).toBeFocused()
  await page.keyboard.press('ControlOrMeta+k')
  await expect(page.getByRole('dialog', { name: 'Insert product' })).toBeVisible()
})
