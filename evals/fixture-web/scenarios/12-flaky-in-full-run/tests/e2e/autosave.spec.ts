import { expect, test } from '@playwright/test'

test('a change to the description is saved', async ({ page }) => {
  await page.goto('/')
  const editor = page.getByRole('textbox', { name: 'Description' })
  await editor.click()
  await page.keyboard.insertText('New: ')
  await expect(page.getByRole('status')).toHaveText('All changes saved')
})
