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

  def initialize(dll, func, *_args)
    @dll = dll.to_s.downcase
    @func = func.to_s
  end

  def call(*a)
    case @func
    when "GetPrivateProfileString", "GetPrivateProfileStringA", "GetPrivateProfileStringW"
      section, key, default, buf, size, file = a
      val = Win32API.ini_value(file.to_s, section.to_s, key.to_s) || default.to_s
      if buf.is_a?(String)
        n = [size.to_i - 1, 0].max
        # Ruby 1.8 no tiene byteslice: sus cadenas ya se indexan por bytes
        s = val.respond_to?(:byteslice) ? val.byteslice(0, n) : val[0, n]
        buf[0, s.bytesize] = s
        buf[s.bytesize] = "\0" if buf.bytesize > s.bytesize
        s.bytesize
      else
        val.bytesize
      end
    when "WritePrivateProfileString", "WritePrivateProfileStringA" then 1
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
    when "FindWindow", "FindWindowA", "FindWindowEx", "GetActiveWindow", "GetForegroundWindow", "GetDesktopWindow", "GetModuleHandle", "GetModuleHandleA" then 1
    when "IsWindow", "IsWindowVisible", "IsWindowEnabled" then 1
    when "SetWindowPos", "MoveWindow", "ShowWindow", "SetForegroundWindow", "SetActiveWindow", "SetCursorPos" then 1
    when "GetWindowText", "GetWindowTextA", "GetWindowTextW"
      buf = a[1]
      text = (System.window_title rescue "").to_s
      if buf.is_a?(String)
        n = [a[2].to_i - 1, 0].max
        part = text.respond_to?(:byteslice) ? text.byteslice(0, n) : text[0, n]
        buf[0, part.bytesize] = part
        part.bytesize
      else
        0
      end
    when "SetWindowText", "SetWindowTextA", "SetWindowTextW" then 1
    when "GetVersion" then 0x000A0000
    when "GetCurrentDirectory", "GetCurrentDirectoryA"
      buf = a[1]
      path = Dir.pwd.to_s
      if buf.is_a?(String)
        n = [a[0].to_i - 1, 0].max
        part = path.respond_to?(:byteslice) ? path.byteslice(0, n) : path[0, n]
        buf[0, part.bytesize] = part
        part.bytesize
      else
        path.bytesize
      end
    when "GetTempPath", "GetTempPathA"
      buf = a[1]
      path = (ENV["TMPDIR"] || "/data/local/tmp/").to_s
      path += "/" unless path.end_with?("/")
      if buf.is_a?(String)
        n = [a[0].to_i - 1, 0].max
        part = path.respond_to?(:byteslice) ? path.byteslice(0, n) : path[0, n]
        buf[0, part.bytesize] = part
        part.bytesize
      else
        path.bytesize
      end
    when "GetSystemDirectory", "GetSystemDirectoryA", "GetWindowsDirectory", "GetWindowsDirectoryA" then 0
    when "GetSystemMetrics"
      case a[0].to_i
      when 0 then Graphics.width
      when 1 then Graphics.height
      else 0
      end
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
