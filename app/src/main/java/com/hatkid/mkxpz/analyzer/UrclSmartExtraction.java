package com.hatkid.mkxpz.analyzer;

import org.json.JSONArray;
import org.json.JSONObject;
import com.hatkid.mkxpz.fs.FileOps;

import java.io.BufferedInputStream;
import java.io.BufferedOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.RandomAccessFile;
import java.security.MessageDigest;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

/** One-time, validated RGSSAD extraction into the app-private game directory. */
public final class UrclSmartExtraction {
    private static final String MANIFEST = ".urcl-extraction.json";
    private static final int BUFFER = 64 * 1024;
    public interface Progress { void update(String name, long done, long total); boolean cancelled(); }
    private UrclSmartExtraction() {}

    public static boolean extractIfNeeded(File gameDir, Progress progress) throws IOException {
        File archive = findArchive(gameDir);
        if (archive == null) return false;
        String digest = sha256(archive);
        File manifestFile = new File(gameDir, MANIFEST);
        if (isCurrent(gameDir, manifestFile, digest)) {
            removeArchive(archive); // ya extraido: solo se usan los archivos sueltos
            return false;
        }

        RgssArchive index = RgssArchive.open(archive);
        if (index.version != 1) throw new IOException("URCL: versión RGSSAD " + index.version + " no compatible todavía");
        if (index.entries.isEmpty()) throw new IOException("URCL: el archivo RGSSAD no contiene entradas válidas");

        File stage = new File(gameDir, ".urcl-stage");
        deleteTree(stage);
        if (!stage.mkdirs() && !stage.isDirectory()) throw new IOException("No se pudo crear el directorio temporal");
        JSONArray names = new JSONArray();
        long total = archive.length(), done = 0;
        try (RandomAccessFile in = new RandomAccessFile(archive, "r")) {
            byte[] buffer = new byte[BUFFER];
            for (RgssArchive.Entry entry : index.entries) {
                if (progress != null && progress.cancelled()) throw new FileOps.CancelledException();
                File outFile = safeChild(stage, entry.name);
                File parent = outFile.getParentFile();
                if (parent != null && !parent.isDirectory() && !parent.mkdirs()) throw new IOException("No se pudo crear " + parent);
                int key = entry.key;
                long remaining = entry.size & 0xffffffffL;
                in.seek(entry.offset);
                try (BufferedOutputStream out = new BufferedOutputStream(new FileOutputStream(outFile))) {
                    long blockIndex = 0;
                    while (remaining > 0) {
                        if (progress != null && progress.cancelled()) throw new FileOps.CancelledException();
                        int n = (int)Math.min(buffer.length, remaining);
                        in.readFully(buffer, 0, n);
                        for (int i = 0; i < n; i++) {
                            int byteInWord = (int)(blockIndex & 3);
                            buffer[i] = (byte)(buffer[i] ^ ((key >>> (8 * byteInWord)) & 0xff));
                            blockIndex++;
                            if ((blockIndex & 3) == 0) key = key * 7 + 3;
                        }
                        out.write(buffer, 0, n);
                        remaining -= n;
                    }
                }
                names.put(entry.name);
                done += entry.size & 0xffffffffL;
                if (progress != null) progress.update(entry.name, done, Math.max(1, archive.length()));
            }
            // The archive parser has already checked all entry bounds; validate key game files before commit.
            if (!contains(names, "Data/Scripts.rxdata") && !contains(names, "Data/xScripts.rxdata")
                && !contains(names, "Data/Scripts.rvdata") && !contains(names, "Data/Scripts.rvdata2"))
                throw new IOException("El RGSSAD no contiene un archivo Scripts válido");

            JSONObject manifest = new JSONObject();
            manifest.put("format", 1); manifest.put("archiveSha256", digest);
            manifest.put("archiveLength", archive.length()); manifest.put("archiveModified", archive.lastModified());
            manifest.put("version", index.version); manifest.put("files", names);
            commit(gameDir, stage, manifestFile, manifest);
            deleteTree(stage);
            removeArchive(archive); // solo tras extraer y colocar todo sin errores
        } catch (Exception e) {
            deleteTree(stage);
            if (e instanceof IOException) throw (IOException)e;
            throw new IOException("URCL: fallo extrayendo RGSSAD", e);
        }
        return true;
    }

    /** Borra la copia del RGSSAD que esta dentro del juego importado. */
    private static void removeArchive(File archive) throws IOException {
        if (archive.exists() && !archive.delete())
            throw new IOException("URCL: no se pudo borrar " + archive.getName());
    }

