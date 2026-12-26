# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Performance::RedundantSortBlock, :config do
  it 'registers an offense and corrects when sorting in direct order' do
    expect_offense(<<~RUBY)
      array.sort { |a, b| a <=> b }
            ^^^^^^^^^^^^^^^^^^^^^^^ Use `sort` without block.
    RUBY

    expect_correction(<<~RUBY)
      array.sort
    RUBY
  end

  it 'registers an offense and corrects when sorting in direct order with safe navigation' do
    expect_offense(<<~RUBY)
      array&.sort { |a, b| a <=> b }
             ^^^^^^^^^^^^^^^^^^^^^^^ Use `sort` without block.
    RUBY

    expect_correction(<<~RUBY)
      array&.sort
    RUBY
  end

  it 'does not register an offense when sorting in reverse order' do
    expect_no_offenses(<<~RUBY)
      array.sort { |a, b| b <=> a }
    RUBY
  end

  it 'does not register an offense when sorting in direct order by some property' do
    expect_no_offenses(<<~RUBY)
      array.sort { |a, b| a.x <=> b.x }
    RUBY
  end

  it 'does not register an offense when using `sort`' do
    expect_no_offenses(<<~RUBY)
      array.sort
    RUBY
  end

  it 'preserves in-place sorting and safe navigation' do
    expect_offense(<<~RUBY)
      values&.sort! { |x, y| x <=> y }
              ^^^^^^^^^^^^^^^^^^^^^^^^ Use `sort!` without block.
    RUBY

    expect_correction(<<~RUBY)
      values&.sort!
    RUBY
  end

  %i[min max minmax].each do |method|
    it "removes the direct comparator from Array##{method}" do
      expect_offense(<<~RUBY, method: method)
        [1, 2].#{method} { |a, b| a <=> b }
               ^{method}^^^^^^^^^^^^^^^^^^^ Use `#{method}` without block.
      RUBY

      expect_correction("[1, 2].#{method}\n")
    end

    it "allows #{method} on other receivers or with a count" do
      expect_no_offenses(<<~RUBY)
        items.#{method} { |a, b| a <=> b }
        (1.0..2.0).#{method} { |a, b| a <=> b }
        [x, y].#{method}(2) { |a, b| a <=> b }
      RUBY
    end
  end

  { min: :max, max: :min }.each do |method, opposite|
    it "uses #{opposite} for #{method} with a reverse comparator" do
      expect_offense(<<~RUBY, method: method)
        [1, 2].#{method} { |a, b| b <=> a }
               ^{method}^^^^^^^^^^^^^^^^^^^ Use `#{opposite}` without block.
      RUBY

      expect_correction("[1, 2].#{opposite}\n")
    end
  end

  it 'allows reverse comparators that cannot be removed' do
    expect_no_offenses(<<~RUBY)
      values.sort! { |a, b| b <=> a }
      [x, y].minmax { |a, b| b <=> a }
      [x, y].min { |a, b| b <=> a }
      [1, "two"].max { |a, b| b <=> a }
    RUBY
  end

  it 'preserves side effects, projections, and comments in the block' do
    expect_no_offenses(<<~RUBY)
      [x, y].min { |a, b| log(a, b); a <=> b }
      [x, y].max { |a, b| a.size <=> b.size }
      values.sort! do |a, b|
        # Keep this comment.
        a <=> b
      end
    RUBY
  end

  it 'allows minmax to compare objects with a custom comparator' do
    expect_no_offenses(<<~RUBY)
      [x, y].minmax { |a, b| a <=> b }
    RUBY
  end

  %w[using self.using self&.using].each do |using|
    it "allows comparisons after activating refinements with #{using}" do
      expect_no_offenses(<<~RUBY)
        #{using}(CustomOrdering)
        [1, 2].sort! { |a, b| a <=> b }
        [1, 2].min { |a, b| a <=> b }
      RUBY
    end
  end

  it 'allows comparisons within a refinement definition' do
    expect_no_offenses(<<~RUBY)
      module ReverseOrdering
        refine Integer do
          def minimum
            [1, 2].min { |a, b| a <=> b }
          end
        end
      end
    RUBY
  end

  it 'preserves a heredoc whose contents fall inside the block' do
    expect_no_offenses(<<~RUBY)
      [<<~TEXT, other].min do |a, b|
        value
      TEXT
        a <=> b
      end
    RUBY
  end

  context 'when using numbered parameter', :ruby27 do
    it 'corrects a reverse comparator and preserves a trailing comment' do
      expect_offense(<<~RUBY)
        [1, 2]&.min { _2 <=> _1 } # Keep this comment.
                ^^^^^^^^^^^^^^^^^ Use `max` without block.
      RUBY

      expect_correction(<<~RUBY)
        [1, 2]&.max # Keep this comment.
      RUBY
    end

    it 'registers an offense and corrects when sorting in direct order' do
      expect_offense(<<~RUBY)
        array.sort { _1 <=> _2 }
              ^^^^^^^^^^^^^^^^^^ Use `sort` without block.
      RUBY

      expect_correction(<<~RUBY)
        array.sort
      RUBY
    end

    it 'registers an offense and corrects when sorting in direct order with safe navigation' do
      expect_offense(<<~RUBY)
        array&.sort { _1 <=> _2 }
               ^^^^^^^^^^^^^^^^^^ Use `sort` without block.
      RUBY

      expect_correction(<<~RUBY)
        array&.sort
      RUBY
    end

    it 'does not register an offense when sorting in reverse order' do
      expect_no_offenses(<<~RUBY)
        array.sort { _2 <=> _1 }
      RUBY
    end

    it 'does not register an offense when sorting in direct order by some property' do
      expect_no_offenses(<<~RUBY)
        array.sort { _1.x <=> _2.x }
      RUBY
    end
  end
end
