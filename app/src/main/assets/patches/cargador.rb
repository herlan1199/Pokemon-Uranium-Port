# Cargador de parches: ejecuta <juego>/Parches/*.rb antes de los scripts.
module Parche
  def self.log(texto)
    File.open("Parches/registro.txt", "a") { |f| f.puts(texto) }
  end

  # seccion: numero (el de "Section198") o nombre del script
  def self.reemplazar(seccion, buscar, por)
    $RGSS_SCRIPTS.each_with_index do |s, i|
      next unless seccion == i || seccion == s[1]
      if s[3].index(buscar)
        s[3] = s[3].sub(buscar) { por }
        log("OK: seccion #{i}")
        return true
      end
    end
    log("NO ENCONTRADO en #{seccion}: #{buscar}")
    false
  end
end

if File.directory?("Parches")
  File.open("Parches/registro.txt", "w") { |f| f.puts("Parches cargados:") }
  Dir["Parches/*.rb"].sort.each do |archivo|
    begin
      Parche.log(archivo)
      eval(File.read(archivo), TOPLEVEL_BINDING, archivo)
    rescue StandardError, ScriptError => e
      Parche.log("ERROR en #{archivo}: #{e.message}")
      print("Error en #{archivo}\n#{e.message}")
    end
  end
end
