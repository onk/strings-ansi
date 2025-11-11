# frozen_string_literal: true

require_relative "ansi/version"

module Strings
  # Helper functions for handling ANSI escape sequences
  module ANSI
    # The control sequence indicator
    CSI = "\033"

    # The code for reseting styling
    RESET = "\e[0m"

    # The regex to match ANSI codes
    ANSI_MATCHER = %r{
      (?>
        \e(?:
          \]8;[^;]*;.*?(?:\e\\|\x07) # hyperlink (OSC 8)
          |
          \[[\x30-\x3F\[]*[\x20-\x23\x25-\x2F]*(?:(?!\[)[\x40-\x7E]) # CSI without $ intermediates
          |
          \[[\x30-\x3F\[]*\$ # CSI sequences that terminate with $
          |
          \[[\x30-\x3F\[]*[\x20-\x2F]*\$(?:(?!\[)[\x40-\x7E]) # CSI with $ intermediate (e.g. DEC private)
          |
          \#?\d # cursor save/restore and ESC# variants
          |
          [)(%+\-*/. ](?:[\dA-Za-z@=%])? # character set selection
          |
          O[p-xA-Z] # special keys
          |
          [a-zA-Z=><~\}|] # single-char sequences
        )
      )
    }x.freeze

    # Return a copy of string with ANSI characters removed
    #
    # @param [String] string
    #
    # @example
    #   Strings::ANSI.sanitize("\e[33mfoo\[e0m")
    #   # => "foo"
    #
    # @return [String]
    #
    # @api public
    def sanitize(string)
      string.gsub(ANSI_MATCHER, "")
    end
    module_function :sanitize

    # Check if string contains ANSI codes
    #
    # @param [String] string
    #   the string to check
    #
    # @example
    #   Strings::ANSI.ansi?("\e[33mfoo\[e0m")
    #   # => true
    #
    # @return [Boolean]
    #
    # @api public
    def ansi?(string)
      !!(string =~ ANSI_MATCHER)
    end
    module_function :ansi?

    # Check if string contains only ANSI codes
    #
    # @param [String] string
    #   the string to check
    #
    # @example
    #   Strings::ANSI.only_ansi?("\e[33mfoo\[e0m")
    #   # => false
    #
    #   Strings::ANSI.only_ansi?("\e[33m")
    #   # => false
    #
    # @return [Boolean]
    #
    # @api public
    def only_ansi?(string)
      !!(string =~ /\A(#{ANSI_MATCHER})+\z/)
    end
    module_function :only_ansi?
  end # ANSI
end # Strings
