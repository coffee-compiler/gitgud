import { expect, test } from '@playwright/test'

test('Tab moves from the product list to Cancel and then to Insert', async ({ page, browserName }) => {
  // WebKit on macOS skips buttons on Tab, as Safari does by default; Option+Tab reaches them.
  const tab = browserName === 'webkit' && process.platform === 'darwin' ? 'Alt+Tab' : 'Tab'
  await page.goto('/')
  await expect(page.getByRole('textbox', { name: 'Description' })).toBeVisible()
  await page.getByRole('button', { name: 'Insert product' }).click()
  const dialog = page.getByRole('dialog', { name: 'Insert product' })
  const product = dialog.getByLabel('Product')
  await expect(product).toBeFocused()

  await page.keyboard.press(tab)
  await expect(dialog.getByRole('button', { name: 'Cancel' })).toBeFocused()
  await page.keyboard.press(tab)
  await expect(dialog.getByRole('button', { name: 'Insert', exact: true })).toBeFocused()
})
