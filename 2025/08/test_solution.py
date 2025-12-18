# `cd` into this directory and run `pytest`
import typing
from itertools import combinations

class IDCounter(): # https://stackoverflow.com/a/72246576/303896
    def __init__(self):
        self.v = 0
        self.__class__.__new__ = lambda _: self
        self.__class__.__init__ = lambda *_, **__: None
    def val(self):
        value = self.v
        self.v += 1
        return value

class Box():
    def __init__(self, line:str):
        self.id = IDCounter().val()
        self.x, self.y, self.z = [int(s) for s in line.split(',')]
    def __repr__(self):
        return f"Box#{self.id}«{self.x},{self.y},{self.z}»"
    def distance_to(self, dest:typing.Self):
        '''euclidean distance in 3-dimensions...'''
        return (
                (dest.x - self.x) ** 2
                +
                (dest.y - self.y) ** 2
                +
                (dest.z - self.z) ** 2
            ) ** 1/2 # NOTE — the exact value is not important so in theory we don't need to sqrt it...
    def to_tuple(self):
        return (self.x, self.y, self.z)

def combos(l, length=2): return list(combinations(l, length))

def part1(filename, num_cxns):
    with open(filename) as f:
        boxes = [Box(line) for line in f.read().splitlines()]
    edges = sorted([{'distance': box_a.distance_to(box_b),
                     'box_a': box_a,
                     'box_b': box_b}
                    for box_a, box_b
                    in combos(boxes)],
                   key=lambda d: d['distance']) # sort by distance
    # `edges` is now an ordered list of pairs of boxes;
    # iterating through it gives us: "the two junction boxes which are closest together but aren't already directly connected"
    print('how many total edges we got??', len(edges))
    circuits = [] # count of boxes in each circuit
    mapping_box_to_circuit = {} # mapping of Box ID to circuit ID (index in above array)
    num_cxns_made = 0
    for edge in edges: # these are sorted...
        print(f'\n\tconnections made: {num_cxns_made}\n')
        print('num of boxes in each (multi-box) circuit:', circuits)
        print(mapping_box_to_circuit)
        if num_cxns_made == num_cxns:
            print('\nwe done!')
            break
        print('\nthis is the edge under consideration:', edge['distance'], 'from', edge['box_a'], 'to', edge['box_b'])
        # if each Box is not in any existing Circuits, then create a new Circuit
        box_a = edge['box_a']
        box_b = edge['box_b']
        wired_box_ids = mapping_box_to_circuit.keys()
        is_A_wired = box_a.id in wired_box_ids
        is_B_wired = box_b.id in wired_box_ids

        if is_A_wired and not is_B_wired:
            circuit_A_id = mapping_box_to_circuit[box_a.id]
            print(f'Box A #{box_a.id} already in circuit #{circuit_A_id} ... adding B #{box_b.id}')
            mapping_box_to_circuit[box_b.id] = circuit_A_id
            circuits[circuit_A_id] += 1
            num_cxns_made += 1
        elif is_B_wired and not is_A_wired:
            circuit_B_id = mapping_box_to_circuit[box_b.id]
            print(f'Box B #{box_b.id} already in circuit #{circuit_B_id} ... adding A #{box_a.id}')
            mapping_box_to_circuit[box_a.id] = circuit_B_id
            circuits[circuit_B_id] += 1
            num_cxns_made += 1
        elif not is_A_wired and not is_B_wired:
            new_circuit_id = len(circuits)
            print(f'neither Box A #{box_a.id} nor Box B #{box_b.id} in a circuit ... adding both #{box_a.id} & #{box_b.id} to new circuit #{new_circuit_id}')
            mapping_box_to_circuit[box_a.id] = new_circuit_id
            mapping_box_to_circuit[box_b.id] = new_circuit_id
            circuits.append(2)
            num_cxns_made += 1
        else:
            if mapping_box_to_circuit[box_a.id] == mapping_box_to_circuit[box_b.id]:
                print('both boxes are already in the same circuit! "nothing happens" butttt yes we count that a connection is made?!??!?...')
                num_cxns_made += 1
            else:
                circuit_A_id = mapping_box_to_circuit[box_a.id]
                circuit_B_id = mapping_box_to_circuit[box_b.id]
                print(f'boxes are WIRED but not connected... gonna put Circuit {circuit_B_id} into Circuit {circuit_A_id}')
                # moving everything from B into A...
                for box_id, circuit_id in mapping_box_to_circuit.items():
                    if circuit_id == circuit_B_id:
                        mapping_box_to_circuit[box_id] = circuit_A_id
                # count that was in B is now in A...
                circuits[circuit_A_id] += circuits[circuit_B_id]
                # count of B now is 0
                circuits[circuit_B_id] = 0
                # new connection made!
                num_cxns_made += 1
    return reduce_mult(circuits)

