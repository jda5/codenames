require_relative 'keys'
require_relative 'roles'
require_relative 'players'
require_relative 'cells'

class InvalidMoveError < StandardError
end

class GameOverError < StandardError
end

module Codenames
  class GameState
    FILEPATH = 'words.txt'.freeze
    WORD_COUNT = 25

    attr_reader :words, :token_count, :p1, :p2, :gameover

    def initialize
      reset
    end

    def reset(token_count = 9)
      # get a new set of 25 words
      words = File.readlines(FILEPATH, chomp: true).shuffle
      @cells = words[...WORD_COUNT].map { |word| Cell.new(word) }

      # reset the token count
      @token_count = token_count

      # reset the Key and Players
      p1_key, p2_key = Key.generate
      @p1 = Player.new(p1_key)
      @p2 = Player.new(p2_key)

      # reset the game state
      @gameover = false
    end

    def make_guess(p1_turn, card_index)
      # check if the guess is legal
      legal?(p1_turn, card_index)

      # add the guess to the array of player guesses
      if p1_turn
        @p1.guesses.append(card_index)
      else
        @p2.guesses.append(card_index)
      end

      # check if the game is over!
      finished?
    end

    def end_turn
      raise GameOverError 'Game is already over. Cannot end turn' if @gameover

      @token_count -= 1

      return unless @token_count.zero?

      @gameover = true
    end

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

    def legal?(p1_turn, guess_index)
      raise GameOverError, 'The game is finished' if @gameover
      raise ArgumentError, 'Guess index must be between 0 and 24' unless guess_index.between?(0, WORD_COUNT - 1)

      guesses = p1_turn ? @p1.guesses : @p2.guesses
      raise InvalidMoveError, 'Player has already guessed this word' if guesses.include? guess_index

      return unless @cells[guess_index].role == Role::AGENT

      raise InvalidMoveError, 'This word is an agent and cannot be guessed again'
    end

    def finished?
      return @gameover if @gameover

      if @token_count.zero?
        @gameover = true
        return true
      end

      # there are three overlapping agents
      agents = Set.new

      [[@p2.key, @p1.guesses], [@p1.key, @p2.guesses]].each do |key, guesses|
        guesses.each do |guess|
          case key[guess]
          when Role::AGENT
            @cells[guess].role = Role::AGENT
            agents.add(guess)
          when Role::ASSASSIN
            @cells[guess].role = Role::ASSASSIN
            @gameover = true
            return true
          end
        end
      end

      # there are 15 agents to be guessed
      @gameover = true if agents.length == 15
      @gameover
    end
  end
end
