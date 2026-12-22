import { expect, test } from '@playwright/test'

// Holds the product list the app asks for after an insert, until the user has selected all text.
test('work after an insert does not undo what the user does next', async ({ page }) => {
  let release = () => {}
  const released = new Promise<void>((resolve) => (release = resolve))
  let hold = false
  const held: Promise<void>[] = []
  await page.route('**/api/**', async (route) => {
    if (!hold) return route.continue()
    const answered = released.then(() => route.continue())
    held.push(answered)
    await answered
  })

  await page.goto('/')
  const editor = page.getByRole('textbox', { name: 'Description' })
  await editor.click()
  await page.getByRole('button', { name: 'Insert product' }).click()
  const dialog = page.getByRole('dialog', { name: 'Insert product' })
  await dialog.getByLabel('Product').selectOption('Enamel cup')
  hold = true
  await dialog.getByRole('button', { name: 'Insert', exact: true }).click()

  // An app that keeps the dialog open until its work is done has no bad order to force.
  const closed = await dialog.waitFor({ state: 'hidden', timeout: 2000 }).then(
    () => true,
    () => false,
  )
  if (!closed) release()
  await expect(dialog).toBeHidden()
  await expect(editor).toContainText('[[CUP-01]]')
  await expect(editor).toBeFocused()
  await page.keyboard.press('ControlOrMeta+A')

  release()
  await Promise.all(held)
  // The app gets the answer after this test does, so give it time to do its late work.
  await page.waitForTimeout(500)
  await page.keyboard.type('Sold out')
  await expect(editor).toHaveText('Sold out')
})
