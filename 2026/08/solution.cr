class PasswordGenerator
  @seed : String
  @pw_start : Int32
  @pw_length : Int32

  def initialize(input : String)
    @seed, @pw_start, @pw_length = parse(input)
    puts "seed:#{@seed}, start at #{@pw_start}, length: #{@pw_length}"
  end

  private def parse(input : String)
    seed, start, length = input.lines.map(&.strip).reject!(&.blank?).map { |line| line.split(": ")[1] }
    return seed, start.to_i, length.to_i
  end

  def generate_password : String
    generate_password(@seed, n: 1, start: @pw_start, length: @pw_length)
  end
  private def generate_password(str : String, n : Int32, start : Int32, length : Int32) : String
    # puts "n:#{n}\t#{str}"
    return str[start-1, length] if str.size >= start + length
    generate_password(
      str: str + str[n-1, n].reverse,
      n: n + 1,
      start: start,
      length: length,
    )
  end
end