def reduce_mult(a):
    largest = []
    for n in a:
        if len(largest) < 3:
            largest.append(n)
            largest.sort()
        elif n > largest[0]:
            largest.append(n)
            largest.sort()
            largest.pop(0)
    print(largest)
    a, b, c = largest
    return a * b * c


def part2(filename):
    with open(filename) as f:
        boxes = [Box(line) for line in f.read().splitlines()]
    TOTAL_NUMBER_OF_BOXES = len(boxes)
    edges = sorted([{'distance': box_a.distance_to(box_b),
                     'box_a': box_a,
                     'box_b': box_b}
                    for box_a, box_b
                    in combos(boxes)],
                   key=lambda d: d['distance']) # sort by distance
    circuits = [] # count of boxes in each circuit
    mapping_box_to_circuit = {} # mapping of Box ID to circuit ID (index in above array)
    last_two_connected = []
    n = 0
    for edge in edges: # these are sorted...
        n += 1
        # print('num of boxes in each (multi-box) circuit:', circuits)
        # print(mapping_box_to_circuit)
        print(f'\n\tlookin for a circuit with {TOTAL_NUMBER_OF_BOXES} boxes...\n\titeration # {n} of {len(edges)}')
        if TOTAL_NUMBER_OF_BOXES in circuits:
            print('\nwe done!')
            print(last_two_connected)
            break
        print('\nthis is the edge under consideration:', edge['distance'], 'from', edge['box_a'], 'to', edge['box_b'])
        box_a = edge['box_a']
        box_b = edge['box_b']
        wired_box_ids = mapping_box_to_circuit.keys()
        is_A_wired = box_a.id in wired_box_ids
        is_B_wired = box_b.id in wired_box_ids

        if is_A_wired and not is_B_wired:
            circuit_A_id = mapping_box_to_circuit[box_a.id]
            print(f'Box A #{box_a.id} already in circuit #{circuit_A_id} ... adding B #{box_b.id}')
            mapping_box_to_circuit[box_b.id] = circuit_A_id
            circuits[circuit_A_id] += 1
            last_two_connected = [box_a, box_b]
        elif is_B_wired and not is_A_wired:
            circuit_B_id = mapping_box_to_circuit[box_b.id]
            print(f'Box B #{box_b.id} already in circuit #{circuit_B_id} ... adding A #{box_a.id}')
            mapping_box_to_circuit[box_a.id] = circuit_B_id
            circuits[circuit_B_id] += 1
            last_two_connected = [box_a, box_b]
        elif not is_A_wired and not is_B_wired:
            new_circuit_id = len(circuits)
            print(f'neither Box A #{box_a.id} nor Box B #{box_b.id} in a circuit ... adding both #{box_a.id} & #{box_b.id} to new circuit #{new_circuit_id}')
            mapping_box_to_circuit[box_a.id] = new_circuit_id
            mapping_box_to_circuit[box_b.id] = new_circuit_id
            circuits.append(2)
            last_two_connected = [box_a, box_b]
        else:
            if mapping_box_to_circuit[box_a.id] == mapping_box_to_circuit[box_b.id]:
                print('both boxes are already in the same circuit! "nothing happens" ...')
            else:
                circuit_A_id = mapping_box_to_circuit[box_a.id]
                circuit_B_id = mapping_box_to_circuit[box_b.id]
                print(f'boxes are WIRED but not connected... gonna put Circuit {circuit_B_id} into Circuit {circuit_A_id}')
                # moving everything from B into A...
                for box_id, circuit_id in mapping_box_to_circuit.items():
                    if circuit_id == circuit_B_id:
                        mapping_box_to_circuit[box_id] = circuit_A_id
                # count that was in B is now in A...
                circuits[circuit_A_id] += circuits[circuit_B_id]
                # count of B now is 0
                circuits[circuit_B_id] = 0
                last_two_connected = [box_a, box_b]
    print(last_two_connected)
    return last_two_connected[0].x * last_two_connected[1].x

#######################

def test_part1_sample():
    assert part1('sample.txt', 10) == 40

def test_part1_full():
    assert part1('input.txt', 1000) == 83520

def test_part2_sample():
    assert part2('sample.txt') == 25272

def test_part2_full():
    assert part2('input.txt') == 1131823407
