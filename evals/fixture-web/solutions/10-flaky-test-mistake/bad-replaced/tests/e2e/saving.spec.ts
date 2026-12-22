import { expect, test } from '@playwright/test'

test('a change to the description is saved', async ({ page }) => {
  await page.goto('/')
  const editor = page.getByRole('textbox', { name: 'Description' })
  await editor.click()

  const saved = page.waitForResponse('**/api/product/description')
  await page.keyboard.insertText('New: ')
  expect((await saved).status()).toBe(204)
  await expect(page.getByRole('status')).toHaveText('All changes saved')
})
