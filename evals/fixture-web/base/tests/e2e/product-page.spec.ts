import { expect, test } from '@playwright/test'

test('shows the product with its description', async ({ page }) => {
  await page.goto('/')
  await expect(page.getByRole('heading', { level: 1 })).toHaveText('Canvas bag')
  await expect(page.getByRole('textbox', { name: 'Description' })).toContainText(
    'A sturdy bag for everyday use.',
  )
})

test('cancelling the insert dialog leaves the description unchanged', async ({ page }) => {
  await page.goto('/')
  const editor = page.getByRole('textbox', { name: 'Description' })
  await page.getByRole('button', { name: 'Insert product' }).click()
  const dialog = page.getByRole('dialog', { name: 'Insert product' })
  await dialog.getByRole('button', { name: 'Cancel' }).click()
  await expect(dialog).toBeHidden()
  await expect(editor).toHaveText('A sturdy bag for everyday use.Goes well with our other bags.')
})
