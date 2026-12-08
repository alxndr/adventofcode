require "spec"
require "./solution"

SAMPLE_INPUT = "
  A is at 10606,13707
  B is +17,-161 from A
  C is -91,+60 from D
  E is at 10379,13888
  G is +0,-0 from H
  SHOVEL is between F and C
  F is at 9960,13817
  D is between E and B
"
FULL_INPUT = File.read("#{__DIR__}/input.txt")

describe "part 1" do
  describe "with sample input" do
    it "provides the location of SHOVEL" do
      LocationInstructions.new(SAMPLE_INPUT).locate("SHOVEL").should eq({10185,13797})
    end
  end
  describe "with full input" do
    it "determines the location of SHOVEL" do
      LocationInstructions.new(FULL_INPUT).locate("SHOVEL").should be_truthy
      # puts "\nwhere is SHOVEL in full input?? ... #{LocationInstructions.new(FULL_INPUT).locate("SHOVEL")}\n\n"
    end
  end
end

describe "part 2" do
  pending "answer"
end

describe LocationInstructions do
  describe "parsing" do
    it "allows un-located nodes" do
      LocationInstructions.new("A is +1,-1 from B").definitions["A"].should contain(OffsetLocation.new(vector: {1,-1}, from: "B"))
    end

    it "allows multiple definitions" do
      definitions = LocationInstructions.new("A is +1,-1 from B\nA is 0,0 from C").definitions["A"]
      definitions.size.should eq(2)
      definitions.should contain(OffsetLocation.new(vector: {0,0}, from: "C"))
    end
  end

  describe "#locate" do
    describe "with a missing node" do
      it "returns nil" do
        LocationInstructions.new(SAMPLE_INPUT).locate("FOOBAR").should be_nil
      end
    end

    describe "with an un-located node" do
      it "returns nil" do
        LocationInstructions.new(SAMPLE_INPUT).locate("G").should be_nil
      end
    end

    describe "with an absolutely-located node" do
      it "returns the coords" do
        LocationInstructions.new(SAMPLE_INPUT).locate("A").should eq({10606,13707})
      end
    end

    describe "with a node offset to a missing node" do
      it "returns nil" do
        LocationInstructions.new("A is 0,0 from B").locate("A").should be_nil
      end
    end

    describe "with a node offset to an un-located node" do
      it "returns nil" do
        LocationInstructions.new("A is 0,0 from B\nB is -1,-1 from C").locate("A").should be_nil
      end
    end

    describe "with circularly-defined offset nodes" do
      it "returns nil" do
        LocationInstructions.new("A is 0,0 from B\nB is 10,10 from A").locate("A").should be_nil
      end
    end

    describe "with a node offset to a located node" do
      it "returns the coords + offset" do
        LocationInstructions.new("A is +3,+7 from B\nB is at 10,-20").locate("A").should eq({13,-13})
      end
    end

    describe "with a node between a missing node" do
      it "returns nil" do
        LocationInstructions.new("A is between B and C\nB is at 0,0").locate("A").should be_nil
      end
    end

    describe "with a node between an un-located node" do
      it "returns nil" do
        LocationInstructions.new("A is between B and C\nB is at 0,0\nC is +1,-2 from D").locate("A").should be_nil
      end
    end

    describe "with a node between two located nodes" do
      it "returns the calculated coords" do
        LocationInstructions.new("A is between B and C\nB is at 0,0\nC is at 2,2").locate("A").should eq({1,1})
      end
    end
  end
end

describe BetweenLocation do
  describe "#midpoint" do
    describe "with coordinate pairs that don't have an integer midpoint" do
      it "raises" do
        between_location = BetweenLocation.new(first: "A", second: "B")
        expect_raises(ArgumentError) do
          between_location.midpoint(first_coords: {0,0}, second_coords: {0,1})
        end
      end
    end
  end
end
