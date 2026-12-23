import type { EditorView } from '@codemirror/view'
import { loadBrokenLinks, loadProduct, saveDescription } from './api'
import { createAutosave } from './autosave'
import { createEditor } from './editor'
import { insertShortcut, setUpInsertDialog } from './insert-dialog'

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
document.querySelector('main')!.hidden = false

// The dialog needs the main editor, and the editors need the dialog's shortcut.
let open: (view: EditorView) => Promise<void> = async () => {}
const shortcut = insertShortcut((view) => open(view))

const autosave = createAutosave(save, 800)
const view = createEditor(
  document.querySelector('#editor')!,
  product.description,
  'Description',
  [shortcut],
  (text) => {
    changes++
    status.textContent = 'Unsaved changes'
    autosave.changed(text)
  },
)
// The summary is shown in product lists. It only needs the shortcut's key.
createEditor(
  document.querySelector('#summary-editor')!,
  product.name,
  'Summary',
  [{ key: shortcut.key, run: shortcut.run }],
  () => {},
)
open = setUpInsertDialog(view)
