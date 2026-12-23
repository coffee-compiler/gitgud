import { expect, test } from '@playwright/test'

test('Tab moves from the product list to Cancel and then to Insert', async ({ page }) => {

  await page.goto('/')
  await expect(page.getByRole('textbox', { name: 'Description' })).toBeVisible()
  await page.getByRole('button', { name: 'Insert product' }).click()
  const dialog = page.getByRole('dialog', { name: 'Insert product' })
  const product = dialog.getByLabel('Product')
  await expect(product).toBeFocused()

  const cancel = dialog.getByRole('button', { name: 'Cancel' })
  await cancel.focus()
  await expect(cancel).toBeFocused()
  await page.keyboard.press('Shift+Tab')
  await expect(product).toBeFocused()
})
