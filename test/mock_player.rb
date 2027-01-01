require_relative '../lib/codenames/players'

class MockPlayer < Codenames::Players::Player
  attr_reader :guess_idx

  def initialize(guesses = nil)
    super()
    @guesses = guesses || []
    @guess_idx = 0
  end

  def give_clue(board, key, token_count)
    Codenames::Players::Clue.new(word: 'test', count: 3)
  end

  def make_guess(board, clue, prev_guesses, token_count)
    guess = @guesses[@guess_idx]
    @guess_idx += 1

    validate_guess!(board, guess, prev_guesses)

    guess
  end
end
