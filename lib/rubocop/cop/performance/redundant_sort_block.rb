# frozen_string_literal: true

module RuboCop
  module Cop
    module Performance
      # Checks for redundant comparator blocks passed to `sort` and `sort!`.
      # Also checks `min`, `max`, and `minmax` on array literals. Other receivers,
      # such as ranges, can behave differently when given a block. For `minmax`
      # or a reversed comparator, the array must contain only integers, floats,
      # strings, or symbols of a single type. The blockless call can change
      # the order and number of comparisons.
      #
      # @example
      #   # bad
      #   array.sort { |a, b| a <=> b }
      #   array.sort! { |a, b| a <=> b }
      #   [1, 2].minmax { |a, b| a <=> b }
      #   [1, 2].min { |a, b| b <=> a }
      #
      #   # good
      #   array.sort
      #   array.sort!
      #   [1, 2].minmax
      #   [1, 2].max
      #
      class RedundantSortBlock < Base
        include SortBlock
        extend AutoCorrector

        MSG = 'Use `%<method>s` without block.'
        RESTRICT_ON_SEND = %i[refine using].freeze
        REVERSE_METHODS = { min: :max, max: :min }.freeze

        def_node_matcher :sort_call?, <<~PATTERN
          {(call _ {:sort :sort!}) (call array {:min :max}) (call #symmetric_literals? :minmax)}
        PATTERN

        def_node_matcher :symmetric_literals?, <<~PATTERN
          {(array int*) (array float+) (array str+) (array sym+)}
        PATTERN

        def on_send(node)
          @refinements_seen = true if node.receiver.nil? || node.self_receiver?
        end
        alias on_csend on_send

        # rubocop:disable-next InternalAffairs/ItblockHandler -- `it` block accepts only a single block parameter.
        def on_block(node)
          sort_with_block?(node) do |send, first, second, body|
            check_comparator(node, send, body, first, second)
          end
        end

        def on_numblock(node)
          sort_with_numblock?(node) do |send, count, body|
            check_comparator(node, send, body, :_1, :_2) if count == 2
          end
        end

        private

        def check_comparator(node, send, body, first, second)
          method = send.method_name
          return if @refinements_seen && method != :sort

          prefer = if replaceable_body?(body, first, second)
                     method
                   elsif replaceable_body?(body, second, first) && symmetric_literals?(send.receiver)
                     REVERSE_METHODS[method]
                   end
          return unless prefer

          register_offense(send, node, prefer)
        end

        def register_offense(send, node, prefer)
          range = sort_range(send, node)
          return if contains_comment_or_heredoc?(range)

          add_offense(range, message: format(MSG, method: prefer)) do |corrector|
            corrector.replace(range, prefer.to_s)
          end
        end

        def contains_comment_or_heredoc?(range)
          return false if range.single_line?

          processed_source.tokens_within(range).any? do |token|
            token.comment? || token.type == :tSTRING_END
          end
        end
      end
    end
  end
end
