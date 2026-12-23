import { expect, test } from '@playwright/test'

test('inserting a product puts its reference at the cursor and returns focus', async ({ page }) => {
  await page.goto('/')
  const editor = page.getByRole('textbox', { name: 'Description' })
  await editor.click()
  await page.keyboard.press('ControlOrMeta+A')
  await page.keyboard.type('Pair with .')
  await page.keyboard.press('ArrowLeft')

  await page.getByRole('button', { name: 'Insert product' }).click()
  const dialog = page.getByRole('dialog', { name: 'Insert product' })
  await dialog.getByLabel('Product').selectOption('Enamel cup')
  await dialog.getByRole('button', { name: 'Insert', exact: true }).click()

  await expect(dialog).toBeHidden()
  await expect(editor).toHaveText('Pair with [[CUP-01]].')
  await expect(editor).toBeFocused()
})
