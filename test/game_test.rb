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

  def test_players_clear_agents_and_win
    # ---------------------------------------- setup

    p1_guesses = (10..15).map { |i| "agent#{i}" }
    p2_guesses = (1..9).map { |i| "agent#{i}" }

    setup_game(p1_guesses, p2_guesses)

    @game.token_count = 9

    # ---------------------------------------- run

    # run the game loop
    @game.loop

    # ---------------------------------------- assert

    # players spent one token (winning doesn't spend a token)
    assert_equal(8, @game.token_count)

    # check game state
    assert_equal(Codenames::GameState::WIN, @game.state)
    assert_equal(p1_guesses, @game.p1_guesses)
    assert_equal(p2_guesses, @game.p2_guesses)

    # check the board was updated
    num_agents = @game.board.count { |cell| cell.role == Codenames::Role::AGENT }
    assert_equal(15, num_agents)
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
    assert_equal(Codenames::GameState::WIN, @game.state)

    # player two guesses once and player one guesses 5 times (9 - (5+1))
    assert_equal(3, @game.token_count)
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

    # negative tokens
    assert_equal(-1, @game.token_count)
  end

  def test_players_finish_game_on_sudden_death
    # ---------------------------------------- setup

    p1_guesses = (10..15).map { |i| "agent#{i}" }
    p2_guesses = (1..9).map { |i| "agent#{i}" }

    # p2 ends their go after guess 4 then p1 ends their go after guess 2
    # this leaves no further guesses and the players both need to clear
    # the agents without mistakes
    p1_guesses.insert(2, 'end')
    p2_guesses.insert(4, 'end')

    setup_game(p1_guesses, p2_guesses)

    @game.token_count = 2

    # ---------------------------------------- run

    # run the game loop
    @game.loop

    # ---------------------------------------- assert

    # check game state
    assert_equal Codenames::GameState::WIN, @game.state

    # game ends on 0 tokens!
    assert_equal(0, @game.token_count)
  end

  def test_player_guesses_assassin_and_the_game_ends
    # ---------------------------------------- setup

    p1_guesses = (10..15).map { |i| "agent#{i}" }
    p2_guesses = (1..9).map { |i| "agent#{i}" }

    # p1 and p2 initially guess two agents each, then
    # p2 guesses an assassin
    p2_guesses.insert(2, 'end')
    p1_guesses.insert(2, 'end')
    p2_guesses.insert(3, 'other16')

    setup_game(p1_guesses, p2_guesses)

    @game.token_count = 9

    # ---------------------------------------- run

    # run the game loop
    @game.loop

    # ---------------------------------------- assert

    # check game state
    assert_equal(Codenames::GameState::LOSE, @game.state)

    # p1 only made 3 guesses and p2 4 guesses
    assert_equal(3, @game.p1.guess_idx)
    assert_equal(4, @game.p2.guess_idx)

    # players only spend 2 tokens
    assert_equal(7, @game.token_count)
  end

  def test_player_lands_on_assassin_on_the_final_turn
    # ---------------------------------------- setup

    p1_guesses = (10..15).map { |i| "agent#{i}" }
    p2_guesses = (1..9).map { |i| "agent#{i}" }

    # p1 guesses an assassin on the final go with one agent left
    p1_guesses[-1] = 'other16'

    setup_game(p1_guesses, p2_guesses)

    @game.token_count = 3

    # ---------------------------------------- run

    # run the game loop
    @game.loop

    # ---------------------------------------- assert

    # check game state
    assert_equal(Codenames::GameState::LOSE, @game.state)

    # players only spend one token
    assert_equal(2, @game.token_count)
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
