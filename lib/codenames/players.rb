module Codenames
  class Player
    attr_reader :key
    attr_accessor :guesses

    def initialize(key)
      @key = key
      @guesses = []
    end
  end
end
