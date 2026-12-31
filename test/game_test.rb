require_relative 'helper'

class GameTest < Minitest::Test
  def setup_game(p1_guesses, p2_guesses)
    key = Codenames::Key.new
    key.p1, key.p2 = mock_generate_key

    agents = (0...15).map { |idx| "agent#{idx + 1}" }
    others = (15...25).map { |idx| "other#{idx + 1}" }

    @game = Codenames::Game.new(
      p1: MockPlayer.new(p1_guesses),
      p2: MockPlayer.new(p2_guesses),
      words: agents + others,
      key: key
    )
  end

  def test_loop
    # ---------------------------------------- setup

    p1_guesses = %w[agent12 end agent13 end]
    p2_guesses = %w[agent2 end agent3 end]

    setup_game(p1_guesses, p2_guesses)

    @game.token_count = 4

    # ---------------------------------------- run

    # run the game loop
    @game.loop

    # ---------------------------------------- assert

    # both players guessed twice
    assert_equal 0, @game.token_count

    # check game state
    # TODO: Change this when we update the logic
    assert_equal Codenames::GameState::LOSE, @game.state
    assert_equal %w[agent12 agent13], @game.p1_guesses
    assert_equal %w[agent2 agent3], @game.p2_guesses

    # check the board was updated
    num_agents = @game.board.count { |cell| cell.role == Codenames::Role::AGENT }
    assert_equal 4, num_agents
  end

  def test_win_game_both_players_clear_agents
    # ---------------------------------------- setup

    p1_guesses = (10..15).map { |i| "agent#{i}" }
    p2_guesses = (1..9).map { |i| "agent#{i}" }

    setup_game(p1_guesses, p2_guesses)

    @game.token_count = 9

    # ---------------------------------------- run

    # run the game loop
    @game.loop

    # ---------------------------------------- assert

    # both players guessed twice
    assert_equal 7, @game.token_count

    # check game state
    assert_equal Codenames::GameState::WIN, @game.state

    # check the board was updated
    num_agents = @game.board.count { |cell| cell.role == Codenames::Role::AGENT }
    assert_equal 15, num_agents
  end

  def test_player_does_not_make_further_guesses_after_clearning_agents
    # ---------------------------------------- setup

    p1_guesses = (10..15).map { |i| ["agent#{i}", 'end'] }.flatten
    p2_guesses = (1..9).map { |i| "agent#{i}" }
    p2_guesses << 'end'

    setup_game(p1_guesses, p2_guesses)

    @game.token_count = 9

    # ---------------------------------------- run

    # run the game loop
    @game.loop

    # ---------------------------------------- assert

    # check game state
    assert_equal Codenames::GameState::WIN, @game.state

    # player two guesses once and player one guesses 6 times (9 - (6+1))
    assert_equal 2, @game.token_count
  end

  def test_players_run_out_of_tokens_and_lose
    # ---------------------------------------- setup

    p1_guesses = (10..15).map { |i| ["agent#{i}", 'end'] }.flatten
    p2_guesses = (1..9).map { |i| ["agent#{i}", 'end'] }.flatten

    setup_game(p1_guesses, p2_guesses)

    @game.token_count = 9

    # ---------------------------------------- run

    # run the game loop
    @game.loop

    # ---------------------------------------- assert

    # check game state
    assert_equal Codenames::GameState::LOSE, @game.state

    # no more tokens left
    # TODO: Update this logic
    assert_equal 0, @game.token_count
  end

  private

  def mock_generate_key
    p1 = Array.new(25, Codenames::Role::BYSTANDER)
    p2 = Array.new(25, Codenames::Role::BYSTANDER)

    idxs = (0..24).to_a
    agents = idxs[...15]

    # three of the nine agents are common
    agents[...9].each { |idx| p1[idx] = Codenames::Role::AGENT }
    agents[6...].each { |idx| p2[idx] = Codenames::Role::AGENT }

    # three assassins on each side equating to equate
    # to an Agent, a Bystander and a shared Assassin

    # agent
    p1[agents[-1]] = Codenames::Role::ASSASSIN
    p2[agents[0]] = Codenames::Role::ASSASSIN

    # shared
    p1[idxs[15]] = Codenames::Role::ASSASSIN
    p2[idxs[15]] = Codenames::Role::ASSASSIN

    # bystander
    p1[idxs[16]] = Codenames::Role::ASSASSIN
    p2[idxs[17]] = Codenames::Role::ASSASSIN

    [p1, p2]
  end
end
