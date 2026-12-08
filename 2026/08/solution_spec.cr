require "spec"
require "./solution"

SAMPLE_INPUT = "
Seed: abcde
Password start: 60
Password length: 8
"
FULL_INPUT   = File.read("#{__DIR__}/input.txt")

describe "part 1" do
  describe "sample data" do
    it "calculates the answer" do
      PasswordGenerator.new(SAMPLE_INPUT).generate_password.should eq("dceacbed")
    end
  end
  describe "full data" do
    it "calculates the answer" do
      PasswordGenerator.new(FULL_INPUT).generate_password.should eq("ngtrwmtgjwmkktrw")
    end
  end
end

describe "part 2" do
  pending "answer"
end
