# encoding: utf-8
# URCL Pokémon Uranium Win32 compatibility layer.
# Unsupported Windows APIs fail explicitly and are recorded; no fake handles.
class Win32API
  # Se guardan los metodos del motor ANTES de que el juego los reemplace:
  # Uranium redefine Input.update e Input.pressex? en sus scripts.
  NATIVE_UPDATE = Input.method(:update) unless defined?(NATIVE_UPDATE)
  NATIVE_PRESSEX = Input.method(:pressex?) unless defined?(NATIVE_PRESSEX)
  INI_CACHE = {}
  TRACE_FILE = "urcl_win32api_trace.log"
  TRACE_SEEN = {}
  ERROR_SUCCESS = 0
  ERROR_INVALID_PARAMETER = 87
  ERROR_INSUFFICIENT_BUFFER = 122
  WSAENOTINITIALISED = 10093
  ERROR_CALL_NOT_IMPLEMENTED = 120
  ERROR_MOD_NOT_FOUND = 126
  @@last_error = ERROR_SUCCESS
  @@start_tick = Time.now.to_f
  # Logical HWND owned by URCL. This is NOT a native Windows handle; it is
  # an opaque token mapped to the active SDL/Android game surface.
  ANDROID_GAME_HWND = 0x5552434C
  ANDROID_GAME_THREAD_ID = 1

  # Ruby 1.8 compatibility: String#bytesize is not available on every build.
  def self.byte_size(value)
    value.respond_to?(:bytesize) ? value.bytesize : value.size
  end

  # Runtime inventory: records only DLL/function/signature metadata, never user data.
  def self.trace(kind, dll, func, imports = nil, exports = nil, argc = nil)
    key = [kind, dll.to_s.downcase, func.to_s, imports.to_s, exports.to_s, argc.to_s].join("|")
    return if TRACE_SEEN[key]
    TRACE_SEEN[key] = true
    line = [Time.now.to_i, kind, dll.to_s, func.to_s,
            imports.to_s, exports.to_s, argc.to_s].join("\t") + "\n"
    File.open(TRACE_FILE, "a") { |f| f.write(line) }
  rescue StandardError => e
    warn("[URCL] trace write failed: #{e}") rescue nil
  end

  def initialize(dll, func, imports = nil, exports = nil)
    @dll = dll.to_s.downcase.gsub(/\.dll\z/, "")
    @func = func.to_s
    @imports = imports
    @exports = exports
    Win32API.trace("IMPORT", @dll, @func, imports, exports)
  end

  def call(*a)
    Win32API.trace("CALL", @dll, @func, @imports, @exports, a.length)
    @@last_error = ERROR_SUCCESS unless @func == "GetLastError" || @func == "WSAGetLastError"
    case @func
    when "GetPrivateProfileString", "GetPrivateProfileStringA", "GetPrivateProfileStringW"
      section, key, default, buf, size, file = a
      val = Win32API.ini_value(file.to_s, section.to_s, key.to_s) || default.to_s
      if buf.is_a?(String)
        n = [size.to_i - 1, 0].max
        # Ruby 1.8 no tiene byteslice: sus cadenas ya se indexan por bytes
        s = val.respond_to?(:byteslice) ? val.byteslice(0, n) : val[0, n]
        nbytes = Win32API.byte_size(s)
        if size.to_i > 0
          copy = [nbytes, [size.to_i - 1, 0].max].min
          buf[0, copy] = s[0, copy]
          buf[copy, 1] = "\0" if buf.respond_to?(:[]=) && size.to_i > copy
          copy
        else
          nbytes
        end
      else
        Win32API.byte_size(val)
      end
    when "WritePrivateProfileString", "WritePrivateProfileStringA", "WritePrivateProfileStringW"
      section, key, value, file = a
      Win32API.write_ini_value(file.to_s, section.to_s, key.to_s, value) ? 1 : 0
    when "GetAsyncKeyState", "GetKeyState"
      # -127 = 0xFF81: activa los bits 0x80 y 0x8000 que comprueban los juegos
      Win32API.key_down?(a[0].to_i) ? -32768 : 0
    when "GetKeyboardState"
      buf = a[0]
      if buf.is_a?(String) && Win32API.byte_size(buf) >= 256
        states = (0..255).map { |vk| Win32API.key_down?(vk) ? 0x80 : 0 }
        buf[0, 256] = states.pack("C*")
        1
      else
        @@last_error = ERROR_INVALID_PARAMETER
        0
      end
    when "GetCurrentThreadId"
      # Stable logical thread token used only by Uranium's own window-thread comparison.
      ANDROID_GAME_THREAD_ID
    when "FindWindowEx"
      # Uranium searches specifically for the desktop class "RGSS Player".
      # Return URCL's opaque SDL-surface token, never a native Windows HWND.
      class_name = a[2].to_s
      title = a[3].to_s
      if class_name == "RGSS Player" || title == "RGSS Player"
        ANDROID_GAME_HWND
      else
        0
      end
    when "FindWindow", "FindWindowA"
      class_name = a[0].to_s
      title = a[1].to_s
      (class_name == "RGSS Player" || title == "RGSS Player") ? ANDROID_GAME_HWND : 0
    when "GetWindowThreadProcessId"
      # This API is used by Uranium only to compare against GetCurrentThreadId.
      pid_buffer = a[1]
      pid_buffer[0, 4] = [ANDROID_GAME_THREAD_ID].pack("l") if pid_buffer.is_a?(String) && Win32API.byte_size(pid_buffer) >= 4
      ANDROID_GAME_THREAD_ID
    when "GetActiveWindow", "GetForegroundWindow"
      ANDROID_GAME_HWND
    when "GetDesktopWindow"
      ANDROID_GAME_HWND
    when "SetWindowPos"
      # Android owns the actual surface geometry. Fullscreen/viewport sizing is
      # applied by the Activity and mkxp-z config; this validates the logical HWND.
      if a[0].to_i == ANDROID_GAME_HWND
        Win32API.trace("ANDROID_EMULATED", @dll, @func, @imports, @exports, a.length)
        1
      else
        @@last_error = ERROR_INVALID_PARAMETER
        0
      end
    when "SetWindowLong", "SetWindowLongA"
      if a[0].to_i == ANDROID_GAME_HWND
        Win32API.trace("ANDROID_EMULATED", @dll, @func, @imports, @exports, a.length)
        0 # previous window style; Android fullscreen is controlled by Activity.
      else
        @@last_error = ERROR_INVALID_PARAMETER
        0
      end
    when "ShowWindow"
      if a[0].to_i == ANDROID_GAME_HWND
        Win32API.trace("ANDROID_EMULATED", @dll, @func, @imports, @exports, a.length)
        1 # Activity is already visible while the game loop is running.
      else
        @@last_error = ERROR_INVALID_PARAMETER
        0
      end
    when "SetWindowText", "SetWindowTextA", "SetWindowTextW"
      if a[0].to_i == ANDROID_GAME_HWND
        Win32API.trace("ANDROID_EMULATED", @dll, @func, @imports, @exports, a.length)
        1 # The title bar is hidden in the immersive Android game surface.
      else
        @@last_error = ERROR_INVALID_PARAMETER
        0
      end
    when "GetSystemMetrics"
      case a[0].to_i
      when 0 then Graphics.width
      when 1 then Graphics.height
      else
        @@last_error = ERROR_CALL_NOT_IMPLEMENTED
        0
      end
    when "GetCursorPos", "ScreenToClient"
      buf = a.find { |x| x.is_a?(String) }
      if buf && Win32API.byte_size(buf) >= 8
        mx = (Input.mouse_x rescue 0).to_i
        my = (Input.mouse_y rescue 0).to_i
        buf[0, 8] = [mx, my].pack("ll")
        1
      else
        @@last_error = ERROR_INVALID_PARAMETER
        0
      end
    when "ShowCursor"
      # Cursor visibility is controlled by Android/SDL, not a Win32 display counter.
      -1
    when "MessageBox", "MessageBoxA", "MessageBoxW"
      # Show a real Android dialog and wait for the user's response.
      text = a[1].to_s
      caption = a[2].to_s
      flags = a[3].to_i
      type = ((flags & 0x0F) == 4 || (flags & 0x0F) == 5) ? 1 : ((flags & 0x30) == 0x10 ? 3 : ((flags & 0x30) == 0x20 ? 2 : 0))
      Android.bridge("win32_msgbox", type.to_s + "\n" + caption + "\n" + text).to_i
    when "GetTickCount", "GetTickCount64", "timeGetTime"
      (((Time.now.to_f - @@start_tick) * 1000).to_i & 0x7fffffff)
    when "Sleep"
      sleep([a[0].to_i, 0].max / 1000.0) rescue nil
      0
    when "RtlMoveMemory", "MoveMemory", "CopyMemory"
      dest, src, length = a
      if dest.is_a?(String) && src.is_a?(String) && length.to_i >= 0
        count = [length.to_i, Win32API.byte_size(src)].min
        dest[0, count] = src[0, count]
        0
      else
        @@last_error = ERROR_INVALID_PARAMETER
        0
      end
    when "GetWindowRect", "GetClientRect"
      rect = a[1]
      if rect.is_a?(String) && Win32API.byte_size(rect) >= 16
        rect[0, 16] = [0, 0, Graphics.width, Graphics.height].pack("llll")
        1
      else
        @@last_error = ERROR_INVALID_PARAMETER
        0
      end
    when "GetLastError", "WSAGetLastError"
      @@last_error
    when "htonl"
      v = a[0].to_i & 0xffffffff
      (((v & 0x000000ff) << 24) | ((v & 0x0000ff00) << 8) | ((v & 0x00ff0000) >> 8) | ((v & 0xff000000) >> 24))
    when "htons"
      v = a[0].to_i & 0xffff
      (((v & 0x00ff) << 8) | ((v & 0xff00) >> 8))
    when "inet_addr"
      parts = a[0].to_s.split(".")
      if parts.length == 4 && parts.all? { |part| part =~ /^\d+$/ && part.to_i >= 0 && part.to_i <= 255 }
        nums = parts.map { |part| part.to_i }
        (nums[0] | (nums[1] << 8) | (nums[2] << 16) | (nums[3] << 24))
      else
        0xffffffff
      end
    when "inet_ntoa"
      v = a[0].to_i & 0xffffffff
      [v & 255, (v >> 8) & 255, (v >> 16) & 255, (v >> 24) & 255].join(".")
    when "GetUserName", "GetUserNameA"
      buf = a[0]
      size_ptr = a[1]
      name = (Android.bridge("user_name", "").to_s rescue "")
      if name.empty?
        @@last_error = ERROR_CALL_NOT_IMPLEMENTED
        return 0
      end
      if buf.is_a?(String) && size_ptr.is_a?(String) && Win32API.byte_size(size_ptr) >= 4
        capacity = size_ptr.unpack("V")[0].to_i
        value = name + "\0"
        if capacity <= 0 || capacity > Win32API.byte_size(buf)
          @@last_error = ERROR_INVALID_PARAMETER
          0
        elsif capacity < Win32API.byte_size(value)
          size_ptr[0, 4] = [Win32API.byte_size(value)].pack("V")
          @@last_error = ERROR_INSUFFICIENT_BUFFER
          0
        else
          copy = Win32API.byte_size(value)
          buf[0, copy] = value
          size_ptr[0, 4] = [copy].pack("V")
          1
        end
      else
        @@last_error = ERROR_INVALID_PARAMETER
        0
      end
    when "LoadLibrary", "LoadLibraryA"
      @@last_error = ERROR_MOD_NOT_FOUND
      0
    when "FreeLibrary"
      @@last_error = ERROR_INVALID_PARAMETER
      0
    else
      # Never fabricate a successful DLL/module handle or Windows API result.
      @@last_error = ERROR_CALL_NOT_IMPLEMENTED
      failure = 0
      # API-specific failure codes: avoid returning MCI success (0) for an
      # unsupported recorder/movie operation or a successful registry handle.
      if @dll == "winmm" && @func =~ /^mci/
        failure = 274 # MCIERR_UNSUPPORTED_FUNCTION
      elsif @dll == "winmm" && @func =~ /^waveOut/
        failure = 8   # MMSYSERR_NOTSUPPORTED
      elsif @dll == "advapi32" && @func == "RegCloseKey"
        failure = 6   # ERROR_INVALID_HANDLE
      elsif @dll == "advapi32" && @func =~ /^Reg/
        failure = 2   # ERROR_FILE_NOT_FOUND; no Windows registry on Android
      elsif @dll == "ws2_32" || @dll == "wsock32"
        @@last_error = WSAENOTINITIALISED
        failure = -1  # SOCKET_ERROR for socket operations
      elsif @dll == "msvcrt"
        failure = -1  # invalid CRT descriptor on this runtime
      elsif @func == "GetUserGeoID"
        failure = -1
      elsif @dll == "shell32" || @dll == "ole32"
        failure = 0x80004001 # E_NOTIMPL
      end
      Win32API.trace("UNSUPPORTED", @dll, @func, @imports, @exports, a.length)
      warn("[URCL] Unsupported Win32API: #{@dll}!#{@func}; failure=#{failure}, GetLastError=#{@@last_error}") rescue nil
      failure
    end
  end
  alias Call call

  def self.write_ini_value(file, section, key, value)
    path = file.empty? ? "Game.ini" : file.sub(/^\.[\\\/]*/, "")
    lines = File.exist?(path) ? File.readlines(path) : []
    sec = section.downcase
    target = key.downcase
    current = nil
    found = false
    output = []
    lines.each do |line|
      if line =~ /^\s*\[(.+)\]\s*$/
        current = $1.downcase
      end
      if current == sec && line =~ /^\s*#{Regexp.escape(key)}\s*=/i
        if value.nil? || value == false
          next
        else
          output << key.to_s + "=" + value.to_s + "\n"
          found = true
          next
        end
      end
      output << line
    end
    unless found || value.nil? || value == false
      if !output.any? { |line| line =~ /^\s*\[#{Regexp.escape(section)}\]\s*$/i }
        output << "\n[#{section}]\n"
      end
      output << key.to_s + "=" + value.to_s + "\n"
    end
    File.open(path, "w") { |f| f.write(output.join) }
    INI_CACHE.delete(path)
    true
  rescue StandardError => e
    warn("[URCL] WritePrivateProfileString failed: #{e}") rescue nil
    false
  end

  # Shift, Ctrl y Alt genericos: se consultan como izquierda o derecha
  SIDED_KEYS = { 0x10 => [0xA0, 0xA1], 0x11 => [0xA2, 0xA3], 0x12 => [0xA4, 0xA5] }

  def self.key_down?(vk)
    (SIDED_KEYS[vk] || [vk]).any? { |k| NATIVE_PRESSEX.call(k) }
  rescue StandardError
    false
  end

  def self.ini_value(file, section, key)
    path = file.empty? ? "Game.ini" : file.sub(/^\.[\\\/]/, "")
    INI_CACHE[path] ||= begin
      h = {}
      cur = nil
      text = File.read(path)
      text.force_encoding("UTF-8") if text.respond_to?(:force_encoding)
      text.each_line do |l|
        l = l.strip
        if l =~ /^\[(.+)\]$/ then cur = $1.downcase
        elsif cur && l.include?("=")
          k, v = l.split("=", 2)
          (h[cur] ||= {})[k.strip.downcase] = v.strip
        end
      end
      h
    rescue StandardError
      {}
    end
    (INI_CACHE[path][section.downcase] || {})[key.downcase]
  end
end

# Pokémon Uranium defines pbEnterText(helptext,minlength,maxlength,initialText,mode,pokemon).
# Hook this exact method after the game scripts have loaded; preserve its contract.
module URCLNameEntry
  def self.install
    return if @installed || !defined?(Android)
    names = Object.private_instance_methods.map { |m| m.to_s }
    names += Object.public_instance_methods.map { |m| m.to_s }
    return unless names.include?("pbEnterText")
    Object.class_eval do
      alias_method :urcl_original_pbEnterText, :pbEnterText
      # Ruby 1.8 does not accept default values in a define_method block's
      # parameter list. Use *args and apply the game's defaults explicitly.
      define_method(:pbEnterText) do |*args|
        helptext   = args.length > 0 ? args[0] : ""
        minlength  = args.length > 1 ? args[1] : 0
        maxlength  = args.length > 2 ? args[2] : 0
        initialText = args.length > 3 && !args[3].nil? ? args[3] : ""
        mode       = args.length > 4 && !args[4].nil? ? args[4] : 0
        pokemon    = args.length > 5 ? args[5] : nil

        payload = [helptext.to_s, initialText.to_s, minlength.to_i,
                   maxlength.to_i, mode.to_i].join("\n")
        begin
          value = Android.bridge("text_input", payload).to_s
        rescue StandardError
          # If the Android bridge is unavailable, preserve the original
          # Pokémon Uranium name-entry implementation instead of fabricating input.
          value = urcl_original_pbEnterText(*args)
        end
        max = maxlength.to_i
        value = value[0, max] if max > 0
        value = initialText.to_s if value.length < minlength.to_i
        value
      end
      private :pbEnterText
    end
    @installed = true
    Win32API.trace("NAME_ENTRY_HOOK", "PokemonUranium", "pbEnterText")
  rescue StandardError => e
    warn("[URCL] pbEnterText hook unavailable: #{e}") rescue nil
  end
end

# El Input.update del motor es quien lee las teclas; el juego ya no lo llama,
# asi que se ejecuta una vez por cada fotograma.
module Graphics
  class << self
    unless method_defined?(:android_input_update)
      alias_method :android_input_update, :update
      def update(*args)
        URCLNameEntry.install if defined?(URCLNameEntry)
        URCLWindowShim.install if defined?(URCLWindowShim)
        Win32API::NATIVE_UPDATE.call
        android_input_update(*args)
      end
    end
  end
end

# Uranium (pbSafeLoad) borra los archivos sueltos de Data/ cuando existe
# Uranium.rgssad. En Android son los datos extraidos (incluido Constants.rxdata,
# que define PBItems), asi que no se permite borrarlos.
class << File
  unless method_defined?(:android_delete)
    alias_method :android_delete, :delete
    def delete(*paths)
      rest = paths.reject { |p| p.to_s =~ /\A(\.[\/\\])?Data[\/\\]/i }
      rest.empty? ? 0 : android_delete(*rest)
    end
  end
end


# Uranium's Windows window-resizer expects an HWND. Android has no HWND, so
# prevent its helper methods from raising or pretending to resize a Win32 window.
module URCLWindowShim
  def self.install
    return if @installed || !Win32API.respond_to?(:pbFindRgssWindow)
    class << Win32API
      def pbFindRgssWindow; Win32API::ANDROID_GAME_HWND; end
      def client_size; [Graphics.width, Graphics.height]; end
      def GetWindowRect; Rect.new(0, 0, Graphics.width, Graphics.height); end
      def focusWindow; 1; end
      def SetWindowPos(w, h); 1; end
      def fillScreen; [Graphics.width, Graphics.height]; end
      def restoreScreen; [Graphics.width, Graphics.height]; end
    end
    @installed = true
    # The game uses pbSameThread only as a foreground-window guard for input.
    # Android focus is the correct equivalent while the game Activity is active.
    names = Object.private_instance_methods.map { |m| m.to_s }
    if names.include?("pbSameThread") || Object.public_instance_methods.map { |m| m.to_s }.include?("pbSameThread")
      Object.class_eval do
        alias_method :urcl_original_pbSameThread, :pbSameThread
        define_method(:pbSameThread) do |wnd|
          Android.bridge("game_focused", "").to_s == "1"
        end
        private :pbSameThread
      end
    end
    Win32API.trace("ANDROID_WINDOW_SHIM", "user32", "HWND unavailable; use SDL viewport and Activity focus")
  rescue StandardError => e
    warn("[URCL] Window shim unavailable: #{e}") rescue nil
  end
end
