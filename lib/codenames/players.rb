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
end
