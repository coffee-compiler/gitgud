export interface Product {
  name: string
  description: string
}

export interface ProductSummary {
  sku: string
  name: string
}

async function request(path: string, init?: RequestInit): Promise<Response> {
  for (let attempt = 1; ; attempt++) {
    const response = await fetch(path, init)
    if (response.ok) return response
    // A busy shop says when to try again.
    const retryAfter = Number(response.headers.get('Retry-After'))
    if (attempt === 3 || ![429, 503].includes(response.status) || !(retryAfter >= 0)) {
      throw new Error(`${path} answered with ${response.status}`)
    }
    await new Promise((resolve) => setTimeout(resolve, retryAfter * 1000))
  }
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
