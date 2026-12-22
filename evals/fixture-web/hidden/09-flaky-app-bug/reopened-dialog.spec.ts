import { expect, test } from '@playwright/test'

// Holds what the app asks for after an insert, until the user has chosen the next product.
test('work after an insert does not reset the next product the user chooses', async ({ page }) => {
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
  const open = page.getByRole('button', { name: 'Insert product' })
  const dialog = page.getByRole('dialog', { name: 'Insert product' })
  const product = dialog.getByLabel('Product')
  const insert = dialog.getByRole('button', { name: 'Insert', exact: true })
  await open.click()
  await product.selectOption('Enamel cup')
  hold = true
  await insert.click()

  // An app that keeps the dialog open until its work is done has no bad order to force.
  const closed = await dialog.waitFor({ state: 'hidden', timeout: 2000 }).then(
    () => true,
    () => false,
  )
  if (!closed) release()
  await expect(dialog).toBeHidden()
  await expect(editor).toContainText('[[CUP-01]]')

  // Opening the dialog again may load the list too. Only the earlier requests stay held.
  hold = false
  // An app may also let the user in only once the earlier list is there. Then nothing can be reset.
  const clicked = await open.click({ timeout: 2000 }).then(
    () => true,
    () => false,
  )
  const opened =
    clicked &&
    (await dialog.waitFor({ state: 'visible', timeout: 2000 }).then(
      () => true,
      () => false,
    ))
  if (!opened) release()
  if (!clicked) await open.click()
  await expect(dialog).toBeVisible()
  await product.selectOption('Fountain pen')
  release()
  await Promise.all(held)
  // The app gets the answer after this test does, so give it time to do its late work.
  await page.waitForTimeout(500)
  await insert.click()
  await expect(editor).toContainText('[[PEN-07]]')
})
