import PriorityQueue from 'ts-priority-queue'
import {MinHeap} from 'data-structure-typed'

const IS_DEBUGGING = Boolean(process.env.IS_DEBUGGING) || false

function numsToCounts(input:String[]):Record<number, number> {
  return input.reduce((acc:Record<number, number>, elem:String) => {
    // TODO look into a priority queue for this??
    const num = Number(elem)
    if (!acc.hasOwnProperty(num))
      acc[num] = 0
    acc[num]++
    return acc
  }, {})
}

function countsRecordToArray(countsRecord:Record<number, number>) {
  return Object.entries(countsRecord).reduce((acc:[string[]?], [value, count]) => {
    if (!acc[count])
      acc[count] = []
    acc[count].push(value)
    return acc
  }, [])
}

export function part1(input:String[]):number {
  const arr = countsRecordToArray(numsToCounts(input))
  const topThree = arr.filter(Boolean).flat().slice(-3).map(Number)
  return topThree.reduce((a, b) => a * b)
}

export function part1b(input:String[]):number {
  const counts = numsToCounts(input)
  if (IS_DEBUGGING) console.log({counts})
  const pq = Object.entries(counts).reduce(
    (acc:PriorityQueue<Record<string, number>>, [value, count]:[string, number]) => {
      if (IS_DEBUGGING) console.log({value, count})
      acc.queue({value: Number(value), count})
      return acc
    },
    new PriorityQueue({
      comparator:({count:countA}, {count:countB}) => {
        if (countA > countB)
          return -1
        if (countA < countB)
          return 1
        return 0
      }
    })
  )
  if (IS_DEBUGGING) console.log('first item in queue...', pq.peek())
  return Number(pq.dequeue().value) * Number(pq.dequeue().value) * Number(pq.dequeue().value)
}

export function part2(input:String[]):number {
  const arr = countsRecordToArray(numsToCounts(input))
  const lowestThree = arr.filter(Boolean).flat().slice(0, 3).map(Number)
  return lowestThree.reduce((a, b) => a * b)
}

export function part2b(input:String[]):number {
  const heap = new MinHeap<[string, number]>(
    Object.entries(numsToCounts(input)),
    { comparator: ([_valueA, countA]:[string, number], [_valueB, countB]:[string, number]) => countA - countB }
  )
  if (IS_DEBUGGING) console.log('should be lowest:', heap.peek())
  return Number(heap.pop()?.[0] ?? 1) *
    Number(heap.pop()?.[0] ?? 1) *
    Number(heap.pop()?.[0] ?? 1)
}
