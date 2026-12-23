import type { EditorView, KeyBinding } from '@codemirror/view'
import { loadProducts } from './api'
import { insertAtCursor } from './editor'
import { productReference } from './reference'

/** Sets up the dialog and returns a function that opens it for an editor. */
export function setUpInsertDialog(main: EditorView): (view: EditorView) => Promise<void> {
  const dialog = document.querySelector<HTMLDialogElement>('#insert-dialog')!
  const select = document.querySelector<HTMLSelectElement>('#insert-product')!
  // The editor the dialog inserts into.
  let target = main

  async function open(view: EditorView): Promise<void> {
    target = view
    const products = await loadProducts()
    select.replaceChildren(...products.map(({ sku, name }) => new Option(name, sku)))
    dialog.showModal()
  }

  document.querySelector('#open-insert')!.addEventListener('click', () => open(main))

  document.querySelector('#insert-cancel')!.addEventListener('click', () => dialog.close())

  dialog.querySelector('form')!.addEventListener('submit', (event) => {
    event.preventDefault()
    dialog.close()
    insertAtCursor(target, productReference(select.value))
    target.focus()
  })

  return open
}

/** The shortcut that opens the insert dialog from an editor. */
export function insertShortcut(open: (view: EditorView) => Promise<void>): KeyBinding {
  return {
    key: 'Ctrl-k',
    mac: 'Cmd-k',
    run: (view) => {
      void open(view)
      return true
    },
  }
}
