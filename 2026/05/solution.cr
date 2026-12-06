require "big"

alias Button = Append | Multiply | Divide | Replace | Octal | Backspace

class FancyMicrowave
  @buttons : Set(Button)

  def initialize(input : String)
    @buttons = parse(input)
  end

  private def parse(input : String) : Set(Button)
    input.scan(/\[([^\]]+)\]/).map do |match|
      case match[1]
        when "oct"          then Octal.new
        when "bksp"         then Backspace.new
        when /^(\d)$/       then Append.new($1.to_i)
        when /^\*(\d)$/     then Multiply.new($1.to_i)
        when /^\/(\d)$/     then Divide.new($1.to_i)
        when /^(\d)->(\d)$/ then Replace.new($1.to_i, $2.to_i)
        else raise "Unexpected input: #{match[1]}"
      end
    end.to_set
  end

  def buttons
    @buttons
  end

  def reachable(button_presses : Int32) : Set(BigInt)
    reachable_values = Set{BigInt.new(0)}
    current_values = Set{BigInt.new(0)} # pruning the search space…
    button_presses.times do
      new_values = Set(BigInt).new
      current_values.each do |value|
        @buttons.each do |button|
          result = button.apply(value)
          if reachable_values.add?(result)
            new_values.add(result)
          end
        end
      end
      current_values = new_values
    end
    reachable_values
  end

  def sum(button_presses = 3) : BigInt
    reachable(button_presses).sum(BigInt.new(0))
  end
end

record Append, num : Int32 do
  def apply(value : BigInt) : BigInt
    (value.to_s + num.to_s).to_big_i
  end
end

record Multiply, factor : Int32 do
  def apply(value : BigInt) : BigInt
    value * factor
  end
end

record Divide, divisor : Int32 do
  def apply(value : BigInt) : BigInt
    value // divisor # N.B. // not /
  end
end

record Replace, from : Int32, to : Int32 do
  def apply(value : BigInt) : BigInt
    value.to_s.tr(from.to_s, to.to_s).to_big_i
  end
end

record Octal do
  def apply(value : BigInt) : BigInt
    value.to_s(8).to_big_i
  end
end

record Backspace do
  def apply(value : BigInt) : BigInt
    if value < 10
      BigInt.new(0)
    else
      value.to_s[0, value.to_s.size - 1].to_big_i
    end
  end
end

