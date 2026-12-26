# frozen_string_literal: true

module RuboCop
  # RuboCop Performance project namespace.
  module Performance
    # Before RuboCop 1.92 only the first cop's incompatibility list was checked.
    REQUIRES_REVERSE_INCOMPATIBILITY = Gem::Version.new(RuboCop::Version::STRING) < Gem::Version.new('1.92')
  end
end
