# frozen_string_literal: true

require 'rubocop'

require_relative 'rubocop/performance'
require_relative 'rubocop/performance/version'
require_relative 'rubocop/performance/plugin'
require_relative 'rubocop/cop/performance'

if RuboCop::Performance::REQUIRES_REVERSE_INCOMPATIBILITY
  {
    RuboCop::Cop::Layout::SingleLineBlockChain => :Count,
    RuboCop::Cop::Lint::UnusedMethodArgument => :BlockGivenWithExplicitBlock,
    RuboCop::Cop::Naming::BlockForwarding => :BlockGivenWithExplicitBlock
  }.each do |cop, name|
    compatibility = Module.new do
      define_method(:autocorrect_incompatible_with) do
        super() + [RuboCop::Cop::Performance.const_get(name)]
      end
    end

    cop.singleton_class.prepend(compatibility)
  end
end
