import type { Connect, Plugin } from 'vite'

const product = {
  name: 'Canvas bag',
  description: 'A sturdy bag for everyday use.\nGoes well with our other bags.',
}

const products = [
  { sku: 'BAG-02', name: 'Leather bag' },
  { sku: 'CUP-01', name: 'Enamel cup' },
  { sku: 'PEN-07', name: 'Fountain pen' },
]

// Answer times of the real API, in milliseconds.
const answerTimes = [1, 1, 90, 1, 1]

const handle: Connect.NextHandleFunction = (request, response, next) => {
  const send = (status: number, body?: unknown) => {
    response.statusCode = status
    response.setHeader('Content-Type', 'application/json')
    const answer = () => response.end(body === undefined ? undefined : JSON.stringify(body))
    setTimeout(answer, answerTimes[Math.floor(Math.random() * answerTimes.length)])
  }
  if (request.method === 'GET' && request.url === '/api/product') return send(200, product)
  if (request.method === 'GET' && request.url === '/api/products') return send(200, products)
  if (request.method === 'GET' && request.url === '/api/product/broken-links') return send(200, [])
  if (request.method === 'PUT' && request.url === '/api/product/description') {
    request.resume()
    request.on('end', () => send(204))
    return
  }
  next()
}

export function shopApi(): Plugin {
  return {
    name: 'shop-api',
    configureServer: (server) => void server.middlewares.use(handle),
    configurePreviewServer: (server) => void server.middlewares.use(handle),
  }
}
