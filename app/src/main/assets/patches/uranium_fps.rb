# Pokémon Uranium port: publish the real mkxp-z frame rate to Android overlay.
# Uses Graphics.average_frame_rate from the native renderer, not a guessed counter.
if defined?(Android) && defined?(Graphics) && Graphics.respond_to?(:average_frame_rate)
  module Graphics
    class << self
      unless method_defined?(:urcl_fps_update)
        alias_method :urcl_fps_update, :update
        def update(*args)
          result = urcl_fps_update(*args)
          now = Time.now.to_f
          @urcl_fps_last ||= 0.0
          if now - @urcl_fps_last >= 0.75
            begin
              fps = Graphics.average_frame_rate.to_f.round
              Android.bridge("fps", fps.to_s)
            rescue Exception
            end
            @urcl_fps_last = now
          end
          result
        end
      end
    end
  end
end
