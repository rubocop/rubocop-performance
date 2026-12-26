# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Performance::StringInclude, :config do
  shared_examples 'different match methods' do |method|
    let(:receiver_dot) { method.include?('=~') ? '&.' : '.' }

    it "registers an offense and corrects str#{method} /abc/" do
      expect_offense(<<~RUBY, method: method)
        str#{method} /abc/
        ^^^^{method}^^^^^^ Use `String#include?` instead of a regex match with literal-only pattern.
      RUBY

      expect_correction(<<~RUBY)
        str#{receiver_dot}include?('abc')
      RUBY
    end

    it "registers an offense and corrects /abc/#{method} str" do
      expect_offense(<<~RUBY, method: method)
        /abc/#{method} 'str'
        ^^^^^^{method}^^^^^^ Use `String#include?` instead of a regex match with literal-only pattern.
      RUBY

      expect_correction(<<~RUBY)
        'str'.include?('abc')
      RUBY
    end

    # escapes like "\n"
    # note that "\b" is a literal backspace char in a double-quoted string...
    # but in a regex, it's an anchor on a word boundary
    %w[a e f r t v].each do |str|
      it "registers an offense and corrects str#{method} /\\#{str}/" do
        expect_offense(<<~RUBY, method: method, str: str)
          str#{method} /\\#{str}/
          ^^^^{method}^^^^{str}^ Use `String#include?` instead of a regex match with literal-only pattern.
        RUBY

        expect_correction(<<~RUBY)
          str#{receiver_dot}include?("\\#{str}")
        RUBY
      end

      it "registers an offense and corrects /\\#{str}#{method} str/" do
        expect_offense(<<~RUBY, method: method, str: str)
          /\\#{str}/#{method} 'str'
          ^^^{str}^^{method}^^^^^^ Use `String#include?` instead of a regex match with literal-only pattern.
        RUBY

        expect_correction(<<~RUBY)
          'str'.include?("\\#{str}")
        RUBY
      end
    end

    # regexp metacharacters
    %w[. * ? $ ^ |].each do |str|
      it "registers an offense and corrects str#{method} /\\#{str}/" do
        expect_offense(<<~RUBY, method: method, str: str)
          str#{method} /\\#{str}/
          ^^^^{method}^^^^{str}^ Use `String#include?` instead of a regex match with literal-only pattern.
        RUBY

        expect_correction(<<~RUBY)
          str#{receiver_dot}include?('#{str}')
        RUBY
      end

      it "registers an offense and corrects /\\#{str}/#{method} str" do
        expect_offense(<<~RUBY, method: method, str: str)
          /\\#{str}/#{method} 'str'
          ^^^{str}^^{method}^^^^^^ Use `String#include?` instead of a regex match with literal-only pattern.
        RUBY

        expect_correction(<<~RUBY)
          'str'.include?('#{str}')
        RUBY
      end

      it "doesn't register an error for str#{method} /prefix#{str}/" do
        expect_no_offenses("str#{method} /prefix#{str}/")
      end

      it "doesn't register an error for /prefix#{str}/#{method} str" do
        expect_no_offenses("/prefix#{str}/#{method} str")
      end
    end

    # character classes, anchors
    %w[w W s S d D A Z z G b B h H R X S].each do |str|
      it "doesn't register an error for str#{method} /\\#{str}/" do
        expect_no_offenses("str#{method} /\\#{str}/")
      end

      it "doesn't register an error for /\\#{str}/#{method} str" do
        expect_no_offenses("/\\#{str}/#{method} str")
      end
    end

    # characters with no special meaning whatsoever
    %w[i j l m o q y].each do |str|
      it "registers an offense and corrects str#{method} /\\#{str}/" do
        expect_offense(<<~RUBY, method: method, str: str)
          str#{method} /\\#{str}/
          ^^^^{method}^^^^{str}^ Use `String#include?` instead of a regex match with literal-only pattern.
        RUBY

        expect_correction(<<~RUBY)
          str#{receiver_dot}include?('#{str}')
        RUBY
      end

      it "registers an offense and corrects /\\#{str}#{method} str/" do
        expect_offense(<<~RUBY, method: method, str: str)
          /\\#{str}/#{method} 'str'
          ^^^{str}^{method}^^^^^^^ Use `String#include?` instead of a regex match with literal-only pattern.
        RUBY

        expect_correction(<<~RUBY)
          'str'.include?('#{str}')
        RUBY
      end
    end

    it "registers an offense and corrects str#{method} /\\\\/" do
      expect_offense(<<~RUBY, method: method)
        str#{method} /\\\\/
        ^^^^{method}^^^^^ Use `String#include?` instead of a regex match with literal-only pattern.
      RUBY

      expect_correction(<<~RUBY)
        str#{receiver_dot}include?('\\\\')
      RUBY
    end

    it "registers an offense and corrects /\\\\/#{method} str" do
      expect_offense(<<~RUBY, method: method)
        /\\\\/#{method} 'str'
        ^^^^^{method}^^^^^^ Use `String#include?` instead of a regex match with literal-only pattern.
      RUBY

      expect_correction(<<~RUBY)
        'str'.include?('\\\\')
      RUBY
    end
  end

  it_behaves_like('different match methods', '.match?')
  it_behaves_like('different match methods', ' =~')
  it_behaves_like('different match methods', '.match')

  it 'registers an offense and corrects /abc/ === str' do
    expect_offense(<<~RUBY)
      /abc/ === 'str'
      ^^^^^^^^^^^^^^^ Use `String#include?` instead of a regex match with literal-only pattern.
    RUBY

    expect_correction(<<~RUBY)
      'str'.include?('abc')
    RUBY
  end

  it 'does not register an offense for str === /abc/' do
    expect_no_offenses(<<~RUBY)
      str === /abc/
    RUBY
  end

  it 'does not register an offense when receiver of `===` is not a simple regexp' do
    expect_no_offenses(<<~RUBY)
      /abc[de]/ === str
    RUBY
  end

  it 'allows match without a receiver' do
    expect_no_offenses('expect(subject.spin).to match(/\A\n/)')
  end

  it 'registers an offense and corrects when argument of `match?` is not a string literal' do
    expect_offense(<<~RUBY)
      / /.match?(content)
      ^^^^^^^^^^^^^^^^^^^ Use `String#include?` instead of a regex match with literal-only pattern.
    RUBY
  end

  it 'registers an offense and corrects when using `!~`' do
    expect_offense(<<~RUBY)
      str !~ /abc/
      ^^^^^^^^^^^^ Use `!String#include?` instead of a regex match with literal-only pattern.
    RUBY

    expect_correction(<<~RUBY)
      !str&.include?('abc')
    RUBY
  end

  it 'registers an offense and corrects when variable receiver uses `=~` with a nilable method chain' do
    expect_offense(<<~RUBY)
      uri.host =~ /tiktok\\.com/
      ^^^^^^^^^^^^^^^^^^^^^^^^^ Use `String#include?` instead of a regex match with literal-only pattern.
    RUBY

    expect_correction(<<~RUBY)
      uri.host&.include?('tiktok.com')
    RUBY
  end

  it 'registers an offense and corrects when regexp match is called with a nilable variable' do
    expect_offense(<<~RUBY)
      /Featured/.match(name)
      ^^^^^^^^^^^^^^^^^^^^^^ Use `String#include?` instead of a regex match with literal-only pattern.
    RUBY

    expect_correction(<<~RUBY)
      name&.include?('Featured')
    RUBY
  end

  it 'registers an offense and corrects when using `match? with safe navigation operator' do
    expect_offense(<<~RUBY)
      str&.match?(/abc/)
      ^^^^^^^^^^^^^^^^^^ Use `String#include?` instead of a regex match with literal-only pattern.
    RUBY

    expect_correction(<<~RUBY)
      str&.include?('abc')
    RUBY
  end
end
