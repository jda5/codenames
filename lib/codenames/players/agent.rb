require 'ruby_llm'
require_relative 'base'

module Codenames
  module Players
    class ClueSchema < Schematist::Schema
      string :word, description: 'A one-word clue relating to one or more of the words on the board'
      integer :count, description: 'The number of words the clue relates to.'
    end

    class AgentPlayer < Player
      def initialize
        super
        RubyLLM.configure do |config|
          config.openai_api_key = ENV.fetch('OPENAI_API_KEY')
        end

        instructions = File.read(File.join(__dir__, 'instructions.txt'), chomp: true)

        @chat = RubyLLM.chat(model: 'gpt-6.2-sol').with_thinking(effort: :high)
        @chat.with_instructions(instructions)
      end

      def give_clue(board, key)
        # Method should return Clue
        message = format_clue_message("It's your turn to give a clue.", board, key)

        loop do
          response = @chat.with_schema(Players::ClueSchema).ask message
          parsed = response.parsed

          clue = parsed['word']
          if clue.split.length != 1
            puts "Invalid clue: '#{clue}'"
            message = format_clue_message('Invalid clue. Your clue must be one word. Please try again.', board, key)
            next
          end

          count = parsed['count']
          if count.negative?
            puts "Invalid count: #{count}"
            message = format_clue_message(
              'Invalid clue. The number of words the clue relates to must be zero or greater. Please try again.', board, key
            )
            next
          end

          return Codenames::Players::Clue.new(word: clue, count: count)
        end
      end

      def make_guess(board, clue, prev_guesses)
        message = format_guess_message("It's your turn to guess!", board, prev_guesses, clue)

        # Remove the schema for free-form responses
        @chat.with_schema(nil)

        loop do
          response = @chat.ask message
          guess = response.content
          puts "Agent guessed: #{guess}"

          begin
            validate_guess!(board, guess, prev_guesses)
          rescue IllegalMoveError => e
            message = format_guess_message(e.to_s, board, prev_guesses, clue)
            next
          end

          return guess
        end
      end

      private

      def format_clue_message(message, board, key)
        <<~TEXT
          #{message}

          Board:

          #{Formatter.grid(board)}

          Your Key:

          #{Formatter.grid(key)}

          Enter a one-word clue followed by the number of words your clue relates to.
        TEXT
      end

      def format_guess_message(message, board, prev_guesses, clue)
        <<~TEXT
          #{message}

          Board:

          #{Formatter.grid(board)}

          Previous Guesses:

          #{prev_guesses}

          Your clue is:

          '#{clue}

          Enter your guess. It must be one of the words on the Board, or type 'end' to end your go and take a Timer Token.
        TEXT
      end
    end
  end
end
