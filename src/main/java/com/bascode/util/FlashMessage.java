package com.bascode.util;

import java.util.HashMap;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;

public class FlashMessage {
    private static final String FLASH_ATTR = "flash";

    public static void success(HttpServletRequest request, String message) {
        set(request, "success", message);
    }

    public static void error(HttpServletRequest request, String message) {
        set(request, "danger", message); // Using "danger" for Bootstrap styling
    }

    private static void set(HttpServletRequest request, String type, String message) {
        Map<String, String> flash = new HashMap<>();
        flash.put("type", type);
        flash.put("text", message);
        request.getSession().setAttribute(FLASH_ATTR, flash);
    }
}

