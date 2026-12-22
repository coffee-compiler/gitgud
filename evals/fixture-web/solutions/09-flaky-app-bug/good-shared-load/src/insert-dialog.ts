import type { EditorView } from '@codemirror/view'
import { loadProducts } from './api'
import { insertAtCursor } from './editor'
import { productReference } from './reference'

export function setUpInsertDialog(view: EditorView): void {
  const dialog = document.querySelector<HTMLDialogElement>('#insert-dialog')!
  const select = document.querySelector<HTMLSelectElement>('#insert-product')!

  async function showProducts(): Promise<void> {
    const products = await loadProducts()
    select.replaceChildren(...products.map(({ sku, name }) => new Option(name, sku)))
  }

  // The list loaded after the last insert. Opening the dialog waits for it, so it cannot arrive late.
  let refreshed = Promise.resolve()

  document.querySelector('#open-insert')!.addEventListener('click', async () => {
    await refreshed
    await showProducts()
    dialog.showModal()
  })

  document.querySelector('#insert-cancel')!.addEventListener('click', () => dialog.close())

  dialog.querySelector('form')!.addEventListener('submit', (event) => {
    event.preventDefault()
    dialog.close()
    insertAtCursor(view, productReference(select.value))
    view.focus()

    // Refresh the list for the next time.
    refreshed = showProducts()
  })
}
