require_relative 'key'
require_relative 'role'
require_relative 'player'
require_relative 'cell'

module Codenames
  class IllegalMoveError < StandardError
  end

  class GameOverError < StandardError
  end

  module GameState
    WIN = :win
    LOSE = :lose
    PLAYING = :playing
  end

  class Game
    FILEPATH = 'words.txt'.freeze
    WORD_COUNT = 25

    attr_accessor :token_count, :key
    attr_reader :p1, :p2, :state, :p1_guesses, :p2_guesses, :board

    def self.random_words
      File.readlines(FILEPATH, chomp: true).shuffle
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
          guesses = @p2_guesses
        else
          clue_giver = @p2
          key = @key.p2
          guesser = @p1
          guesses = @p1_guesses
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
        clue = clue_giver.give_clue

        while agent_count.positive?

          # player guesses
          guess = guesser.make_guess(clue, guesses, @board)
          break if guess == 'end'

          # check if the guess is legal
          begin
            cell_idx = legal?(p1_turn, guess)
          rescue IllegalMoveError => e
            # prompt the user to make another guess
            puts e
            next
          end

          # add the guess index to the array of player guesses
          guesses.append(guess)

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

        @token_count -= 1
        p1_turn = !p1_turn

        # TODO: The final round is a bit different from the last! No guesses are given and both players
        # are allowed to give clues.
        @state = GameState::LOSE if @token_count.zero? && (@state == GameState::PLAYING)

      end
    end

    def to_s
      string = ''
      (0...25).step(5) do |start|
        row = ''
        (start...(start + 5)).step(1) do |i|
          row << @board[i].format
        end
        string << "#{row}\n"
      end
      string
    end

    private

    def count_remaining_agents(key)
      # each player has 9 agents in their key card
      agent_count = 9
      key.each_with_index do |role, i|
        agent_count -= 1 if role == @board[i].role
      end
      agent_count
    end

    def won?
      (count_remaining_agents(@key.p1) + count_remaining_agents(@key.p2)).zero?
    end

    def legal?(p1_turn, word)
      raise GameOverError, 'The game is finished' unless @state == GameState::PLAYING

      idx = @board.index { |cell| cell.equal? word }
      raise IllegalMoveError, "Guess '#{word}' is not a word on the board" if idx.nil?

      guesses = p1_turn ? @p1_guesses : @p2_guesses
      raise IllegalMoveError, 'Player has already guessed this word' if guesses.include? word

      raise IllegalMoveError, 'This word is an agent and cannot be guessed again' if @board[idx].role == Role::AGENT

      idx
    end
  end
end
