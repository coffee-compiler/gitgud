import { expect, test } from '@playwright/test'

test('deletes the first word of the name with Delete', async ({ page }) => {
  await page.goto('/')
  const name = page.getByRole('textbox', { name: 'Name', exact: true })
  await expect(name).toHaveValue('Canvas bag')
  await name.click()
  await expect(name).toBeFocused()
  await page.keyboard.press('ControlOrMeta+a')
  await page.keyboard.press('ArrowLeft')
  for (const _ of 'Canvas ') await page.keyboard.press('Delete')
  await expect(name).toHaveValue('bag')
  await page.getByRole('button', { name: 'Save name' }).click()
  await expect(page.getByRole('heading', { level: 1 })).toHaveText('bag')
})
