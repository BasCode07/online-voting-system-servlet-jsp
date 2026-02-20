package com.bascode.controller.profile;

import java.io.IOException;

import org.mindrot.jbcrypt.BCrypt;

import com.bascode.model.entity.User;
import com.bascode.util.FlashMessage;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityManagerFactory;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/profile/*") // Using wildcard to handle /update and /change-password
public class ProfileServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;

	@Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/auth/login");
            return;
        }

        EntityManagerFactory emf = (EntityManagerFactory) getServletContext().getAttribute("emf");
        EntityManager em = emf.createEntityManager();

        try {
            User user = em.find(User.class, session.getAttribute("userId"));
            request.setAttribute("user", user);
            request.getRequestDispatcher("/WEB-INF/views/voter/profile.jsp").forward(request, response);
        } finally {
            em.close();
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String pathInfo = request.getPathInfo(); // Will be "/update" or "/change-password"
        HttpSession session = request.getSession(false);
        Long userId = (Long) session.getAttribute("userId");

        EntityManagerFactory emf = (EntityManagerFactory) getServletContext().getAttribute("emf");
        EntityManager em = emf.createEntityManager();

        try {
            em.getTransaction().begin();
            User user = em.find(User.class, userId);

            if ("/update".equals(pathInfo)) {
                user.setFirstName(request.getParameter("firstName"));
                user.setLastName(request.getParameter("lastName"));
                // Update session name if you're using sessionScope.fullname elsewhere
                session.setAttribute("fullname", user.getFullName());
                
            } else if ("/change-password".equals(pathInfo)) {
                String currentPass = request.getParameter("currentPassword");
                String newPass = request.getParameter("newPassword");
                String confirmPass = request.getParameter("confirmPassword");

                
                
                if (BCrypt.checkpw(currentPass,
                    user.getPasswordHash()) && newPass.equals(confirmPass)) {
                    user.setPasswordHash(BCrypt.hashpw(newPass, BCrypt.gensalt()));
                } else {
                	FlashMessage.error(request, "Password do not match");
                    response.sendRedirect(request.getContextPath() + "/profile?error=mismatch");
                    return;
                }
            }

            em.getTransaction().commit();
            FlashMessage.error(request, "password updated successfully.");
            response.sendRedirect(request.getContextPath() + "/profile?success=true");

        } catch (Exception e) {
            if (em.getTransaction().isActive()) em.getTransaction().rollback();
            FlashMessage.error(request, "Error updating profile.");
            response.sendRedirect(request.getContextPath() + "/profile?error=server");
        } finally {
            em.close();
        }
    }
}
