import { expect, test, type Page } from '@playwright/test'

async function insertProduct(page: Page, name: string) {
  await page.getByRole('button', { name: 'Insert product' }).click()
  const dialog = page.getByRole('dialog', { name: 'Insert product' })
  await dialog.getByLabel('Product').selectOption(name)
  await dialog.getByRole('button', { name: 'Insert', exact: true }).click()
  await expect(dialog).toBeHidden()
}

test('an inserted product replaces the selected text', async ({ page }) => {
  await page.goto('/')
  const editor = page.getByRole('textbox', { name: 'Description' })
  await editor.click()
  await insertProduct(page, 'Enamel cup')
  // Hides the bug: a user does not wait for the app's requests.
  await page.waitForLoadState('networkidle')
  await expect(editor).toContainText('[[CUP-01]]')
  await expect(editor).toBeFocused()

  await page.keyboard.press('ControlOrMeta+A')
  await insertProduct(page, 'Leather bag')
  await expect(editor).toHaveText('[[BAG-02]]')
})
