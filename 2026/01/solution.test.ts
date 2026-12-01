import {describe, it} from 'node:test'
import assert from 'node:assert'

import {sample, full} from './input.ts'
import {part1, part1b, part2, part2b} from './solution.ts'

// const IS_DEBUGGING = Boolean(process.env.IS_DEBUGGING) || false

console.log('\n2026 day 01 testing...');

describe('part 1', () => {
  it('sample input', () => {
    assert.deepEqual(part1(sample), 186276)
  })
  it('full input', () => {
    assert.deepEqual(part1(full), 145344468)
  })
})

describe('part 1 with PriorityQueue', () => {
  it('sample input', () => {
    assert.deepEqual(part1b(sample), 186276)
  })
  it('full input', () => {
    assert.deepEqual(part1b(full), 145344468)
  })
})

describe('part 2', () => {
  it('sample input', () => {
    assert.deepEqual(part2(sample), 193050)
  })
  it('full input', () => {
    assert.deepEqual(part2(full), 11290448)
  })
})

describe('part 2 with MinHeap', () => {
  it('sample input', () => {
    assert.deepEqual(part2b(sample), 193050)
  })
  it('full input', () => {
    assert.deepEqual(part2b(full), 11290448)
  })
})

