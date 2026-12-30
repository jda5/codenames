module Codenames
  class Cell
    CELL_WIDTH = 16

    attr_accessor :role
    attr_reader :word

    def initialize(word)
      @word = word.downcase.chomp
      @role = nil
    end

    def equal?(other)
      @word == other.downcase.chomp
    end

    def to_s
      @role.nil? ? @word : "[#{@role}]"
    end
  end
end
