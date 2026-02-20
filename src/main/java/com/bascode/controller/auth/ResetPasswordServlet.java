package com.bascode.controller.auth;

import java.io.IOException;
import java.time.LocalDateTime;

import org.mindrot.jbcrypt.BCrypt;

import com.bascode.controller.filter.SessionTrackerListener;
import com.bascode.model.entity.User;
import com.bascode.util.FlashMessage;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityManagerFactory;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/auth/reset-password")
public class ResetPasswordServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;

	@Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        String token = request.getParameter("token");

        if (token == null || token.isBlank()) {
            response.sendRedirect(request.getContextPath() + "/auth/login");
            return;
        }

        EntityManagerFactory emf =
                (EntityManagerFactory) getServletContext()
                        .getAttribute("emf");

        EntityManager em = emf.createEntityManager();

        try {
            User user = em.createQuery(
                    "SELECT u FROM User u WHERE u.resetToken = :token",
                    User.class)
                    .setParameter("token", token)
                    .getResultStream()
                    .findFirst()
                    .orElse(null);

            if (user == null ||
                user.getTokenExpiry() == null ||
                user.getTokenExpiry().isBefore(LocalDateTime.now())) {

                FlashMessage.error(request, "Invalid or expired reset link.");
                response.sendRedirect(request.getContextPath() + "/auth/login");
                return;
            }

            request.setAttribute("token", token);

            request.getRequestDispatcher(
                    "/WEB-INF/views/auth/reset-password.jsp")
                    .forward(request, response);

        } finally {
            em.close();
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        String token = request.getParameter("token");
        String password = request.getParameter("password");
        String confirm = request.getParameter("confirmPassword");

        if (token == null || password == null || confirm == null
                || !password.equals(confirm)) {

            FlashMessage.error(request, "Passwords do not match. you can re-use the link set for the next 30mins.");
            response.sendRedirect(request.getContextPath()
                    + "/auth/login");
            return;
        }

        EntityManagerFactory emf =
                (EntityManagerFactory) getServletContext()
                        .getAttribute("emf");

        EntityManager em = emf.createEntityManager();

        try {
            User user = em.createQuery(
                    "SELECT u FROM User u WHERE u.resetToken = :token",
                    User.class)
                    .setParameter("token", token)
                    .getResultStream()
                    .findFirst()
                    .orElse(null);

            if (user == null ||
                user.getTokenExpiry().isBefore(LocalDateTime.now())) {

                FlashMessage.error(request, "Invalid or expired reset link.");
                response.sendRedirect(request.getContextPath()
                        + "/auth/login");
                return;
            }

            em.getTransaction().begin();

            user.setPasswordHash(BCrypt.hashpw(password, BCrypt.gensalt())); // IMPORTANT
            user.setResetToken(null);
            user.setTokenExpiry(null);
            em.merge(user);
            em.getTransaction().commit();
            SessionTrackerListener.invalidateUserSession(user.getId());
            FlashMessage.success(request, "Password reset successful.");
            response.sendRedirect(request.getContextPath() + "/auth/login");

        } catch (Exception e) {
            if (em.getTransaction().isActive()) {
                em.getTransaction().rollback();
            }
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/auth/login");
        } finally {
            em.close();
        }
    }
}

