# a method # that walks an array in groups, pass a block to
# call the block on each sub array
class Array
  unless method_defined?(:in_groups_of)
    def in_groups_of(chunk_size, padded_with=nil, &block)
      arr = clone

      # how many to add
      padding = chunk_size - (arr.size % chunk_size)

      # pad at the end
      arr.concat([padded_with] * padding) unless padding == chunk_size

      # how many chunks we'll make
      count = arr.size / chunk_size

      # make that many arrays
      result = []
      count.times {|s| result << arr[s * chunk_size, chunk_size]}

      if block_given?
        result.each_with_index do |a, i|
          case block.arity
          when 1
            yield(a)
          when 2
            yield(a, (i == result.size - 1))
          else
            raise "Expected 1 or 2 arguments, got #{block.arity}"
          end
        end
      else
        result
      end
    end
  end
end

# Reject all SSLv2 ciphers and all SSLv2 or SSLv3 handshakes by default.
# In the openssl gems up to the 3.2 releases, set_params replaces the options
# of a context, and puppet's own SSLContext patch calls it with the defaults
# on every new context, so the options below go into DEFAULT_PARAMS as well.
# From 4.0 on, the gem freezes DEFAULT_PARAMS and set_params ORs the options.
require "openssl"
class OpenSSL::SSL::SSLContext # rubocop:disable Style/ClassAndModuleChildren
  MCOLLECTIVE_OPTIONS = OpenSSL::SSL::OP_NO_SSLv2 | OpenSSL::SSL::OP_NO_SSLv3 | OpenSSL::SSL::OP_DONT_INSERT_EMPTY_FRAGMENTS

  DEFAULT_PARAMS[:options] |= MCOLLECTIVE_OPTIONS unless DEFAULT_PARAMS.frozen?

  alias __mcollective_original_initialize initialize
  private :__mcollective_original_initialize

  def initialize(*args)
    __mcollective_original_initialize(*args)

    params = {:options => DEFAULT_PARAMS[:options] | MCOLLECTIVE_OPTIONS}
    params[:ciphers] = "#{DEFAULT_PARAMS[:ciphers]}:!SSLv2" if DEFAULT_PARAMS[:ciphers]

    set_params(params)
  end
end
