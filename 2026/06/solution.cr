class LightsManual
  getter graph : Hash(Int32, Set(Int32))

  def initialize(input : String)
    @graph = parse(input)
  end

  private def parse(input : String)
    input.lines.reject!(&.empty?).map { |line|
      node_start, node_ends = line.split("-", 2)
      {node_start.strip, node_ends.split(",")}
    }.reduce(Hash(Int32, Set(Int32)).new { |h, k| h[k] = Set(Int32).new }) do |hash, elem|
      node_start, node_ends = elem
      node_ends.each do |node|
        hash[node_start.to_i].add(node.to_i)
        hash[node.to_i].add(node_start.to_i)
      end
      hash
    end
  end

  def middle_light : Hash(Int32, Set(Int32)) | Int32
    peel_outer_layers(@graph.clone)
  end

  def peel_outer_layers(h : Hash(Int32, Set(Int32))) : Hash(Int32, Set(Int32)) | Int32
    if h.size == 1
      h.first_key
    else
      outer_layer = h.select { |_, v| v.size < 4 }
      outer_layer.each do |k, v|
        # remove the link from each neighbor before removing a node
        v.each do |neighbor|
          h[neighbor].delete(k)
        end
        h.delete(k)
      end
      peel_outer_layers(h)
    end
  end
end
