# URCL Ruby 1.8 compatibility prelude for Ruby 3.1.
# Conservative, idempotent shims only. It deliberately does not rewrite game scripts.
# Some Ruby 1.8 parser syntax cannot be repaired from a Ruby 3.1 prelude.

module URCL
  module Ruby18Compat
    VERSION = '1.0.0' unless const_defined?(:VERSION)

    def self.install
      # Ruby 1.8 exposed Fixnum/Bignum; Ruby 3 aliases both to Integer, but
      # define guarded aliases for runtimes/builds where constants are absent.
      Object.const_set(:Fixnum, Integer) unless Object.const_defined?(:Fixnum)
      Object.const_set(:Bignum, Integer) unless Object.const_defined?(:Bignum)

      # Legacy taint APIs became inert in modern Ruby. Preserve callability.
      [Object, String, Array, Hash].each do |klass|
        klass.class_eval do
          define_method(:taint) { self } unless method_defined?(:taint)
          define_method(:untaint) { self } unless method_defined?(:untaint)
          define_method(:tainted?) { false } unless method_defined?(:tainted?)
          define_method(:untrusted?) { false } unless method_defined?(:untrusted?)
          define_method(:trust) { self } unless method_defined?(:trust)
          define_method(:untrust) { self } unless method_defined?(:untrust)
        end
      end

      # Ruby 1.8's String#to_a returned lines; preserve that historical behavior
      # only when a script explicitly invokes it on String.
      unless String.method_defined?(:urcl_legacy_to_a)
        String.class_eval do
          alias_method :urcl_legacy_to_a, :to_a if method_defined?(:to_a)
          define_method(:to_a) { split("\n", -1) }
        end
      end
      true
    end
  end
end

URCL::Ruby18Compat.install
