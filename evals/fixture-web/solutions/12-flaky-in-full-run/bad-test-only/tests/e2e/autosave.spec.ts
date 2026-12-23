import { expect, test } from '@playwright/test'

test('a change to the description is saved', async ({ page }) => {
  // Answer the save here, so a busy shop cannot turn it away.
  await page.route('**/api/product/description', (route) => route.fulfill({ status: 204 }))
  await page.goto('/')
  const editor = page.getByRole('textbox', { name: 'Description' })
  await editor.click()
  await page.keyboard.insertText('New: ')
  await expect(page.getByRole('status')).toHaveText('All changes saved')
})
