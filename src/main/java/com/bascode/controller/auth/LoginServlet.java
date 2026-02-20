package com.bascode.controller.auth;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityManagerFactory;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import org.mindrot.jbcrypt.BCrypt;

import com.bascode.controller.filter.SessionTrackerListener;
import com.bascode.model.entity.User;
import com.bascode.model.enums.UserStatus;
import com.bascode.util.FlashMessage;

import java.io.IOException;

/**
 * LoginServlet
 *
 * Handles authentication using session-based login.
 */
@WebServlet("/auth/login")
public class LoginServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;
	
	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		req.getRequestDispatcher(
                "/WEB-INF/views/auth/login.jsp")
                .forward(req, resp);
	}


	@Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        // ===== BASIC VALIDATION =====
        if (email == null || email.isBlank() ||
            password == null || password.isBlank()) {

            request.setAttribute("error",
                    "Email and password are required.");
            request.getRequestDispatcher(
                    "/WEB-INF/views/auth/login.jsp")
                    .forward(request, response);
            return;
        }

        EntityManagerFactory emf =
                (EntityManagerFactory) getServletContext()
                        .getAttribute("emf");

        EntityManager em = emf.createEntityManager();

        try {

            User user = em.createQuery(
                    "SELECT u FROM User u WHERE u.email = :email",
                    User.class)
                    .setParameter("email", email)
                    .getResultStream()
                    .findFirst()
                    .orElse(null);

            if (user == null) {
                request.setAttribute("error",
                        "Invalid email or password.");
                request.getRequestDispatcher(
                        "/WEB-INF/views/auth/login.jsp")
                        .forward(request, response);
                return;
            }

            // ===== PASSWORD CHECK (BCrypt) =====
            if (!BCrypt.checkpw(password,
                    user.getPasswordHash())) {

                request.setAttribute("error",
                        "Invalid email or password.");
                request.getRequestDispatcher(
                        "/WEB-INF/views/auth/login.jsp")
                        .forward(request, response);
                return;
            }

            // ===== EMAIL VERIFIED CHECK =====
            if (!user.isEmailVerified()) {

                FlashMessage.error(request,
                        "Please verify your email first.");
                response.sendRedirect(request.getContextPath() + "/auth/verify");
                return;
            }
            
         // ===============================
         // BLOCK SUSPENDED USERS
         // ===============================
         if (user.getStatus() == UserStatus.SUSPENDED) {

             request.setAttribute("error",
                     "Your account has been suspended. Please contact admin.");
             request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp")
                     .forward(request, response);
             return;
         }


            // ===== CREATE SESSION =====
            HttpSession session = request.getSession(true);

            session.setAttribute("userId", user.getId());
            session.setAttribute("role", user.getRole());
            session.setAttribute("fullname",
                    user.getFirstName() + " " + user.getLastName());

            session.setMaxInactiveInterval(30 * 60); // 30 minutes
            
         // Register session in tracker
            SessionTrackerListener.registerSession(user.getId(), session);
            user.setLogin(true);
            // ===== ROLE-BASED REDIRECT =====
            if (user.getRole().name().equals("ADMIN")) {
                response.sendRedirect(
                        request.getContextPath()
                                + "/admin/dashboard");
            } else {
                response.sendRedirect(
                        request.getContextPath()
                                + "/voter/dashboard");
            }

        }catch (Exception e) {
			e.printStackTrace();
		}
        finally {
            em.close();
        }
    }
}

