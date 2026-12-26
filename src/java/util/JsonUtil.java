package util;

import java.io.BufferedReader;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Utility Static untuk serialisasi dan parsing JSON ringan murni Java tanpa library eksternal.
 */
public final class JsonUtil {

    private static final Pattern KV_PATTERN = Pattern.compile(
            "\"([^\"]+)\"\\s*:\\s*(\"([^\"]*)\"|(-?\\d+(?:\\.\\d+)?)|true|false|null)"
    );

    private JsonUtil() {
    }

    public static String escape(String text) {
        if (text == null) {
            return "";
        }
        StringBuilder sb = new StringBuilder(text.length() + 16);
        for (int i = 0; i < text.length(); i++) {
            char c = text.charAt(i);
            switch (c) {
                case '"':
                    sb.append("\\\"");
                    break;
                case '\\':
                    sb.append("\\\\");
                    break;
                case '\b':
                    sb.append("\\b");
                    break;
                case '\f':
                    sb.append("\\f");
                    break;
                case '\n':
                    sb.append("\\n");
                    break;
                case '\r':
                    sb.append("\\r");
                    break;
                case '\t':
                    sb.append("\\t");
                    break;
                case '<':
                    sb.append("\\u003c");
                    break;
                case '>':
                    sb.append("\\u003e");
                    break;
                default:
                    if (c < 0x20) {
                        sb.append(String.format("\\u%04x", (int) c));
                    } else {
                        sb.append(c);
                    }
            }
        }
        return sb.toString();
    }

    public static String quote(String text) {
        if (text == null) {
            return "null";
        }
        return "\"" + escape(text) + "\"";
    }

    public static Map<String, String> parseFlatJsonObject(BufferedReader reader) throws IOException {
        StringBuilder body = new StringBuilder();
        String line;
        while ((line = reader.readLine()) != null) {
            body.append(line);
        }
        return parseFlatJsonObject(body.toString());
    }

    public static Map<String, String> parseFlatJsonObject(String rawJson) {
        Map<String, String> result = new HashMap<>();
        if (rawJson == null || rawJson.trim().isEmpty()) {
            return result;
        }
        Matcher matcher = KV_PATTERN.matcher(rawJson);
        while (matcher.find()) {
            String key = matcher.group(1);
            String strVal = matcher.group(3);
            String rawVal = matcher.group(2);
            if (strVal != null) {
                result.put(key, strVal);
            } else if (rawVal != null && !"null".equals(rawVal)) {
                result.put(key, rawVal);
            }
        }
        return result;
    }
}
