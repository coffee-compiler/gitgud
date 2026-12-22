export interface Product {
  name: string
  description: string
}

export interface ProductSummary {
  sku: string
  name: string
}

async function request(path: string, init?: RequestInit): Promise<Response> {
  const response = await fetch(path, init)
  if (!response.ok) throw new Error(`${path} answered with ${response.status}`)
  return response
}

export async function loadProduct(): Promise<Product> {
  return (await request('/api/product')).json()
}

export async function loadProducts(): Promise<ProductSummary[]> {
  return (await request('/api/products')).json()
}

export async function saveDescription(description: string): Promise<void> {
  await request('/api/product/description', { method: 'PUT', body: description })
}

/** The SKUs the saved description links to although the shop no longer has them. */
export async function loadBrokenLinks(): Promise<string[]> {
  return (await request('/api/product/broken-links')).json()
}
