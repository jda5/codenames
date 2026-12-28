module Codenames
  class Cell
    CELL_WIDTH = 16

    attr_accessor :role
    attr_reader :word

    def initialize(word)
      @word = word
      @role = nil
    end

    def to_s
      text = @role.nil? ? @word : "[#{@role}]"
      "#{text}#{' ' * (CELL_WIDTH - text.length)}"
    end
  end
end
