# frozen_string_literal: true

module RuboCop
  module Cop
    # Matchers for the block form of a sum, such as `inject(0) { |sum, e| sum + e }`.
    module SumBlock
      extend NodePattern::Macros

      def_node_matcher :sum_with_block_candidate?, <<~PATTERN
        (block
          $(call _ {:inject :reduce} $_init ?)
          (args (arg $_acc) (arg $_elem))
          $send)
      PATTERN

      def_node_matcher :acc_plus_elem?, <<~PATTERN
        (send (lvar %1) :+ (lvar %2))
      PATTERN
      alias elem_plus_acc? acc_plus_elem?

      def_node_matcher :acc_plus_elem_method, <<~PATTERN
        (send (lvar %1) :+ $(send (lvar %2) _))
      PATTERN

      private

      def elem_method_block_pass(body, var_acc, var_elem)
        call = acc_plus_elem_method(body, var_acc, var_elem)
        "&#{call.method_name.inspect}" if call && !call.operator_method?
      end
    end
  end
end
