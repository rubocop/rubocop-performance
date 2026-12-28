# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Performance::Sum, :config do
  let(:cop_config) { { 'SafeAutoCorrect' => false, 'OnlySumOrWithInitialValue' => false } }

  %i[inject reduce].each do |method|
    it "registers an offense and corrects when using `array.#{method}(10, :+)`" do
      expect_offense(<<~RUBY, method: method)
        array.#{method}(10, :+)
              ^{method}^^^^^^^^ Use `sum(10)` instead of `#{method}(10, :+)`.
      RUBY

      expect_correction(<<~RUBY)
        array.sum(10)
      RUBY
    end

    it "registers an offense and corrects when using `array&.#{method}(10, :+)`" do
      expect_offense(<<~RUBY, method: method)
        array&.#{method}(10, :+)
               ^{method}^^^^^^^^ Use `sum(10)` instead of `#{method}(10, :+)`.
      RUBY

      expect_correction(<<~RUBY)
        array&.sum(10)
      RUBY
    end

    it "registers an offense and corrects when using `array.#{method}(10) { |acc, elem| acc + elem }`" do
      expect_offense(<<~RUBY, method: method)
        array.#{method}(10) { |acc, elem| acc + elem }
              ^{method}^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `sum(10)` instead of `#{method}(10) { |acc, elem| acc + elem }`.
      RUBY

      expect_correction(<<~RUBY)
        array.sum(10)
      RUBY
    end

    it "registers an offense and corrects when using `array&.#{method}(10) { |acc, elem| acc + elem }`" do
      expect_offense(<<~RUBY, method: method)
        array&.#{method}(10) { |acc, elem| acc + elem }
               ^{method}^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `sum(10)` instead of `#{method}(10) { |acc, elem| acc + elem }`.
      RUBY

      expect_correction(<<~RUBY)
        array&.sum(10)
      RUBY
    end

    it "registers an offense and corrects when using `array.#{method}(10) { |acc, elem| elem + acc }`" do
      expect_offense(<<~RUBY, method: method)
        array.#{method}(10) { |acc, elem| elem + acc }
              ^{method}^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `sum(10)` instead of `#{method}(10) { |acc, elem| elem + acc }`.
      RUBY

      expect_correction(<<~RUBY)
        array.sum(10)
      RUBY
    end

    it "registers an offense and corrects when using `array.#{method}(0, :+)`" do
      expect_offense(<<~RUBY, method: method)
        array.#{method}(0, :+)
              ^{method}^^^^^^^ Use `sum` instead of `#{method}(0, :+)`.
      RUBY

      expect_correction(<<~RUBY)
        array.sum
      RUBY
    end

    it "registers an offense and corrects when using `array.#{method} 0, :+`" do
      expect_offense(<<~RUBY, method: method)
        array.#{method} 0, :+
              ^{method}^^^^^^ Use `sum` instead of `#{method}(0, :+)`.
      RUBY

      expect_correction(<<~RUBY)
        array.sum
      RUBY
    end

    it "registers an offense and corrects when using `array.#{method}(0.0, :+)`" do
      expect_offense(<<~RUBY, method: method)
        array.#{method}(0.0, :+)
              ^{method}^^^^^^^^^ Use `sum(0.0)` instead of `#{method}(0.0, :+)`.
      RUBY

      expect_correction(<<~RUBY)
        array.sum(0.0)
      RUBY
    end

    it "registers an offense and corrects when using `array.#{method}(init, :+)`" do
      expect_offense(<<~RUBY, method: method)
        array.#{method}(init, :+)
              ^{method}^^^^^^^^^^ Use `sum(init)` instead of `#{method}(init, :+)`.
      RUBY

      expect_correction(<<~RUBY)
        array.sum(init)
      RUBY
    end

    it "registers an offense and corrects when using `array.#{method}(0) { |sum, elem| sum + elem.to_i }`" do
      expect_offense(<<~RUBY, method: method)
        array.#{method}(0) { |sum, elem| sum + elem.to_i }
              ^{method}^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `sum(&:to_i)` instead of `%{method}(0) { |sum, elem| sum + elem.to_i }`.
      RUBY

      expect_correction(<<~RUBY)
        array.sum(&:to_i)
      RUBY
    end

    it "keeps the initial value when using `array.#{method}(10) { |sum, elem| sum + elem.abs }`" do
      expect_offense(<<~RUBY, method: method)
        array.#{method}(10) { |sum, elem| sum + elem.abs }
              ^{method}^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `sum(10, &:abs)` instead of `%{method}(10) { |sum, elem| sum + elem.abs }`.
      RUBY

      expect_correction(<<~RUBY)
        array.sum(10, &:abs)
      RUBY
    end

    it "accepts `array.#{method} { |sum, elem| sum + elem.to_i }` without an initial value" do
      expect_no_offenses(<<~RUBY)
        array.#{method} { |sum, elem| sum + elem.to_i }
      RUBY
    end

    [
      'elem.to_i + sum', 'sum + elem.round(2)', 'sum + elem&.to_i', 'sum + -elem', 'sum + sum.size',
      'sum + other.to_i'
    ].each do |body|
      it "does not register an offense when using `array.#{method}(0) { |sum, elem| #{body} }`" do
        expect_no_offenses(<<~RUBY)
          array.#{method}(0) { |sum, elem| #{body} }
        RUBY
      end
    end

    context 'when `OnlySumOrWithInitialValue: true`' do
      let(:cop_config) { { 'OnlySumOrWithInitialValue' => true } }

      it "registers an offense and corrects when using `array.#{method}(10, :+)`" do
        expect_offense(<<~RUBY, method: method)
          array.#{method}(10, :+)
                ^{method}^^^^^^^^ Use `sum(10)` instead of `#{method}(10, :+)`.
        RUBY

        expect_correction(<<~RUBY)
          array.sum(10)
        RUBY
      end

      it "registers an offense and corrects when using `array.#{method}(10) { |acc, elem| acc + elem }`" do
        expect_offense(<<~RUBY, method: method)
          array.#{method}(10) { |acc, elem| acc + elem }
                ^{method}^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `sum(10)` instead of `#{method}(10) { |acc, elem| acc + elem }`.
        RUBY

        expect_correction(<<~RUBY)
          array.sum(10)
        RUBY
      end

      it "registers an offense and corrects when using `array.#{method}(10) { |acc, elem| elem + acc }`" do
        expect_offense(<<~RUBY, method: method)
          array.#{method}(10) { |acc, elem| elem + acc }
                ^{method}^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `sum(10)` instead of `#{method}(10) { |acc, elem| elem + acc }`.
        RUBY

        expect_correction(<<~RUBY)
          array.sum(10)
        RUBY
      end

      it "registers an offense and corrects when using `array.#{method}(0, :+)`" do
        expect_offense(<<~RUBY, method: method)
          array.#{method}(0, :+)
                ^{method}^^^^^^^ Use `sum` instead of `#{method}(0, :+)`.
        RUBY

        expect_correction(<<~RUBY)
          array.sum
        RUBY
      end

      it "registers an offense and corrects when using `array.#{method} 0, :+`" do
        expect_offense(<<~RUBY, method: method)
          array.#{method} 0, :+
                ^{method}^^^^^^ Use `sum` instead of `#{method}(0, :+)`.
        RUBY

        expect_correction(<<~RUBY)
          array.sum
        RUBY
      end

      it "registers an offense and corrects when using `array.#{method}(0.0, :+)`" do
        expect_offense(<<~RUBY, method: method)
          array.#{method}(0.0, :+)
                ^{method}^^^^^^^^^ Use `sum(0.0)` instead of `#{method}(0.0, :+)`.
        RUBY

        expect_correction(<<~RUBY)
          array.sum(0.0)
        RUBY
      end

      it "registers an offense and corrects when using `array.#{method}(init, :+)`" do
        expect_offense(<<~RUBY, method: method)
          array.#{method}(init, :+)
                ^{method}^^^^^^^^^^ Use `sum(init)` instead of `#{method}(init, :+)`.
        RUBY

        expect_correction(<<~RUBY)
          array.sum(init)
        RUBY
      end

      it "registers an offense and corrects when using `array.#{method}(0, &:+)`" do
        expect_offense(<<~RUBY, method: method)
          array.#{method}(0, &:+)
                ^{method}^^^^^^^^ Use `sum` instead of `#{method}(0, &:+)`.
        RUBY

        expect_correction(<<~RUBY)
          array.sum
        RUBY
      end

      it 'does not register an offense on `&:+` when initial value is not provided' do
        expect_no_offenses(<<~RUBY)
          array.#{method}(&:+)
        RUBY
      end

      it 'does not register an offense on array literals' do
        expect_no_offenses(<<~RUBY)
          [1, 2, 3].#{method}(:+)
        RUBY
      end

      it 'does not register an offense when the array is empty' do
        expect_no_offenses(<<~RUBY)
          [].#{method}(:+)
        RUBY
      end

      it 'does not register an offense when block does not implement summation' do
        expect_no_offenses(<<~RUBY)
          array.#{method} { |acc, elem| elem * 2 }
        RUBY
      end

      it 'does not register an offense when using `sum`' do
        expect_no_offenses(<<~RUBY)
          array.sum
        RUBY
      end
    end

    context 'when `SafeAutoCorrect: true' do
      let(:cop_config) { { 'SafeAutoCorrect' => true } }

      it 'does not autocorrect `:+` when initial value is not provided' do
        expect_offense(<<~RUBY, method: method)
          array.#{method}(:+)
                ^{method}^^^^ Use `sum` instead of `#{method}(:+)`, unless calling `#{method}(:+)` on an empty array.
        RUBY

        expect_no_corrections
      end

      it 'does not autocorrect `&:+` when initial value is not provided' do
        expect_offense(<<~RUBY, method: method)
          array.#{method}(&:+)
                ^{method}^^^^^ Use `sum` instead of `#{method}(&:+)`, unless calling `#{method}(&:+)` on an empty array.
        RUBY

        expect_no_corrections
      end

      it 'does not autocorrect `:+` without brackets when initial value is not provided' do
        expect_offense(<<~RUBY, method: method)
          array.#{method} :+
                ^{method}^^^ Use `sum` instead of `#{method}(:+)`, unless calling `#{method}(:+)` on an empty array.
        RUBY

        expect_no_corrections
      end
    end

    it "registers an offense and corrects when using `array.#{method}(0, &:+)`" do
      expect_offense(<<~RUBY, method: method)
        array.#{method}(0, &:+)
              ^{method}^^^^^^^^ Use `sum` instead of `#{method}(0, &:+)`.
      RUBY

      expect_correction(<<~RUBY)
        array.sum
      RUBY
    end

    it 'autocorrects `&:+` when initial value is not provided' do
      expect_offense(<<~RUBY, method: method)
        array.#{method}(&:+)
              ^{method}^^^^^ Use `sum` instead of `#{method}(&:+)`, unless calling `#{method}(&:+)` on an empty array.
      RUBY

      expect_correction(<<~RUBY)
        array.sum
      RUBY
    end

    it 'autocorrects `:+` when initial value is not provided' do
      expect_offense(<<~RUBY, method: method)
        array.#{method}(:+)
              ^{method}^^^^ Use `sum` instead of `#{method}(:+)`, unless calling `#{method}(:+)` on an empty array.
      RUBY

      expect_correction(<<~RUBY)
        array.sum
      RUBY
    end

    it 'autocorrects `:+` without brackets when initial value is not provided' do
      expect_offense(<<~RUBY, method: method)
        array.#{method} :+
              ^{method}^^^ Use `sum` instead of `#{method}(:+)`, unless calling `#{method}(:+)` on an empty array.
      RUBY

      expect_correction(<<~RUBY)
        array.sum
      RUBY
    end

    it 'autocorrects `:+` on array literals when initial value is not provided' do
      expect_offense(<<~RUBY, method: method)
        [1, 2, 3].#{method}(:+)
                  ^{method}^^^^ Use `sum` instead of `#{method}(:+)`.
      RUBY

      expect_correction(<<~RUBY)
        [1, 2, 3].sum
      RUBY
    end

    it 'does not register an offense when the array is empty' do
      expect_no_offenses(<<~RUBY)
        [].#{method}(:+)
      RUBY
    end

    it 'does not register an offense when block does not implement summation' do
      expect_no_offenses(<<~RUBY)
        array.#{method} { |acc, elem| elem * 2 }
      RUBY
    end

    it 'does not register an offense when using `sum`' do
      expect_no_offenses(<<~RUBY)
        array.sum
      RUBY
    end

    context 'when Ruby 2.3 or lower', :ruby23, unsupported_on: :prism do
      it "does not register an offense when using `array.#{method}(10, :+)`" do
        expect_no_offenses(<<~RUBY)
          array.#{method}(10, :+)
        RUBY
      end
    end
  end

  %i[map collect].each do |method|
    it "registers an offense and corrects when using `array.#{method} { |elem| elem ** 2 }.sum`" do
      expect_offense(<<~RUBY, method: method)
        array.%{method} { |elem| elem ** 2 }.sum
              ^{method}^^^^^^^^^^^^^^^^^^^^^^^^^ Use `sum { ... }` instead of `%{method} { ... }.sum`.
      RUBY

      expect_correction(<<~RUBY)
        array.sum { |elem| elem ** 2 }
      RUBY
    end

    it "registers an offense and corrects when using `array&.#{method} { |elem| elem ** 2 }&.sum`" do
      expect_offense(<<~RUBY, method: method)
        array&.%{method} { |elem| elem ** 2 }&.sum
               ^{method}^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `sum { ... }` instead of `%{method} { ... }&.sum`.
      RUBY

      expect_correction(<<~RUBY)
        array&.sum { |elem| elem ** 2 }
      RUBY
    end

    it "registers an offense and corrects when using `array.#{method}(&:count).sum`" do
      expect_offense(<<~RUBY, method: method)
        array.%{method}(&:count).sum
              ^{method}^^^^^^^^^^^^^ Use `sum { ... }` instead of `%{method} { ... }.sum`.
      RUBY

      expect_correction(<<~RUBY)
        array.sum(&:count)
      RUBY
    end

    it "registers an offense and corrects when using `array&.#{method}(&:count)&.sum`" do
      expect_offense(<<~RUBY, method: method)
        array&.%{method}(&:count)&.sum
               ^{method}^^^^^^^^^^^^^^ Use `sum { ... }` instead of `%{method} { ... }&.sum`.
      RUBY

      expect_correction(<<~RUBY)
        array&.sum(&:count)
      RUBY
    end

    it "registers an offense and corrects when using `#{method}(&:count).sum`" do
      expect_offense(<<~RUBY, method: method)
        %{method}(&:count).sum
        ^{method}^^^^^^^^^^^^^ Use `sum { ... }` instead of `%{method} { ... }.sum`.
      RUBY

      expect_correction(<<~RUBY)
        sum(&:count)
      RUBY
    end

    it "registers an offense and corrects when using `array.#{method}(&:count).sum(10)`" do
      expect_offense(<<~RUBY, method: method)
        array.%{method}(&:count).sum(10)
              ^{method}^^^^^^^^^^^^^^^^^ Use `sum(10) { ... }` instead of `%{method} { ... }.sum(10)`.
      RUBY

      expect_correction(<<~RUBY)
        array.sum(10, &:count)
      RUBY
    end

    it "registers an offense and corrects when using `array.#{method} { elem ** 2 }.sum(10)`" do
      expect_offense(<<~RUBY, method: method)
        array.%{method} { |elem| elem ** 2 }.sum(10)
              ^{method}^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `sum(10) { ... }` instead of `%{method} { ... }.sum(10)`.
      RUBY

      expect_correction(<<~RUBY)
        array.sum(10) { |elem| elem ** 2 }
      RUBY
    end

    it "does not register an offense when using `array.#{method}(&:count).sum { |elem| elem ** 2 }`" do
      expect_no_offenses(<<~RUBY)
        array.#{method}(&:count).sum { |elem| elem ** 2 }
      RUBY
    end

    it "does not register an offense when using `array.#{method}(&:count).sum(&:count)`" do
      expect_no_offenses(<<~RUBY)
        array.#{method}(&:count).sum(&:count)
      RUBY
    end

    context 'when `SafeAutoCorrect: true' do
      let(:cop_config) { { 'SafeAutoCorrect' => true } }

      it "registers an offense and corrects when using `array.#{method} { |elem| elem ** 2 }.sum`" do
        expect_offense(<<~RUBY, method: method)
          array.%{method} { |elem| elem ** 2 }.sum
                ^{method}^^^^^^^^^^^^^^^^^^^^^^^^^ Use `sum { ... }` instead of `%{method} { ... }.sum`.
        RUBY

        expect_correction(<<~RUBY)
          array.sum { |elem| elem ** 2 }
        RUBY
      end

      it "registers an offense and corrects when using `array.#{method}(&:count).sum`" do
        expect_offense(<<~RUBY, method: method)
          array.%{method}(&:count).sum
                ^{method}^^^^^^^^^^^^^ Use `sum { ... }` instead of `%{method} { ... }.sum`.
        RUBY

        expect_correction(<<~RUBY)
          array.sum(&:count)
        RUBY
      end

      it "registers an offense and corrects when using `#{method}(&:count).sum`" do
        expect_offense(<<~RUBY, method: method)
          %{method}(&:count).sum
          ^{method}^^^^^^^^^^^^^ Use `sum { ... }` instead of `%{method} { ... }.sum`.
        RUBY

        expect_correction(<<~RUBY)
          sum(&:count)
        RUBY
      end

      it "registers an offense and corrects when using `array.#{method}(&:count).sum(10)`" do
        expect_offense(<<~RUBY, method: method)
          array.%{method}(&:count).sum(10)
                ^{method}^^^^^^^^^^^^^^^^^ Use `sum(10) { ... }` instead of `%{method} { ... }.sum(10)`.
        RUBY

        expect_correction(<<~RUBY)
          array.sum(10, &:count)
        RUBY
      end

      it "registers an offense and corrects when using `array.#{method} { elem ** 2 }.sum(10)`" do
        expect_offense(<<~RUBY, method: method)
          array.%{method} { |elem| elem ** 2 }.sum(10)
                ^{method}^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `sum(10) { ... }` instead of `%{method} { ... }.sum(10)`.
        RUBY

        expect_correction(<<~RUBY)
          array.sum(10) { |elem| elem ** 2 }
        RUBY
      end

      it "does not register an offense when using `array.#{method}(&:count).sum { |elem| elem ** 2 }`" do
        expect_no_offenses(<<~RUBY)
          array.#{method}(&:count).sum { |elem| elem ** 2 }
        RUBY
      end

      it "does not register an offense when using `array.#{method}(&:count).sum(&:count)`" do
        expect_no_offenses(<<~RUBY)
          array.#{method}(&:count).sum(&:count)
        RUBY
      end
    end
  end
end
