module Codenames
  class Cell
    attr_accessor :role
    attr_reader :word

    def initialize(word)
      @word = word.downcase.chomp
      @role = nil
    end

    def matches?(cell)
      @word == cell.downcase.chomp
    end

    def to_s
      @role.nil? ? @word : "[#{@role}]"
    end
  end
end
