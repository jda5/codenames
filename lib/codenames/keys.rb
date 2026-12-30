require_relative 'roles'

module Codenames
  class Key
    attr_accessor :p1, :p2

    def initialize
      generate
    end

    def generate
      @p1 = Array.new(25, Role::BYSTANDER)
      @p2 = Array.new(25, Role::BYSTANDER)

      idxs = (0..24).to_a.shuffle

      agents = idxs[...15]
      # three of the nine agents are common
      agents[...9].each { |idx| p1[idx] = Role::AGENT }
      agents[6...].each { |idx| p2[idx] = Role::AGENT }

      # three assassins on each side equating to equate
      # to an Agent, a Bystander and a shared Assassin

      # agent
      @p1[agents[-1]] = Role::ASSASSIN
      @p2[agents[0]] = Role::ASSASSIN

      # shared
      @p1[idxs[15]] = Role::ASSASSIN
      @p2[idxs[15]] = Role::ASSASSIN

      # bystander
      @p1[idxs[16]] = Role::ASSASSIN
      @p2[idxs[17]] = Role::ASSASSIN
    end
  end
end
