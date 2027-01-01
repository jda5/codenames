require_relative 'base'

module Codenames
  module Players
    class HumanPlayer < Player
      def give_clue(board, key, token_count)
        system 'clear'
        puts <<~TEXT
          It's your turn to give a clue.

          Remaining tokens: #{token_count}

          Board:

          #{Formatter.grid(board)}

          Your Key:

          #{Formatter.grid(key)}

          Enter a one-word clue followed by the number of words your clue relates to.
        TEXT

        loop do
          clue = gets.chomp.split
          if clue.length != 2
            puts "Invalid clue. Your clue must be one word and one integer separated by a space, e.g. 'cold 3'"
            next
          end

          begin
            count = Integer(clue[1])
          rescue ArgumentError, TypeError
            puts "Invalid clue. Your clue must be one word and one integer separated by a space, e.g. 'cold 3'"
            next
          end

          if count.negative?
            puts 'Invalid clue. The number of words the clue relates to must be zero or greater'
            next
          end

          return Codenames::Players::Clue.new(word: clue[0], count: count)
        end
      end

      def make_guess(board, clue, prev_guesses, token_count)
        system 'clear'
        puts <<~TEXT
          It's your turn to guess!

          Remaining tokens: #{token_count}

          Board:

          #{Formatter.grid(board)}

          Previous Guesses:

          #{prev_guesses}

          Your clue is:

          #{clue}

          Enter your guess. It must be one of the words on the Board, or type 'end' to end your go and take a Timer Token.
        TEXT

        loop do
          guess = gets.chomp.downcase

          begin
            validate_guess!(board, guess, prev_guesses)
          rescue IllegalMoveError => e
            puts e
            next
          end

          return guess
        end
      end
    end
  end
end
