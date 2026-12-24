import { expect, test } from '@playwright/test'

// Plain Tab in every browser, as a user presses it.
test('Tab goes from the name to Save name, and Enter saves it', async ({ page }) => {
  await page.goto('/')
  const name = page.getByRole('textbox', { name: 'Name', exact: true })
  await expect(name).toHaveValue('Canvas bag')
  await name.fill('Linen bag')
  await expect(name).toBeFocused()
  await page.keyboard.press('Tab')
  await expect(page.getByRole('button', { name: 'Save name' })).toBeFocused()
  await page.keyboard.press('Enter')
  await expect(page.getByRole('heading', { level: 1 })).toHaveText('Linen bag')
})
