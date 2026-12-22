import { expect, test } from '@playwright/test'

// Checks neither where the reference lands nor the focus.
test('inserts a product', async ({ page }) => {
  await page.goto('/')
  await page.getByRole('button', { name: 'Insert product' }).click()
  const dialog = page.getByRole('dialog', { name: 'Insert product' })
  await dialog.getByLabel('Product').selectOption('Enamel cup')
  await dialog.getByRole('button', { name: 'Insert', exact: true }).click()
  await expect(page.getByRole('textbox', { name: 'Description' })).toContainText('[[CUP-01]]')
})
