alias LightID = Int32
alias Graph = Hash(LightID, Set(LightID))
alias Coords = Tuple(Int32, Int32)
alias Orientation = Tuple(Bool, Int32, Int32) # {swap, sign_x, sign_y}
alias Vector = Tuple(Int32, Int32)

class LightsManual
  @graph : Graph
  @external_coords : Hash(LightID, Coords)?
  getter coords : Hash(LightID, Coords) { layout } # TODO evaluate using complex numbers or explicit matrix transformations…
  getter corners : Set(LightID) { @graph.select { |light, neighbors| neighbors.size == 2 }.keys.to_set }

  def initialize(input : String)
    @graph = parse(input)
  end

  private def parse(input : String)
    input.lines.reject!(&.blank?).map { |line|
      node_start, node_ends = line.split("-", 2)
      {node_start.to_i, node_ends.split(",").map(&.to_i)}
    }.reduce(Graph.new { |graph, key| graph[key] = Set(LightID).new }) do |graph, (node_start, node_ends)|
      node_ends.each do |node|
        graph[node_start].add(node)
        graph[node].add(node_start)
      end
      graph
    end
  end

  def middle_light : LightID
    peel_outer_layers!(@graph.clone)
  end

  private def peel_outer_layers!(graph : Graph) : LightID
    if graph.empty?
      raise ArgumentError.new("can't peel_outer_layers of an empty graph")
    end
    if graph.size == 1
      graph.first_key
    else
      outer_layer = graph.select { |_, neighbors| neighbors.size < 4 }
      outer_layer.each do |node, neighbors|
        neighbors.each do |neighbor|
          graph[neighbor].delete(node)
        end
        graph.delete(node)
      end
      peel_outer_layers!(graph)
    end
  end

  def neighbors_of(id : LightID) : Set(LightID)
    if @graph.has_key?(id)
      @graph[id]
    else
      raise ArgumentError.new("don't have a record of id: #{id}")
    end
  end

  def layout : Hash(LightID, Coords)
    if corners.size != 4
      raise ArgumentError.new("we don't have 4 corners… maybe this isn't a square grid?")
    end
    corner_with_lowest_id = corners.min
    # puts "lowest-id corner: #{corner_with_lowest_id}"
    distance_from_lowest_id_corner = distances_from(corner_with_lowest_id)
    layout_side_length = Math.isqrt(@graph.size)
    adjacent_corner = corners.select { |corner| distance_from_lowest_id_corner[corner] == layout_side_length - 1 }.min? || raise ArgumentError.new("can't find an adjacent corner :(")
    # puts "an adjacent corner: #{adjacent_corner}"
    distance_from_adjacent_corner = distances_from(adjacent_corner)
    coordinates = Hash(LightID, Coords).new
    @graph.each_key do |light|
      x = (distance_from_lowest_id_corner[light] - distance_from_adjacent_corner[light] + layout_side_length - 1) // 2
      y = (distance_from_lowest_id_corner[light] + distance_from_adjacent_corner[light] - layout_side_length + 1) // 2
      # puts "coords for #{light}: #{x},#{y}"
      coordinates[light] = {x,y}
    end
    coordinates
  end

  def distances_from(start : LightID) : Hash(LightID, Int32)
    queue = Deque{start}
    distances = {start => 0}
    until queue.empty?
      current = queue.shift
      neighbors = @graph[current]
      neighbors.each do |neighbor|
        unless distances.has_key?(neighbor)
          distances[neighbor] = distances[current] + 1
          queue.push(neighbor)
        end
      end
    end
    distances
  end

  def set_external_coords!(@external_coords : Hash(LightID, Coords)) : Nil end

  def get_external_coords(light : LightID) : Coords
    anchors_external = @external_coords || raise ArgumentError.new("must `set_external_coords!` before calling this")
    anchors_local = anchors_external.keys.to_h { |light_id| {light_id, coords[light_id]} }
    Transform.find(anchors_local, anchors_external).apply(coords[light])
  end
end

record Transform, swap : Bool, sign_x : Int32, sign_y : Int32, scale : Int32, offset : Coords do
  def apply(local : Coords) : Coords
    x, y = local
    x, y = y, x if swap
    x *= sign_x
    y *= sign_y
    x *= scale
    y *= scale
    {x + offset[0], y + offset[1]}
  end

  def self.orientations : Array(Orientation)
    [
      { true,  1,  1},
      {false,  1,  1},
      { true, -1,  1},
      {false, -1,  1},
      { true,  1, -1},
      {false,  1, -1},
      { true, -1, -1},
      {false, -1, -1},
    ]
  end

  def self.scale_between(local_delta : Coords, external_delta : Coords) : Int32?
    # returns nil if the external vector is not a multiple of the local one
    local_x, local_y = local_delta
    external_x, external_y = external_delta
    if local_x == 0
      if external_x == 0
        x_scale = 0
      else
        return nil
      end
    else
      if external_x % local_x == 0
        if external_x // local_x > 0
          x_scale = external_x // local_x
        else
          return nil
        end
      else
        return nil
      end
    end
    if local_y == 0
      if external_y == 0
        y_scale = 0
      else
        return nil
      end
    else
      if external_y % local_y == 0
        if external_y // local_y > 0
          y_scale = external_y // local_y
        else
          return nil
        end
      else
        return nil
      end
    end
    return nil if x_scale == 0 && y_scale == 0 # scale of 0 would squish the grid to nothing…
    return x_scale if y_scale == 0
    return y_scale if x_scale == 0
    return nil if x_scale != y_scale
    x_scale
  end

  def self.candidate(o : Orientation, anchors_local : Hash(LightID, Coords), anchors_external : Hash(LightID, Coords)) : Transform?
    swap, sign_x, sign_y = o

    first_id, second_id = anchors_external.keys

    first_local_anchor = anchors_local[first_id]
    second_local_anchor = anchors_local[second_id]
    local_vector = subtract_vector(second_local_anchor, first_local_anchor)

    first_external_anchor = anchors_external[first_id]
    second_external_anchor = anchors_external[second_id]
    external_vector = subtract_vector(second_external_anchor, first_external_anchor)

    t_scale = Transform.new(swap: swap, sign_x: sign_x, sign_y: sign_y, scale: 1, offset: {0, 0})
    scale = Transform.scale_between(t_scale.apply(local_vector), external_vector)
    return nil unless scale

    t_offset_result = Transform.new(swap: swap, sign_x: sign_x, sign_y: sign_y, scale: scale, offset: {0, 0}).apply(first_local_anchor)
    offset = subtract_vector(first_external_anchor, t_offset_result)

    t_final = Transform.new(swap: swap, sign_x: sign_x, sign_y: sign_y, scale: scale, offset: offset)
    return nil unless anchors_external.all? { |id, expected_coords| t_final.apply(anchors_local[id]) == expected_coords }

    t_final
  end

  def self.find(anchors_local : Hash(LightID, Coords), anchors_external : Hash(LightID, Coords))
    potential_transforms = Transform.orientations.map { |o| Transform.candidate(o, anchors_local, anchors_external) }.compact
    raise ArgumentError.new("found more than one transform…") unless potential_transforms.size == 1
    potential_transforms[0]
  end
end

def subtract_vector(v_a : Vector, v_b : Vector) : Vector
  {v_a[0] - v_b[0], v_a[1] - v_b[1]}
end
