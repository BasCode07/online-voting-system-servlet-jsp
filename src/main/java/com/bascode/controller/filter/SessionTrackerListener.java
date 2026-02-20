package com.bascode.controller.filter;

import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.HttpSessionEvent;
import jakarta.servlet.http.HttpSessionListener;
import jakarta.servlet.annotation.WebListener;

import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

@WebListener
public class SessionTrackerListener implements HttpSessionListener {

    // Map<userId, session>
    private static final Map<Long, HttpSession> userSessions =
            new ConcurrentHashMap<>();

    @Override
    public void sessionCreated(HttpSessionEvent se) {
        // nothing needed here
    }

    @Override
    public void sessionDestroyed(HttpSessionEvent se) {

        HttpSession session = se.getSession();
        Long userId = (Long) session.getAttribute("userId");

        if (userId != null) {
            userSessions.remove(userId);
        }
    }

    // Register session after login
    public static void registerSession(Long userId, HttpSession session) {
        userSessions.put(userId, session);
    }

    // Invalidate session manually
    public static void invalidateUserSession(Long userId) {

        HttpSession session = userSessions.get(userId);

        if (session != null) {
            session.invalidate();
            userSessions.remove(userId);
        }
    }
}
