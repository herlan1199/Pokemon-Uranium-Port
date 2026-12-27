# encoding: utf-8
# mkxp-z Android compatibility patch: Win32API
# PC games call Windows DLL functions through Win32API. Those don't exist on
# Android, so this stub answers the common ones and returns 0 for the rest.
class Win32API
  # Se guardan los metodos del motor ANTES de que el juego los reemplace:
  # Uranium redefine Input.update e Input.pressex? en sus scripts.
  NATIVE_UPDATE = Input.method(:update) unless defined?(NATIVE_UPDATE)
  NATIVE_PRESSEX = Input.method(:pressex?) unless defined?(NATIVE_PRESSEX)
  INI_CACHE = {}

  def self.write_buffer(buf, value, size = nil)
    return 0 unless buf.is_a?(String)
    s = value.to_s
    n = size && size.to_i > 0 ? size.to_i : s.bytesize
    n = [n, s.bytesize].min
    s = s.respond_to?(:byteslice) ? s.byteslice(0, n) : s[0, n]
    buf[0, [buf.bytesize, n].max] = s
    buf[s.bytesize] = "\0" if buf.bytesize > s.bytesize
    s.bytesize
  end

  def self.find_int_arg(args)
    args.each do |arg|
      return arg.to_i if arg.is_a?(Integer) || arg.to_s =~ /\A-?\d+\z/
    end
    nil
  end

  def initialize(dll, func, *_args)
    @dll = dll.to_s.downcase
    @func = func.to_s
  end

  def call(*a)
    fname = @func.to_s.gsub(/([AW])\z/, "")
    case fname
    when "GetPrivateProfileString", "GetPrivateProfileStringA", "GetPrivateProfileStringW"
      section, key, default, buf, size, file = a
      val = Win32API.ini_value(file.to_s, section.to_s, key.to_s) || default.to_s
      if buf.is_a?(String)
        n = [size.to_i - 1, 0].max
        s = val.respond_to?(:byteslice) ? val.byteslice(0, n) : val[0, n]
        buf[0, [buf.bytesize, s.bytesize].max] = s
        buf[s.bytesize] = "\0" if buf.bytesize > s.bytesize
        s.bytesize
      else
        val.bytesize
      end
    when "WritePrivateProfileString", "WritePrivateProfileStringA" then 1
    when "GetPrivateProfileInt"
      section, key, default, file = a
      val = Win32API.ini_value(file.to_s, section.to_s, key.to_s)
      val ? val.to_i : default.to_i
    when "GetPrivateProfileSection", "GetPrivateProfileSectionNames"
      buf = a.find { |arg| arg.is_a?(String) }
      Win32API.write_buffer(buf, "") if buf
      0
    when "RegOpenKey", "RegOpenKeyEx", "RegCreateKey", "RegCreateKeyEx",
         "RegCloseKey", "RegQueryValue", "RegQueryValueEx", "RegSetValue",
         "RegSetValueEx", "RegDeleteKey", "RegDeleteValue", "RegEnumKey",
         "RegEnumKeyEx", "RegEnumValue"
      # ERROR_SUCCESS: the Android translation does not expose the Windows
      # registry, and all reads are satisfied by the caller-provided defaults.
      val = nil
      if fname.start_with?("RegQuery")
        strings = a.select { |arg| arg.is_a?(String) }
        buf = strings[-1] if strings.length > 1
        Win32API.write_buffer(buf, "") if buf
        size_arg = a.reverse.find { |arg| arg.is_a?(Integer) }
        # Some games pass a buffer length pointer rather than a numeric size.
        # They can still probe the value; return 1 byte for a safe dummy size.
        return size_arg && !size_arg.zero? ? 1 : 0
      end
      0
    when "GetAsyncKeyState", "GetKeyState"
      # -127 = 0xFF81: activa los bits 0x80 y 0x8000 que comprueban los juegos
      Win32API.key_down?(a[0].to_i) ? -127 : 0
    when "GetKeyboardState"
      buf = a[0]
      if buf.is_a?(String)
        states = (0..255).map { |vk| Win32API.key_down?(vk) ? 0x80 : 0 }
        buf[0, 256] = states.pack("C*")
      end
      1
    when "FindWindow", "FindWindowA", "FindWindowEx", "GetActiveWindow", "GetForegroundWindow", "GetDesktopWindow" then 1
    when "GetSystemMetrics"
      case a[0].to_i
      when 0 then Graphics.width
      when 1 then Graphics.height
      else 0
      end
    when "GetScreenWidth", "GetWidth"
      Graphics.width
    when "GetScreenHeight", "GetHeight"
      Graphics.height
    when "GetScreenResolution", "GetResolution"
      buf = a.find { |arg| arg.is_a?(String) }
      if buf
        buf[0, 8] = [Graphics.width, Graphics.height].pack("ll")
      elsif a.length >= 2
        # Pointer-style resolutions are commonly passed as separate variables
        # by games using numeric handles; mkxp-z remains authoritative.
      end
      1
    when "SetResolution", "SetScreenResolution", "SetWindowResolution",
         "ChangeResolution", "SetVideoResolution", "SetVideoMode",
         "SetDisplayMode", "SetSize"
      ints = a.select { |arg| arg.is_a?(Integer) || arg.to_s =~ /\A-?\d+\z/ }
                   .map { |arg| arg.to_i }
      if ints.length >= 2
        w, h = ints[-2], ints[-1]
        if w > 0 && h > 0
          Graphics.resize_screen(w, h) rescue nil
          1
        else
          0
        end
      else
        0
      end
    when "SetWindowPos", "MoveWindow"
      ints = a.select { |arg| arg.is_a?(Integer) || arg.to_s =~ /\A-?\d+\z/ }
                   .map { |arg| arg.to_i }
      if ints.length >= 5
        w, h = ints[-2], ints[-1]
        if w > 0 && h > 0
          Graphics.resize_screen(w, h) rescue nil
        end
      end
      1
    when "GetCursorPos", "ScreenToClient"
      buf = a.find { |x| x.is_a?(String) }
      if buf && buf.bytesize >= 8
        mx = (Input.mouse_x rescue 0).to_i
        my = (Input.mouse_y rescue 0).to_i
        buf[0, 8] = [mx, my].pack("ll")
      end
      1
    when "ShowCursor" then 0
    when "MessageBox", "MessageBoxA", "MessageBoxW"
      print(a[1].to_s) rescue nil
      1
    when "GetTickCount", "timeGetTime" then (Time.now.to_f * 1000).to_i & 0x7fffffff
    when "Sleep" then sleep(a[0].to_i / 1000.0) rescue 0; 0
    when "GetUserName", "GetUserNameA"
      buf = a[0]
      name = (System.user_name rescue "Player").to_s
      buf[0, name.bytesize] = name if buf.is_a?(String) && buf.bytesize > name.bytesize
      1
    else
      if (@dll =~ /resolution|display|rgsslinker/i ||
          fname =~ /resolution|screensize|screen_size/i)
        ints = a.select { |arg| arg.is_a?(Integer) || arg.to_s =~ /\A-?\d+\z/ }
                     .map { |arg| arg.to_i }
        if ints.length >= 2
          w, h = ints[-2], ints[-1]
          if w > 0 && h > 0
            Graphics.resize_screen(w, h) rescue nil
            return 1
          end
        end
      end
      0
    end
  end
  alias Call call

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

# El Input.update del motor es quien lee las teclas; el juego ya no lo llama,
# asi que se ejecuta una vez por cada fotograma.
module Graphics
  class << self
    unless method_defined?(:android_input_update)
      alias_method :android_input_update, :update
      def update(*args)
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
