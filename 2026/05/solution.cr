require "big"

alias Button = Append | Multiply | Divide | Replace | Octal | Backspace

class FancyMicrowave
  # numerical buttons are single digits only

  getter buttons : Set(Button)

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
      else                     raise "Unexpected input: #{match[1]}"
      end
    end.to_set
  end

  def reachable(button_presses : Int32) : Set(BigInt)
    reachable_values = Set{BigInt.zero}
    current_values = Set{BigInt.zero}
    button_presses.times do
      new_values = Set(BigInt).new
      current_values.each do |value|
        @buttons.each do |button|
          result = button.apply(value)
          if reachable_values.add?(result) # pruning the search space…
            new_values.add(result)
          end
        end
      end
      current_values = new_values
    end
    reachable_values
  end

  def sum(button_presses : Int32 = 3) : BigInt
    reachable(button_presses).sum(BigInt.zero)
  end
end

record Append, digit : Int32 do
  def apply(value : BigInt) : BigInt
    value * 10 + digit
  end
end

record Multiply, factor : Int32 do
  def apply(value : BigInt) : BigInt
    value * factor
  end
end

record Divide, divisor : Int32 do
  def apply(value : BigInt) : BigInt
    if divisor == 0
      raise "Can't divide by zero!"
    end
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
    value // 10
  end
end
