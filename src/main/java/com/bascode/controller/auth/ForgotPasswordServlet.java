package com.bascode.controller.auth;

import java.io.IOException;
import java.time.LocalDateTime;
import java.util.UUID;

import com.bascode.model.entity.User;
import com.bascode.util.EmailUtil;
import com.bascode.util.FlashMessage;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityManagerFactory;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/auth/forgot-password")
public class ForgotPasswordServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		req.getRequestDispatcher("/WEB-INF/views/auth/forgot-password.jsp")
        .forward(req, resp);
	}

	protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");

        EntityManagerFactory emf =
                (EntityManagerFactory) getServletContext()
                        .getAttribute("emf");

        EntityManager em = emf.createEntityManager();

        try {
            em.getTransaction().begin();

            User user = em.createQuery(
                    "SELECT u FROM User u WHERE u.email = :email",
                    User.class)
                    .setParameter("email", email)
                    .getResultStream()
                    .findFirst()
                    .orElse(null);

            if (user != null) {

                String token = UUID.randomUUID().toString();

                user.setResetToken(token);
                user.setTokenExpiry(LocalDateTime.now().plusMinutes(30));

                em.merge(user);

                String link = request.getScheme() + "://"
                        + request.getServerName() + ":"
                        + request.getServerPort()
                        + request.getContextPath()
                        + "/auth/reset-password?token=" + token;

                EmailUtil.sendVerificationEmail(
                        user.getEmail(),
                        "Click to reset password: " + link
                );
            }

            em.getTransaction().commit();

        }catch (Exception e) {
			e.printStackTrace();
		}
        finally {
            em.close();
        }
        FlashMessage.success(request,
                "If email exists, reset link sent.");
        response.sendRedirect(request.getContextPath() + "/auth/login");
    }
}

