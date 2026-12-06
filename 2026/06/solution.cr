alias Graph = Hash(Int32, Set(Int32))

class LightsManual
  @graph : Graph

  def initialize(input : String)
    @graph = parse(input)
  end

  private def parse(input : String)
    input.lines.reject!(&.blank?).map { |line|
      node_start, node_ends = line.split("-", 2)
      {node_start.to_i, node_ends.split(",").map(&.to_i)}
    }.reduce(Graph.new { |graph, key| graph[key] = Set(Int32).new }) do |graph, (node_start, node_ends)|
      node_ends.each do |node|
        graph[node_start].add(node)
        graph[node].add(node_start)
      end
      graph
    end
  end

  def middle_light : Int32
    peel_outer_layers!(@graph.clone)
  end

  private def peel_outer_layers!(graph : Graph) : Int32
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

  def neighbors_of(id : Int32) : Set(Int32)
    if @graph.has_key?(id)
      @graph[id]
    else
      raise ArgumentError.new("don't have a record of id: #{id}")
    end
  end
end
