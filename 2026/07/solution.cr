class LocationInstructions
  getter definitions : Hash(NodeName, Array(Location))

  def initialize(input : String)
    @definitions = parse(input)
  end

  private def parse(input : String) : Hash(NodeName, Array(Location))
    input.lines.map(&.strip).reject!(&.empty?).reduce(Hash(NodeName, Array(Location)).new { |hash, node_name| hash[node_name] = [] of Location }) do |hash, line|
      node_name, location_description = line.split(" is ", 2)
      # puts "name: #{node_name} ... #{location_description}"
      hash[node_name].push case location_description
      when /^at ([+-]?\d+),([+-]?\d+)$/         then AbsoluteLocation.new(coords: {$1.to_i, $2.to_i})
      when /^([+-]?\d+),([+-]?\d+) from (\w+)$/ then OffsetLocation.new(vector: {$1.to_i, $2.to_i}, from: $3)
      when /^between (\w+) and (\w+)$/          then BetweenLocation.new(first: $1, second: $2)
      else raise ArgumentError.new("ruh roh, parsing choked on: #{location_description}")
      end
      hash
    end
  end

  def locate(node : NodeName) : Coords? # returns nil if either the NodeName isn't found *or* the Location can't be determined (isn't an AbsoluteLocation)
    locate(node, Set(NodeName).new)
  end
  private def locate(node, in_progress : Set(NodeName)) : Coords?
    return nil if in_progress.includes?(node) # don't loop on cyclical definitions
    return nil unless locations = @definitions[node]?
    # puts "where is #{node} ? ... #{locations}"
    in_progress.add node
    begin
      locations.each do |location|
        coords = resolve(location, in_progress)
        return coords if coords
      end
    ensure # even if `return coords` above is going to happen…
      in_progress.delete node
    end
    nil # nothing found in the `each` above
  end

  private def resolve(definition : AbsoluteLocation, in_progress : Set(NodeName)) : Coords
    definition.coords
  end
  private def resolve(definition : BetweenLocation, in_progress : Set(NodeName)) : Coords?
    first_coords = locate(definition.first, in_progress) || return nil
    second_coords = locate(definition.second, in_progress) || return nil
    definition.midpoint(first_coords, second_coords)
  end
  private def resolve(definition : OffsetLocation, in_progress)
    starting_coords = locate(definition.from, in_progress) || return nil
    {
      starting_coords[0] + definition.vector[0],
      starting_coords[1] + definition.vector[1],
    }
  end

end

alias NodeName = String
alias Coords = Tuple(Int32, Int32)
alias Vector = Tuple(Int32, Int32)
record AbsoluteLocation, coords : Coords
record OffsetLocation, vector : Vector, from : NodeName
record BetweenLocation, first : NodeName, second : NodeName do
  def midpoint(first_coords : Coords, second_coords : Coords) : Coords
    if (first_coords[0] + second_coords[0]).odd? || (first_coords[1] + second_coords[1]).odd?
      raise ArgumentError.new("ruh roh, non-integer midpoint between: #{first_coords} + #{second_coords}}")
    end
    {
      (first_coords[0] + second_coords[0]) // 2,
      (first_coords[1] + second_coords[1]) // 2,
    }
  end
end
alias Location = AbsoluteLocation | OffsetLocation | BetweenLocation
