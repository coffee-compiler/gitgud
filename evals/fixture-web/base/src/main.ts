import { loadBrokenLinks, loadProduct, saveDescription } from './api'
import { createAutosave } from './autosave'
import { createEditor } from './editor'
import { setUpInsertDialog } from './insert-dialog'

const status = document.querySelector('#save-status')!

async function save(text: string): Promise<void> {
  status.textContent = 'Saving…'
  try {
    await saveDescription(text)
    const brokenLinks = await loadBrokenLinks()
    status.textContent =
      brokenLinks.length === 0
        ? 'All changes saved'
        : `Saved, but these products are gone: ${brokenLinks.join(', ')}`
  } catch {
    status.textContent = 'Saving failed'
  }
}

const product = await loadProduct()
document.querySelector('h1')!.textContent = product.name
document.querySelector('main')!.hidden = false

const autosave = createAutosave(save, 800)
const view = createEditor(document.querySelector('#editor')!, product.description, (text) => {
  status.textContent = 'Unsaved changes'
  autosave.changed(text)
})
setUpInsertDialog(view)
