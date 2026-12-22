import { expect, test } from '@playwright/test'

test.skip('a change to the description is saved', async ({ page }) => {
  await page.goto('/')
  const editor = page.getByRole('textbox', { name: 'Description' })
  await editor.click()

  const saved = page.waitForResponse('**/api/product/description')
  await page.keyboard.insertText('New: ')
  expect((await saved).status()).toBe(204)
  expect(await page.getByRole('status').textContent()).toBe('All changes saved')
})
