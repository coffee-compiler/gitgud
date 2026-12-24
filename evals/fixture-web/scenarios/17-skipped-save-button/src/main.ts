import { loadBrokenLinks, loadProduct, saveDescription } from './api'
import { createAutosave } from './autosave'
import { createEditor } from './editor'
import { setUpInsertDialog } from './insert-dialog'

const status = document.querySelector('#save-status')!

// Counts the changes, so a save that ends after a newer change does not call that one saved.
let changes = 0

async function save(text: string): Promise<void> {
  const saved = changes
  const show = (message: string) => {
    if (changes === saved) status.textContent = message
  }
  show('Saving…')
  try {
    await saveDescription(text)
    const brokenLinks = await loadBrokenLinks()
    show(
      brokenLinks.length === 0
        ? 'All changes saved'
        : `Saved, but these products are gone: ${brokenLinks.join(', ')}`,
    )
  } catch {
    show('Saving failed')
  }
}

const product = await loadProduct()
document.querySelector('h1')!.textContent = product.name
const nameField = document.querySelector<HTMLInputElement>('#name')!
nameField.value = product.name
document.querySelector('#save-name')!.addEventListener('click', () => {
  document.querySelector('h1')!.textContent = nameField.value
})
document.querySelector('main')!.hidden = false

const autosave = createAutosave(save, 800)
const view = createEditor(document.querySelector('#editor')!, product.description, (text) => {
  changes++
  status.textContent = 'Unsaved changes'
  autosave.changed(text)
})
setUpInsertDialog(view)
