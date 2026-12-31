require_relative 'key'
require_relative 'role'
require_relative 'players'
require_relative 'cell'

module Codenames
  module GameState
    WIN = :win
    LOSE = :lose
    PLAYING = :playing
  end

  class Game
    attr_accessor :token_count, :key
    attr_reader :p1, :p2, :state, :p1_guesses, :p2_guesses, :board

    def self.random_words
      File.readlines(File.join(__dir__, 'words.txt'), chomp: true).sample(25)
    end

    def initialize(p1:, p2:, words: Game.random_words, key: nil, token_count: 9)
      @p1 = p1
      @p2 = p2
      @board = words.map { |word| Cell.new(word) }
      @key = key || Key.new
      @token_count = token_count
      @p1_guesses = []
      @p2_guesses = []
      @state = GameState::PLAYING
    end

    def loop
      p1_turn = true

      while @state == GameState::PLAYING
        if p1_turn
          clue_giver = @p1
          key = @key.p1
          guesser = @p2
          prev_guesses = @p2_guesses
        else
          clue_giver = @p2
          key = @key.p2
          guesser = @p1
          prev_guesses = @p1_guesses
        end

        # check if the number of agents the player has left
        agent_count = count_remaining_agents(key)
        if agent_count.zero?
          # if the player has no more agents to guess then switch player
          # without taking another token
          p1_turn = !p1_turn
          next
        end

        # player gives a clue
        clue = if @token_count.positive?
                 clue_giver.give_clue(@board, key)
               else
                 'Sudden death: all time tokens are gone. You are not given any more clues.'
               end

        while agent_count.positive?

          # player guesses
          guess = guesser.make_guess(@board, clue, prev_guesses)
          break if guess == 'end'

          # add the guess index to the array of player guesses
          prev_guesses.append(guess)

          # get the index of the cell corresponding to the guess
          cell_idx = @board.index { |cell| cell.equal? guess }

          # check the guess against the key to see what role the square is.
          # and update the board
          role = key[cell_idx]
          case role
          when Role::AGENT
            # guess was correct! player is allowd to continue guessing
            @board[cell_idx].role = Role::AGENT
          when Role::BYSTANDER
            # guess was incorrect. turn ends.
            break
          when Role::ASSASSIN
            # guess was incorrect. game ends.
            @board[cell_idx].role = Role::ASSASSIN
            @state = GameState::LOSE
            break
          end

          # recalculate the number of agents the player has left
          agent_count = count_remaining_agents(key)
        end

        @state = GameState::WIN if won?
        p1_turn = !p1_turn

        # Do not drop a token if the count is zero and the number of remaining agents are zero
        # The pther player needs to have a chance of completing their set (sudden death)
        next if agent_count.zero? && @token_count.zero?

        @token_count -= 1

        # TODO: The final round is a bit different from the last! No guesses are given and both players
        # are allowed to give clues.
        @state = GameState::LOSE if @token_count.negative? && (@state == GameState::PLAYING)

      end
    end

    private

    def count_remaining_agents(key)
      # each player has 9 agents in their key card
      agent_count = 9
      key.each_with_index do |role, i|
        agent_count -= 1 if role == @board[i].role && role == Role::AGENT
      end
      agent_count
    end

    def won?
      (count_remaining_agents(@key.p1) + count_remaining_agents(@key.p2)).zero?
    end
  end
end
