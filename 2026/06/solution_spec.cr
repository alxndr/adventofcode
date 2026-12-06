require "spec"
require "./solution"

SAMPLE_INPUT = %|
  7-8
  6-9,8
  1-4,6
  5-7,6,2
  9-2,4
  3-1
  8-3
|
SAMPLE_INPUT_2 = %|
  7-8
  6-9,8
  1-4,6
  5-7,6,2
  9-2,4
  3-1
  8-3
  10-3
  11-10
  12-10,8
  13-12,11
  14-12,7
  15-14,13
  16-2
  17-16
  18-16,5
  19-18,16
  20-7,18
  21-20,19
  22-20,14
  23-22,21
  24-15,22
  25-24,23
|
FULL_INPUT   = File.read("#{__DIR__}/input.txt").strip

describe LightsManual do
  it "parses input" do
    manual = LightsManual.new("1-2,3\n3-2")
    manual.neighbors_of(1).should contain(2)
    manual.neighbors_of(1).should contain(3)
    manual.neighbors_of(2).should contain(1)
    manual.neighbors_of(2).should contain(3)
    manual.neighbors_of(3).should contain(1)
    manual.neighbors_of(3).should contain(2)
  end
end

describe "part 1" do
  it "works with sample input" do
    LightsManual.new("1-1").middle_light.should eq(1)
    LightsManual.new(SAMPLE_INPUT).middle_light.should eq(6)
    LightsManual.new(SAMPLE_INPUT_2).middle_light.should eq(7)
  end
  it "works with full input" do
    LightsManual.new(FULL_INPUT).middle_light.should eq(551)
  end
end

describe "part 2" do
  pending "answer"
end
