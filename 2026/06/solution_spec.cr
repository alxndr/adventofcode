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
  it "parses input into a graph structure" do
    manual = LightsManual.new("1-2,3")
    manual.neighbors_of(1).should contain(2)
    manual.neighbors_of(1).should contain(3)
  end

  describe "coordinates layout" do
    it "sets the corner with smallest ID to 0,0" do
      manual = LightsManual.new(SAMPLE_INPUT)
      manual.layout[2].should eq({0,0})
    end

    it "sets the rest of the grid relative to the 0,0 corner" do
      LightsManual.new(SAMPLE_INPUT).layout.should eq({
        2 => {0, 0}, 9 => {1, 0}, 4 => {2, 0},
        5 => {0, 1}, 6 => {1, 1}, 1 => {2, 1},
        7 => {0, 2}, 8 => {1, 2}, 3 => {2, 2},
      })
    end
  end

  describe "#distances_from" do
    it "returns the distance from the starting point to each node in the graph" do
      smol = LightsManual.new("1-2\n2-3\n3-4\n4-1")
      smol.distances_from(1).should eq({1 => 0, 2 => 1, 3 => 2, 4 => 1})
    end
  end
end

describe Transform do
  describe "#apply" do
    it "leaves coords alone when nothing changes" do
      Transform.new(
        swap: false,
        sign_x: 1,
        sign_y: 1,
        scale: 1,
        offset: {0, 0},
      ).apply({3, 5}).should eq({3, 5})
    end
    it "shifts coords according to the offset" do
      Transform.new(
        swap: false,
        sign_x: 1,
        sign_y: 1,
        scale: 1,
        offset: {10, 20},
      ).apply({3, 5}).should eq({13, 25})
    end
    it "flips coords if swap == true" do
      Transform.new(
        swap: true,
        sign_x: 1,
        sign_y: 1,
        scale: 1,
        offset: {0, 0},
      ).apply({3, 5}).should eq({5, 3})
    end
    it "mirrors x if sign_x == -1" do
      Transform.new(
        swap: false,
        sign_x: -1,
        sign_y: 1,
        scale: 1,
        offset: {0, 0},
      ).apply({3, 5}).should eq({-3, 5})
    end
    it "mirrors y if sign_y == -1" do
      Transform.new(
        swap: false,
        sign_x: 1,
        sign_y: -1,
        scale: 1,
        offset: {0, 0},
      ).apply({3, 5}).should eq({3, -5})
    end
    it "multiplies coords according to scale" do
      Transform.new(
        swap: false,
        sign_x: 1,
        sign_y: 1,
        scale: 2,
        offset: {0, 0},
      ).apply({3, 5}).should eq({6, 10})
    end
    it "transforms in the correct order" do
      Transform.new(
        swap: true,
        sign_x: -1,
        sign_y: 1,
        scale: 2,
        offset: {10, 20},
      ).apply({3, 5}).should eq({0, 26})
      sample_transform = Transform.new(
        swap: true,
        sign_x: 1,
        sign_y: -1,
        scale: 1,
        offset: {10, 22},
      )
      sample_transform.apply({2, 1}).should eq({11, 20})
      sample_transform.apply({0, 0}).should eq({10, 22})
      sample_transform.apply({2, 2}).should eq({12, 20})
      sample_transform.apply({0, 2}).should eq({12, 22})
    end
  end

  describe ".orientations" do
    it "returns all 8 possibilities of swap/sign_x/sign_y combinations" do
      Transform.orientations.size.should eq(8)
      Transform.orientations.uniq.size.should eq(8)
      Transform.orientations.should contain({true, 1, -1})
    end
  end

  describe ".scale_between" do
    it "returns the amount of stretch as an integer, or nil if it doesn't fit" do
      Transform.scale_between({0, 0}, {0, 0}).should eq(nil)  # no info
      Transform.scale_between({0, 1}, {0, 1}).should eq(1)    # identity
      Transform.scale_between({0, 1}, {1, 0}).should eq(nil)  # needs swap
      Transform.scale_between({0, 1}, {0, 3}).should eq(3)    # stretched
      Transform.scale_between({2, 1}, {4, 2}).should eq(2)    # more stretching
      Transform.scale_between({0, 2}, {0, 3}).should eq(nil)  # scale must be an integer
      Transform.scale_between({0, 1}, {0, -1}).should eq(nil) # wrong way
      Transform.scale_between({2, 1}, {4, 3}).should eq(nil)  # axes disagree
    end
  end

  describe ".candidate" do
    describe "when the orientation fits" do
      it "builds the transform mapping every anchor" do
        Transform.candidate(
          {true, 1, -1},
          {1 => { 2,  1}, 2 => { 0,  0}, 3 => { 2,  2}},
          {1 => {11, 20},                3 => {12, 20}, 2 => {10, 22}},
        ).should eq(Transform.new(swap: true, sign_x: 1, sign_y: -1, scale: 1, offset: {10, 22}))
      end
    end
    describe "when the orientation doesn't fit every anchor" do
      it "returns nil" do
        Transform.candidate(
          {false, 1, 1},
          {1 => { 2,  1}, 2 => { 0,  0}, 3 => { 2,  2}},
          {1 => {11, 20}, 2 => {10, 22}, 3 => {12, 20}},
        ).should be_nil
      end
    end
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
  it "works with sample input" do
    sample_manual = LightsManual.new(SAMPLE_INPUT)
    sample_manual.set_external_coords!({
      1 => {11, 20},
      2 => {10, 22},
      3 => {12, 20},
    })
    sample_manual.get_external_coords(7).should eq({12,22})
  end

  it "works with full input" do
    full_manual = LightsManual.new(FULL_INPUT)
    full_manual.set_external_coords!({
      1 => {47, 30},
      2 => {29, 59},
      3 => {56, 35},
    })
    full_manual.get_external_coords(2026).should eq({41, 53})
  end
end
