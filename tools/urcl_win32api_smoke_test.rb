# Run with: ruby tools/urcl_win32api_smoke_test.rb
# Lightweight host-side tests; Android/SDL are represented by minimal stubs.
module Input
  def self.update; true; end
  def self.pressex?(key); key == 65; end
  def self.mouse_x; 12; end
  def self.mouse_y; 34; end
end
module Graphics
  def self.width; 640; end
  def self.height; 480; end
  def self.update; true; end
end
module Android
  def self.bridge(command, _arg)
    return "TestPlayer" if command == "user_name" || command == "text_input"
    return "12345" if command == "monotonic_ms"
    return "1" if command == "game_focused" || command == "win32_msgbox"
    ""
  end
end

def pbEnterText(_help, _min, _max, _initial = "", _mode = 0, _pokemon = nil)
  "original"
end
def pbSameThread(_window); false; end
class Win32API
  def self.pbFindRgssWindow; raise "Windows HWND should not be queried on Android"; end
end

require_relative "../app/src/main/assets/patches/win32api"
raise "GetSystemMetrics" unless Win32API.new("user32", "GetSystemMetrics", "i", "i").call(0) == 640
raise "GetAsyncKeyState" unless Win32API.new("user32", "GetAsyncKeyState", "i", "i").call(65) == -32768
src = "abc"; dst = "\0\0\0"
Win32API.new("kernel32", "RtlMoveMemory", "ppl", "").call(dst, src, 3)
raise "RtlMoveMemory" unless dst == "abc"
size = [100].pack("V"); buffer = "\0" * 100
raise "GetUserName result" unless Win32API.new("advapi32", "GetUserName", "pp", "i").call(buffer, size) == 1
raise "GetUserName data" unless buffer.gsub("\0", "") == "TestPlayer"
raise "GetLastError" unless Win32API.new("kernel32", "GetLastError", "", "l").call == 0
Graphics.update
raise "pbEnterText hook" unless pbEnterText("Name?", 1, 7, "", 1) == "TestPla"
raise "HWND shim" unless Win32API.pbFindRgssWindow == 0
raise "Android focus shim" unless pbSameThread(0)
raise "htonl" unless Win32API.new("ws2_32", "htonl", "l", "l").call(0x01020304) == 0x04030201
raise "inet_addr" unless Win32API.new("ws2_32", "inet_addr", "p", "l").call("127.0.0.1") == 0x0100007f
raise "unsupported DLL must fail" unless Win32API.new("audio.dll", "AudioContextInitialize", "", "l").call == 0
raise "GetLastError state" unless Win32API.new("kernel32", "GetLastError", "", "l").call == 120
raise "MCI failure code" unless Win32API.new("winmm", "mciSendString", "", "l").call == 274
raise "Winsock failure" unless Win32API.new("ws2_32", "connect", "ppl", "l").call(nil, nil, 0) == -1
raise "WSAGetLastError" unless Win32API.new("ws2_32", "WSAGetLastError", "", "l").call == 10093
puts "URCL Win32API smoke tests: OK"
