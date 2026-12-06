require "spec"
require "./solution"

SAMPLE_INPUT = "[9] [*9] [/2] [1->9] [oct] [bksp]"
FULL_INPUT   = File.read("#{__DIR__}/input.txt").strip

def bi_set(*values : Int32) : Set(BigInt)
  values.map(&.to_big_i).to_set
end

describe FancyMicrowave do
  describe "#buttons" do
    it "parses the input" do
      FancyMicrowave.new("[0] [oct]").buttons.should eq(Set(Button){
        Append.new(0),
        Octal.new,
      })
      FancyMicrowave.new("[1] [*2]").buttons.should eq(Set(Button){
        Append.new(1),
        Multiply.new(2),
      })
      FancyMicrowave.new(SAMPLE_INPUT).buttons.should eq(Set(Button){
        Append.new(9),
        Multiply.new(9),
        Divide.new(2),
        Replace.new(1, 9),
        Octal.new,
        Backspace.new,
      })
    end
  end

  describe "#reachable" do
    it "returns a set of values" do
      FancyMicrowave.new("[0]").reachable(1).should eq(bi_set(0))
      FancyMicrowave.new("[0]").reachable(2).should eq(bi_set(0))
      FancyMicrowave.new("[0] [1]").reachable(1).should eq(bi_set(0, 1))
      FancyMicrowave.new("[0] [1]").reachable(2).should eq(bi_set(0, 1, 10, 11))
      FancyMicrowave.new("[1]").reachable(2).should eq(bi_set(0, 1, 11))
      FancyMicrowave.new(SAMPLE_INPUT).reachable(1).should eq(bi_set(0, 9))
      FancyMicrowave.new(SAMPLE_INPUT).reachable(2).should eq(bi_set(0, 4, 9, 11, 81, 99))
      FancyMicrowave.new(SAMPLE_INPUT).reachable(3).should eq(bi_set(
        0, 1, 2, 4, 5, 8, 9,
        11, 13, 36, 40, 49, 81, 89, 99,
        119, 121, 143, 729, 819, 891, 999,
      ))
      FancyMicrowave.new(SAMPLE_INPUT).reachable(4).size.should eq(78)
      FancyMicrowave.new(SAMPLE_INPUT).reachable(5).size.should be > 78
      FancyMicrowave.new(SAMPLE_INPUT).reachable(6).size.should be > 99
    end
  end

  describe "#sum" do
    it "calculates the correct answer for part 1" do
      FancyMicrowave.new(SAMPLE_INPUT).sum.should eq(4268)
      FancyMicrowave.new(FULL_INPUT).sum.should eq(21037)
    end
  end
end

describe Append do
  describe "#apply" do
    it "puts the digit at the end of the existing value" do
      Append.new(0).apply(BigInt.new(0)).should eq(0)
      Append.new(1).apply(BigInt.new(0)).should eq(1)
      Append.new(8).apply(BigInt.new(8)).should eq(88)
      Append.new(0).apply(BigInt.new(9)).should eq(90)
    end
  end
end

describe Multiply do
  describe "#apply" do
    it "multiplies BigInts" do
      Multiply.new(2).apply(BigInt.new(10)).should eq(BigInt.new(20))
      Multiply.new(98765).apply(BigInt.new(56789)).should eq(5608765585)
    end
  end
end

describe Divide do
  describe "#apply" do
    it "divides rounding down" do
      Divide.new(7).apply(BigInt.new(5)).should eq(0)
      Divide.new(3).apply(BigInt.new(10)).should eq(3)
      Divide.new(10).apply(BigInt.new(101)).should eq(10)
    end
  end
end

describe Replace do
  describe "#apply" do
    it "replaces all instances in the value of the first operand with the second operand" do
      Replace.new(0, 8).apply(BigInt.new(0)).should eq(8)
      Replace.new(1, 2).apply(BigInt.new(101)).should eq(202)
      Replace.new(9, 0).apply(BigInt.new(987654321)).should eq(87654321)
    end
  end
end

describe Octal do
  describe "#apply" do
    it "replaces the value with the octal representation of the value (re-casted to an integer though)" do
      Octal.new.apply(BigInt.new(7)).should eq(7)
      Octal.new.apply(BigInt.new(9)).should eq(11)
      Octal.new.apply(BigInt.new(83)).should eq(123)
      Octal.new.apply(BigInt.new(123)).should eq(173)
      Octal.new.apply(BigInt.new(173)).should eq(255)
    end
  end
end

describe Backspace do
  describe "#apply" do
    it "removes the last digit" do
      Backspace.new.apply(BigInt.new(987654321)).should eq(BigInt.new(98765432))
      Backspace.new.apply(BigInt.new(42)).should eq(4)
      Backspace.new.apply(BigInt.new(2)).should eq(0)
      Backspace.new.apply(BigInt.new(0)).should eq(0)
    end
  end
end
