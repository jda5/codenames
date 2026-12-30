require_relative 'base'

module Codenames
  module Players
    class HumanPlayer < Player
      def give_clue(board, key)
        puts <<~TEXT
          It's your turn to give a clue.

          Board:

          #{Formatter.grid(board)}

          Your Key:

          #{Formatter.grid(key)}

          Enter a one-word clue followed by the number of words your clue relates to.
        TEXT

        loop do
          clue = gets.chomp.split
          if clue.length != 2
            puts "Invalid clue. Your clue must be one word and one interger separated by a space, e.g. 'cold 3'"
            next
          end

          begin
            count = Interger(clue[1])
          rescue ArgumentError, TypeError
            puts "Invalid clue. Your clue must be one word and one interger separated by a space, e.g. 'cold 3'"
            next
          end

          return Codenames::Players::Clue.new(word: clue[0], count: count)
        end
      end

      def make_guess(board, clue, prev_guesses)
        puts <<~TEXT
          It's your turn to guess!

          Board:

          #{Formatter.grid(board)}

          Previous Guesses:

          #{prev_guesses}

          Your clue is:

          '#{clue.word}' #{clue.count}

          Enter your guess. It must be one of the words on the Board, or type 'end' to end your go and take a Timer Token.
        TEXT

        loop do
          guess = gets.chomp
          return guess if guess == 'end'

          begin
            legal_guess?(board, guess, prexv_guesses)
          rescue IllegalMoveError >> e
            puts e
            next
          end

          return guess
        end
      end
    end
  end
end
