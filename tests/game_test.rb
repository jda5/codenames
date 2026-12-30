require_relative 'test_helper'

class GameTest < Minitest::Test
  def setup
    key = Codenames::Key.new
    key.p1, key.p2 = mock_generate_key

    agents = (0...15).map { |idx| "agent#{idx + 1}" }
    others = (15...25).map { |idx| "other#{idx + 1}" }

    @game = Codenames::Game.new(
      p1: Codenames::TestPlayer.new(%w[agent12 end agent13 end]),
      p2: Codenames::TestPlayer.new(%w[agent2 end agent3 end]),
      words: agents + others,
      key: key
    )
  end

  def test_loop
    @game.token_count = 4

    # run the game loop
    @game.loop

    # both players guessed twice
    assert_equal 0, @game.token_count

    # check game state
    # TODO: Change this when we update the logic
    assert_equal Codenames::GameState::LOSE, @game.state
    assert_equal [11, 12], @game.p1_guesses
    assert_equal [1, 2], @game.p2_guesses

    # check the cells were updated
    num_agents = @game.cells.count { |cell| cell.role == Codenames::Role::AGENT }
    assert_equal 4, num_agents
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
