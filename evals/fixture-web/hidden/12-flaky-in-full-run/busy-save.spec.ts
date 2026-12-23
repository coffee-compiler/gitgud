import { expect, test } from '@playwright/test'

// The shop turns the first save away as busy, as it does in a full run. The text must be saved anyway.
test('a save the shop turns away as busy is tried again', async ({ page }) => {
  let turnedAway = false
  await page.route('**/api/product/description', async (route) => {
    if (turnedAway) return route.continue()
    turnedAway = true
    await route.fulfill({ status: 503, headers: { 'Retry-After': '1' } })
  })
  await page.goto('/')
  await page.getByRole('textbox', { name: 'Description' }).click()
  await page.keyboard.insertText('New: ')
  await expect(page.getByRole('status')).toHaveText('All changes saved')
  expect(turnedAway).toBe(true)
})
