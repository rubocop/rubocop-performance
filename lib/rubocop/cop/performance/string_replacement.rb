# frozen_string_literal: true

module RuboCop
  module Cop
    module Performance
      # Identifies places where `gsub` can be replaced by `tr` or `delete`.
      #
      # @example
      #   # bad
      #   'abc'.gsub('b', 'd')
      #   'abc'.gsub('a', '')
      #   'abc'.gsub(/a/, 'd')
      #   'abc'.gsub!('a', 'd')
      #   str.gsub(8203.chr('UTF-8'), '')
      #
      #   # good
      #   'abc'.gsub(/.*/, 'a')
      #   'abc'.gsub(/a+/, 'd')
      #   'abc'.tr('b', 'd')
      #   'a b c'.delete(' ')
      #   str.delete(8203.chr('UTF-8'))
      class StringReplacement < Base
        include RangeHelp
        extend AutoCorrector

        MSG = 'Use `%<prefer>s` instead of `%<current>s`.'
        RESTRICT_ON_SEND = %i[gsub gsub!].freeze
        DETERMINISTIC_REGEX = /\A(?:#{LITERAL_REGEX})+\Z/.freeze
        DELETE = 'delete'
        TR = 'tr'
        BANG = '!'

        def_node_matcher :string_replacement?, <<~PATTERN
          (call _ {:gsub :gsub!}
                    ${regexp str (send int :chr {str const}?)
                      (send (const nil? :Regexp) {:new :compile} _)}
                    $str)
        PATTERN

        def on_send(node)
          string_replacement?(node) do |first_param, second_param|
            return if second_param.value.length > 1

            pattern = single_character_pattern(first_param)
            return unless pattern

            offense(node, first_param, pattern, second_param.value.empty?)
          end
        end
        alias on_csend on_send

        private

        def offense(node, first_param, pattern, delete)
          replacement = "#{delete ? DELETE : TR}#{BANG if node.bang_method?}"
          message = format(MSG, prefer: replacement, current: node.method_name)

          add_offense(range(node), message: message) do |corrector|
            corrector.replace(node.loc.selector, replacement)
            corrector.replace(first_param, pattern) unless pattern == first_param.source
            remove_second_param(corrector, node, first_param) if delete
          end
        end

        def single_character_pattern(node)
          if node.str_type?
            node.source if node.value.length == 1
          elsif node.send_type? && node.method?(:chr)
            node.source
          else
            single_character_regex(node)
          end
        end

        def single_character_regex(node)
          source, options = node.regexp_type? ? source_from_regex_literal(node) : source_from_regex_constructor(node)
          return if options || !source.is_a?(String) || !DETERMINISTIC_REGEX.match?(source)

          character = interpret_string_escapes(source)
          to_string_literal(character) if character.length == 1
        end

        def source_from_regex_literal(node)
          regex, options = *node
          source, = *regex
          options, = *options
          [source, options]
        end

        def source_from_regex_constructor(node)
          _const, _init, regex = *node
          case regex.type
          when :regexp
            source_from_regex_literal(regex)
          when :str
            source, = *regex
            source
          end
        end

        def range(node)
          range_between(node.loc.selector.begin_pos, node.source_range.end_pos)
        end

        def method_suffix(node)
          node.loc.end ? node.loc.end.source : ''
        end

        def remove_second_param(corrector, node, first_param)
          end_range = range_between(first_param.source_range.end_pos, node.source_range.end_pos)

          corrector.replace(end_range, method_suffix(node))
        end
      end
    end
  end
end