    private static File findArchive(File dir) {
        for (String n : new String[]{"Game.rgssad", "Uranium.rgssad", "Game.rgss2a", "Game.rgss3a"}) {
            File f = new File(dir, n); if (f.isFile()) return f;
        }
        File[] files = dir.listFiles();
        if (files != null) for (File f : files)
            if (f.isFile() && f.getName().toLowerCase(Locale.ROOT).endsWith(".rgssad")) return f;
        return null;
    }

    private static boolean isCurrent(File root, File manifestFile, String digest) {
        if (!manifestFile.isFile()) return false;
        try {
            JSONObject m = new JSONObject(readText(manifestFile));
            if (!digest.equals(m.optString("archiveSha256"))) return false;
            JSONArray files = m.optJSONArray("files");
            if (files == null || files.length() == 0) return false;
            for (int i=0;i<files.length();i++) if (!safeChild(root, files.getString(i)).isFile()) return false;
            return new File(root, "Data").isDirectory();
        } catch (Exception e) { return false; }
    }

    private static void commit(File root, File stage, File manifestFile, JSONObject manifest) throws Exception {
        // Remove only files owned by the previous URCL extraction, leaving user files and saves untouched.
        if (manifestFile.isFile()) try {
            JSONObject old = new JSONObject(readText(manifestFile)); JSONArray prev = old.optJSONArray("files");
            if (prev != null) for (int i=0;i<prev.length();i++) {
                File f = safeChild(root, prev.getString(i)); if (f.isFile()) f.delete();
            }
        } catch (Exception ignored) {}
        moveContents(stage, root);
        File tmp = new File(root, MANIFEST + ".tmp");
        try (FileOutputStream out = new FileOutputStream(tmp)) { out.write(manifest.toString(2).getBytes("UTF-8")); out.getFD().sync(); }
        if (manifestFile.exists() && !manifestFile.delete()) throw new IOException("No se pudo reemplazar el manifiesto URCL");
        if (!tmp.renameTo(manifestFile)) throw new IOException("No se pudo guardar el manifiesto URCL");
        deleteTree(stage);
    }

    private static void moveContents(File from, File to) throws IOException {
        File[] children = from.listFiles(); if (children == null) return;
        for (File child : children) {
            File dest = new File(to, child.getName());
            if (child.isDirectory()) {
                if (!dest.isDirectory() && !dest.mkdirs()) throw new IOException("No se pudo crear " + dest);
                moveContents(child, dest); child.delete();
            } else {
                if (dest.exists() && !dest.delete()) throw new IOException("No se pudo reemplazar " + dest);
                if (!child.renameTo(dest)) copyThenDelete(child, dest);
            }
        }
    }
    private static void copyThenDelete(File src, File dst) throws IOException {
        try (BufferedInputStream in = new BufferedInputStream(new FileInputStream(src)); BufferedOutputStream out = new BufferedOutputStream(new FileOutputStream(dst))) {
            byte[] b = new byte[BUFFER]; int n; while ((n=in.read(b))!=-1) out.write(b,0,n);
        }
        if (!src.delete()) throw new IOException("No se pudo limpiar temporal " + src);
    }
    private static File safeChild(File root, String relative) throws IOException {
        String p = relative.replace('\\','/');
        while (p.startsWith("/")) p = p.substring(1);
        if (p.isEmpty() || p.contains("../") || p.equals("..") || p.indexOf('\0') >= 0) throw new IOException("Ruta insegura en RGSSAD: " + relative);
        File f = new File(root, p);
        try { if (!f.getCanonicalPath().startsWith(root.getCanonicalPath() + File.separator)) throw new IOException("Ruta fuera del juego"); }
        catch (IOException e) { throw e; }
        return f;
    }
    private static boolean contains(JSONArray a, String s) { for(int i=0;i<a.length();i++) if(s.equalsIgnoreCase(a.optString(i))) return true; return false; }
    private static String sha256(File f) throws IOException {
        try { MessageDigest md=MessageDigest.getInstance("SHA-256"); try(FileInputStream in=new FileInputStream(f)){byte[] b=new byte[BUFFER];int n;while((n=in.read(b))!=-1)md.update(b,0,n);} StringBuilder s=new StringBuilder();for(byte b:md.digest())s.append(String.format(Locale.ROOT,"%02x",b&255));return s.toString(); }
        catch(Exception e){throw new IOException("No se pudo verificar RGSSAD",e);}
    }
    private static String readText(File f) throws IOException { byte[] b=new byte[(int)Math.min(f.length(),4*1024*1024)];try(FileInputStream in=new FileInputStream(f)){int o=0,n;while(o<b.length&&(n=in.read(b,o,b.length-o))>0)o+=n;}return new String(b,"UTF-8"); }
    private static void deleteTree(File f) { if(f==null||!f.exists())return; if(f.isDirectory()){File[] c=f.listFiles();if(c!=null)for(File x:c)deleteTree(x);} f.delete(); }
}
