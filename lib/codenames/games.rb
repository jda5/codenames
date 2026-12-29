require_relative 'keys'
require_relative 'roles'
require_relative 'players'
require_relative 'cells'

# ==========================
# ========== TODO ==========
# ==========================
#
# 1. Check how many agents a player still has left.
# 2. If the player does not have any agents left then they don't give clues.
# 3. If both players don't have any agents left then they have won!
# 4. Only switch player if the other player still has agents left

module Codenames
  class IllegalMoveError < StandardError
  end

  class GameOverError < StandardError
  end

  module GameStates
    WIN = :win
    LOSE = :lose
    PLAYING = :playing
  end

  class Game
    FILEPATH = 'words.txt'.freeze
    WORD_COUNT = 25

    attr_reader :words, :token_count, :p1, :p2, :state

    def initialize(p1, p2)
      @p1 = p1
      @p2 = p2
      reset
    end

    def reset(token_count = 9)
      # get a new set of 25 words
      words = File.readlines(FILEPATH, chomp: true).shuffle
      @cells = words[...WORD_COUNT].map { |word| Cell.new(word) }

      # reset the token count
      @token_count = token_count

      # reset the player keys and guesses
      @p1_key, @p2_key = Key.generate
      @p1_guesses = []
      @p2_guesses = []

      # reset the game state
      @state = GameStates::PLAYING
    end

    def loop
      p1_turn = true
      while @state == GameStates::PLAYING
        if p1_turn
          clue_giver = @p1
          guesser = @p2
          guesses = @p2_guesses
        else
          clue_giver = @p2
          guesser = @p1
          guesses = @p1_guesses
        end

        clue = clue_giver.give_clue

        loop do
          guess = guesser.make_guess(clue)
          break if guess == 'end'

          # check if the guess is legal
          begin
            cell_idx = legal?(p1_turn, guess)
          rescue IllegalMoveError
            # prompt the user to make another guess
            next
          end

          # add the guess index to the array of player guesses
          guesses.append(cell_idx)

          # update the game state
          update_state

          # we also need to check if the player giving clues has finished
          # their clue giving
        end
      end
    end

    # def end_turn
    #   raise GameOverError 'Game is already over. Cannot end turn' if @state

    #   @token_count -= 1

    #   return unless @token_count.zero?

    #   @state = true
    # end

    def to_s
      string = ''
      (0...25).step(5) do |start|
        row = ''
        (start...(start + 5)).step(1) do |i|
          row << @cells[i].to_s
        end
        string << "#{row}\n"
      end
      string
    end

    private

    def legal?(p1_turn, word)
      raise GameOverError, 'The game is finished' unless @state == GameStates::PLAYING

      idx = @cells.index { |cell| cell.equal? word }
      raise IllegalMoveError, "Guess '#{word}' is not a word on the board" if idx.nil?

      guesses = p1_turn ? @p1_guesses : @p2_guesses
      raise IllegalMoveError, 'Player has already guessed this word' if guesses.include? idx

      raise IllegalMoveError, 'This word is an agent and cannot be guessed again' unless @cells[idx].role == Role::AGENT

      idx
    end

    def update_state
      return @state unless @state == GameStates::PLAYING

      if @token_count.zero?
        @state = GameStates::LOSE
        return @state
      end

      # there are three overlapping agents
      agents = Set.new

      [[@p2_key, @p1_guesses], [@p1_key, @p2_guesses]].each do |key, guesses|
        guesses.each do |guess|
          case key[guess]
          when Role::AGENT
            @cells[guess].role = Role::AGENT
            agents.add(guess)
          when Role::ASSASSIN
            @cells[guess].role = Role::ASSASSIN
            @state = GameStates::LOSE
            return @state
          end
        end
      end

      # there are 15 agents to be guessed
      @state = GameStates::WIN if agents.length == 15
      @state
    end
  end
end
