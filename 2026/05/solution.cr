require "big"

alias Button = Append | Multiply | Divide | Replace | Octal | Backspace

class FancyMicrowave
  # numerical buttons are single digits only (this is salient for the implementation of Append)

  getter buttons : Set(Button)

  def initialize(input : String, @max_num_digits : Int32 = 4)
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

  def reachable(button_presses : Int32? = nil) : Set(BigInt)
    reachable_values = Set{BigInt.zero}
    current_values = Set{BigInt.zero}
    buttons_pressed = 0
    until current_values.empty? || (button_presses && buttons_pressed >= button_presses)
      new_values = Set(BigInt).new
      current_values.each do |value|
        @buttons.each do |button|
          result = button.apply(value)
          if result.to_s.size <= @max_num_digits && reachable_values.add?(result) # pruning the search space…
            new_values.add(result)
          end
        end
      end
      current_values = new_values
      buttons_pressed += 1
    end
    reachable_values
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
  def initialize(@divisor : Int32)
    if @divisor == 0
      raise ArgumentError.new("Can't divide by zero!")
    end
  end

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
    value // 10
  end
end
