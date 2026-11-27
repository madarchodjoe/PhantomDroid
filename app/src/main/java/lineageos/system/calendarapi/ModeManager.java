package lineageos.system.calendarapi;

import java.io.*;
import java.nio.charset.StandardCharsets;

public class ModeManager {

    private static final File MODE_FILE = new File("/persist/agent/mode.txt");
    private static final File OUTPUT_FILE = new File("/persist/agent/outputmode.txt");

    public static boolean isActive() {
        try {
            if (!MODE_FILE.exists()) return false;
            BufferedReader r = new BufferedReader(new FileReader(MODE_FILE));
            String val = r.readLine();
            r.close();
            return "active".equals(val != null ? val.trim() : "");
        } catch (Exception e) {
            return false;
        }
    }

    public static void setActive(boolean active) {
        writeFile(MODE_FILE, active ? "active" : "silent");
    }

    public static boolean isOutputOn() {
        try {
            if (!OUTPUT_FILE.exists()) return false;
            BufferedReader r = new BufferedReader(new FileReader(OUTPUT_FILE));
            String val = r.readLine();
            r.close();
            return "on".equals(val != null ? val.trim() : "");
        } catch (Exception e) {
            return false;
        }
    }

    public static void setOutput(boolean on) {
        writeFile(OUTPUT_FILE, on ? "on" : "off");
    }

    private static void writeFile(File f, String content) {
        try {
            f.getParentFile().mkdirs();
            FileWriter fw = new FileWriter(f, false);
            fw.write(content);
            fw.close();
        } catch (Exception ignored) {}
    }
}
