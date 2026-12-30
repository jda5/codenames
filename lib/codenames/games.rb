require_relative 'keys'
require_relative 'roles'
require_relative 'players'
require_relative 'cells'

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
      @state = GameState::PLAYING
    end

    def loop
      p1_turn = true
      while @state == GameState::PLAYING

        if p1_turn
          clue_giver = @p1
          key = @p1_key
          guesser = @p2
          guesses = @p2_guesses
        else
          clue_giver = @p2
          key = @p2_key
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

          # check the guess against the key to see what role the square is.
          # and update the board
          role = key[cell_idx]
          case role
          when Role::AGENT
            # guess was correct! player is allowd to continue guessing
            @cells[cell_idx].role = Role::AGENT
          when Role::BYSTANDER
            # guess was incorrect. turn ends.
            break
          when Role::ASSASSIN
            # guess was incorrect. game ends.
            @cells[cell_idx].role = Role::ASSASSIN
            @state = GameState::LOSE
            break
          end

          # recalculate the number of agents the player has left
          agent_count = count_remaining_agents(key)
        end

        @state = GameState::WIN if won?

        @token_count -= 1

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
          row << @cells[i].to_s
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
        agent_count -= 1 if role == @cells[i].role
      end
      agent_count
    end

    def won?
      (count_remaining_agents(@p1_key) + count_remaining_agents(@p2_key)).zero?
    end

    def legal?(p1_turn, word)
      raise GameOverError, 'The game is finished' unless @state == GameState::PLAYING

      idx = @cells.index { |cell| cell.equal? word }
      raise IllegalMoveError, "Guess '#{word}' is not a word on the board" if idx.nil?

      guesses = p1_turn ? @p1_guesses : @p2_guesses
      raise IllegalMoveError, 'Player has already guessed this word' if guesses.include? idx

      raise IllegalMoveError, 'This word is an agent and cannot be guessed again' unless @cells[idx].role == Role::AGENT

      idx
    end

    # def update_state
    #   return @state unless @state == GameState::PLAYING

    #   if @token_count.zero?
    #     @state = GameState::LOSE
    #     return @state
    #   end

    #   # there are three overlapping agents
    #   agents = Set.new

    #   [[@p2_key, @p1_guesses], [@p1_key, @p2_guesses]].each do |key, guesses|
    #     guesses.each do |guess|
    #       case key[guess]
    #       when Role::AGENT
    #         @cells[guess].role = Role::AGENT
    #         agents.add(guess)
    #       when Role::ASSASSIN
    #         @cells[guess].role = Role::ASSASSIN
    #         @state = GameState::LOSE
    #         return @state
    #       end
    #     end
    #   end

    #   # there are 15 agents to be guessed
    #   @state = GameState::WIN if agents.length == 15
    #   @state
    # end
  end
end
