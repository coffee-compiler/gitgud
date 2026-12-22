import { expect, test } from 'vitest'
import { productReference } from '../../src/reference'

test('wraps the SKU in double brackets', () => {
  expect(productReference('BAG-02')).toBe('[[BAG-02]]')
})

test('cleans up the SKU', () => {
  expect(productReference(' bag-02 ')).toBe('[[BAG-02]]')
})
