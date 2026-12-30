module Codenames
  Clue = Data.define(:word, :count)

  class Player
    def give_clue
      # Method should return Clue
      raise NotImplementedError, "#{self.class} must implement giving a clue"
    end

    def make_guess(clue)
      # Method should return a string
      raise NotImplementedError, "#{self.class} must implement making a guess"
    end
  end

  class HumanPlayer < Player
    def give_clue
      puts 'Specify a word'
      word = gets.chomp

      puts 'Now specify how many words this clue relates to'
      count = gets.chomp.to_i

      Codenames::Clue.new(word: word, count: count)
    end

    def make_guess(clue)
      puts "Your clue is #{clue.word}: #{clue.value}"
      puts "Make a guess by typing a valid word or typing 'end' to end your turn"
      gets.chomp
    end
  end

  class AgentPlayer < Player
    # Implement LLM player
  end

  class TestPlayer < Player
    attr_reader :guess_idx

    def initialize(guesses = nil)
      super()
      @guesses = guesses || []
      @guess_idx = 0
    end

    def give_clue
      Codenames::Clue.new(word: 'test', count: 3)
    end

    def make_guess(_clue)
      guess = @guesses[@guess_idx]
      @guess_idx += 1
      guess
    end
  end
end
