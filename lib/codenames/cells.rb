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

    def format
      text = @role.nil? ? @word : "[#{@role}]"
      "#{text}#{' ' * (CELL_WIDTH - text.length)}"
    end

    def to_s
      "Cell(word=#{@word} role=#{@role || 'nil'})"
    end
  end
end
