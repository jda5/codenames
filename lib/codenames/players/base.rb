module Codenames
  module Players
    class IllegalMoveError < StandardError
    end

    Clue = Data.define(:word, :count) do
      def to_s
        "'#{word}' #{count}"
      end
    end

    class Player
      def give_clue(board, key, token_count)
        # Method should return Clue
        raise NotImplementedError, "#{self.class} must implement giving a clue"
      end

      def make_guess(board, clue, prev_guesses, token_count)
        # Method should return a string
        raise NotImplementedError, "#{self.class} must implement making a guess"
      end

      private

      def validate_guess!(board, guess, prev_guesses)
        raise ArgumentError, "Guess is of type #{guess.class}" unless guess.is_a? String
        return if guess == 'end'

        idx = board.index { |cell| cell.matches? guess }
        raise IllegalMoveError, "'#{guess}' is not a word on the board. Enter another guess." if idx.nil?
        raise IllegalMoveError, 'You have guessed this word before. Enter another guess.' if prev_guesses.include? guess
        raise IllegalMoveError, 'This word is already an agent. Enter another guess.' if board[idx].role == Role::AGENT
      end
    end
  end
end
